#!/usr/bin/env node
// Draft a language's zed-core.ftl with Lara Translate, without an agent in the loop.
//
//     node scripts/i18n-lara-draft.mjs --locales <dir> --lang <tag> --lara <code> [--out <file>]
//                                     [--batch 100] [--concurrency 4] [--limit N]
//
// Why a script: a new language is ~7,700 of Zed's strings. The 0196-0202 round drafted them
// with Lara through the MCP tool and revised every line by agent, at ~150 k tokens per 1,000
// strings; the operator chose (2026-12-04, option C) to keep Zed's strings as Lara drafts --
// the Language page already marks the language as a machine translation -- and to spend the
// revision on Zeo's own screens only. This writes those drafts directly.
//
// Which strings: an id that none of the shipped translations ever translated (each one kept
// the English, or left the id out) was judged an identifier by a reviser -- a path, an element
// id, a key=value line -- and is skipped here too. An id no translation has seen yet (new
// since the last round) is sent unless it looks like an identifier (no space and a `-`, `_`,
// `/`, `.`, `=` or `:` in it). A skipped id is left out of the file: zeo_i18n falls back to
// English for it, as it does for every missing id.
//
// What is checked on the way back, because the program substitutes it: every %1, %2... the
// English has, exactly as often; every `backticked` span unchanged; no tab, newline, `{` or
// `}`; no leading `[`, `*` or `.`. A draft that fails is dropped (English shows) and listed
// on stderr, so a reviser can pick it up.
//
// Credentials: LARA_ACCESS_KEY_ID / LARA_ACCESS_KEY_SECRET from the environment, else the
// lara-translate MCP server entry in ~/.claude.json. They are never printed. The SDK is the one
// that MCP server already installed (@translated/lara under ~/.npm/_npx); LARA_SDK_DIR
// overrides the lookup. Drafts are requested with no_trace, as in the 0196-0202 round.
//
// Logs: one JSON object per line on stderr (event=...). Exit: 0 written, 1 a request
// failed, 2 usage or environment.

import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { createRequire } from "node:module";

const log = (event, fields = {}) =>
  process.stderr.write(JSON.stringify({ event, ...fields }) + "\n");
const die = (code, message) => {
  log("error", { message });
  process.exit(code);
};

function parseArgs(argv) {
  const args = { batch: 100, concurrency: 4, limit: 0 };
  for (let i = 0; i < argv.length; i += 2) {
    const key = argv[i].replace(/^--/, "");
    const value = argv[i + 1];
    if (value === undefined) die(2, `--${key} needs a value`);
    args[key] = ["batch", "concurrency", "limit"].includes(key) ? Number(value) : value;
  }
  for (const required of ["locales", "lang", "lara"]) {
    if (!args[required]) die(2, `missing --${required}`);
  }
  args.out ??= path.join(args.locales, args.lang, "zed-core.ftl");
  return args;
}

// zed-core.ftl is generated one message per line, `id = value`, comments with `#`.
const MESSAGE_LINE = /^(zed-[0-9a-f]{16}) = (.*)$/;
function readCatalog(file) {
  const entries = new Map();
  if (!fs.existsSync(file)) return entries;
  for (const line of fs.readFileSync(file, "utf8").split("\n")) {
    const found = line.match(MESSAGE_LINE);
    if (found) entries.set(found[1], found[2]);
  }
  return entries;
}

function credentials() {
  const { LARA_ACCESS_KEY_ID: id, LARA_ACCESS_KEY_SECRET: secret } = process.env;
  if (id && secret) return { id, secret };
  const config = path.join(os.homedir(), ".claude.json");
  let env;
  try {
    env = JSON.parse(fs.readFileSync(config, "utf8")).mcpServers["lara-translate"].env;
  } catch (cause) {
    throw new Error("no Lara credentials in the environment or ~/.claude.json", { cause });
  }
  if (env?.LARA_ACCESS_KEY_ID && env?.LARA_ACCESS_KEY_SECRET) {
    return { id: env.LARA_ACCESS_KEY_ID, secret: env.LARA_ACCESS_KEY_SECRET };
  }
  throw new Error("no Lara credentials in the environment or ~/.claude.json");
}

function laraSdkDir() {
  if (process.env.LARA_SDK_DIR) return process.env.LARA_SDK_DIR;
  const npx = path.join(os.homedir(), ".npm", "_npx");
  for (const entry of fs.existsSync(npx) ? fs.readdirSync(npx) : []) {
    const dir = path.join(npx, entry, "node_modules", "@translated", "lara");
    if (fs.existsSync(path.join(dir, "package.json"))) return dir;
  }
  die(2, "the @translated/lara SDK was not found under ~/.npm/_npx; set LARA_SDK_DIR");
}

