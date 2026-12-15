# Run build.ps1 detached from the ssh session that started it, so the guest build survives the
# host losing that session (an agent session ending, a laptop sleeping, a dropped link).
# scripts/release-windows.sh starts this through Win32_Process.Create: a process WMI creates is
# not in the ssh session's job object, which Win32-OpenSSH closes -- killing every child in it --
# when the connection goes (seen 2026-12-15: the question "does the lab stop if I leave?").
#
#     pwsh -File build-detached.ps1 -Dir C:\zeo\run <build.ps1 arguments...>
#
# -Dir receives: log (build.ps1's output, appended as it runs), pid (this process), and rc (the
# exit code, written last and atomically, so its presence means the build is over). The host
# reads them with `release-windows.sh <PF> --attach`, from any later session.
#Requires -Version 7
# A plain script, not [CmdletBinding()]: an advanced one refuses the -Src, -Inputs ... it does not
# declare, and they have to reach build.ps1 untouched, through $args.
Param([string]$Dir)
$ErrorActionPreference = 'Stop'
if (-not $Dir) { throw 'build-detached.ps1: -Dir is required' }
$BuildArgs = $args

New-Item -ItemType Directory -Force -Path $Dir | Out-Null
$log = Join-Path $Dir 'log'
Set-Content -Path (Join-Path $Dir 'pid') -Value $PID
# A child pwsh, not `& build.ps1`: an `exit` or a terminating error inside build.ps1 would end
# this process before rc is written.
$pwsh = Join-Path $PSHOME 'pwsh.exe'
$rc = 1
try {
    & $pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'build.ps1') @BuildArgs *>> $log
    $rc = $LASTEXITCODE
} catch {
    "build event=error detail=$($_.Exception.Message)" | Out-File -Append -FilePath $log
    $rc = 1
}
$tmp = Join-Path $Dir 'rc.tmp'
Set-Content -Path $tmp -Value $rc
Move-Item -Force -Path $tmp -Destination (Join-Path $Dir 'rc')
exit $rc