const looksLikeIdentifier = (text) => !/\s/.test(text) && /[-_/.=:]/.test(text);
const placeholders = (text) => (text.match(/%\d+/g) ?? []).sort().join(",");
const backticked = (text) => (text.match(/`[^`]*`/g) ?? []).sort().join("\u0000");

function checkDraft(english, draft) {
  if (typeof draft !== "string" || draft.trim() === "") return "empty";
  if (/[\t\n\r{}]/.test(draft)) return "tab, newline or brace";
  if (/^[[*.]/.test(draft.trim()) && !/^[[*.]/.test(english)) return "leading [ * or .";
  if (placeholders(draft) !== placeholders(english)) return "placeholders differ";
  if (backticked(draft) !== backticked(english)) return "backticked text changed";
  return null;
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  const english = readCatalog(path.join(args.locales, "en-US", "zed-core.ftl"));
  if (english.size === 0) die(2, `no en-US/zed-core.ftl under ${args.locales}`);

  const shipped = fs
    .readdirSync(args.locales)
    .filter((tag) => tag !== "en-US" && tag !== args.lang)
    .map((tag) => readCatalog(path.join(args.locales, tag, "zed-core.ftl")))
    .filter((catalog) => catalog.size > 0);
  const seenBy = (id) => shipped.filter((catalog) => catalog.has(id));
  const translatedBy = (id, en) => seenBy(id).some((catalog) => catalog.get(id) !== en);

  const todo = [];
  let skipped = 0;
  for (const [id, en] of english) {
    const seen = seenBy(id).length > 0;
    const send = seen ? translatedBy(id, en) : !looksLikeIdentifier(en);
    if (send) todo.push({ id, en });
    else skipped += 1;
  }
  const work = args.limit > 0 ? todo.slice(0, args.limit) : todo;
  log("plan", { lang: args.lang, english: english.size, send: work.length, skipped });

  const require = createRequire(import.meta.url);
  const { Translator, Credentials } = require(laraSdkDir());
  const { id, secret } = credentials();
  const lara = new Translator(new Credentials(id, secret));
  const options = {
    noTrace: true,
    style: "faithful",
    instructions: [
      "Each text is a short user-interface string of a code editor: a menu item, button, label, tooltip, setting or message.",
      "Keep placeholders like %1 and %2 exactly as they are, and keep any text between backticks unchanged.",
      "Keep the words jail, sandbox and thread in English. Keep product names (Zed, Zeo, Git, GitHub, Claude, Vim) unchanged.",
      "Use the concise, neutral register of software interfaces in the target language.",
    ],
  };

  const batches = [];
  for (let i = 0; i < work.length; i += args.batch) batches.push(work.slice(i, i + args.batch));
  const drafts = new Map();
  const rejected = [];
  let failed = false;
  let next = 0;
  async function worker() {
    while (next < batches.length) {
      const index = next++;
      const batch = batches[index];
      try {
        const result = await lara.translate(batch.map((item) => item.en), "en-US", args.lara, options);
        const out = Array.isArray(result.translation) ? result.translation : [];
        if (out.length !== batch.length) throw new Error(`got ${out.length} of ${batch.length}`);
        batch.forEach((item, k) => {
          const draft = String(out[k]).trim();
          const problem = checkDraft(item.en, draft);
          if (problem) rejected.push({ id: item.id, problem });
          else drafts.set(item.id, draft);
        });
        log("batch", { index, of: batches.length, size: batch.length });
      } catch (error) {
        failed = true;
        log("batch-failed", { index, size: batch.length, message: String(error?.message ?? error) });
      }
    }
  }
  await Promise.all(Array.from({ length: Math.max(1, args.concurrency) }, worker));

  const header = [
    `### Zed's own UI strings in ${args.lang}: Lara Translate drafts (no_trace), ${new Date().toISOString().slice(0, 10)},`,
    "### written by zed-patches/scripts/i18n-lara-draft.mjs and NOT revised -- a machine translation.",
    "### Ids come from en-US/zed-core.ftl (generated); a missing id falls back to English.",
    '### Glossary (operator, 2026-11-24): "jail", "sandbox" and "thread" stay in English.',
    "",
  ];
  const lines = [...english.keys()].filter((key) => drafts.has(key)).map((key) => `${key} = ${drafts.get(key)}`);
  fs.mkdirSync(path.dirname(args.out), { recursive: true });
  fs.writeFileSync(args.out, header.concat(lines).join("\n") + "\n");
  for (const item of rejected) log("rejected", item);
  log("written", { out: args.out, drafted: drafts.size, rejected: rejected.length, failed });
  process.exit(failed ? 1 : 0);
}

main().catch((error) => die(1, String(error?.stack ?? error)));
