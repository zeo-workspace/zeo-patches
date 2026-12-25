// A stand-in for the CoreAudio headers, for darwin-check.sh: coreaudio-sys runs bindgen over
// Apple's SDK, which only an Apple machine may hold. These are our own declarations of the names
// coreaudio-rs 0.12 and livekit_client use, with the types Apple documents. Enough to type-check,
// never to build. A name missing here fails the check as a Rust error in coreaudio-rs or
// livekit_client: add it, from Apple's documentation.
#pragma once

typedef unsigned char UInt8;
typedef short SInt16;
typedef unsigned int UInt32;
typedef int SInt32;
typedef unsigned long long UInt64;
typedef double Float64;
typedef unsigned char Boolean;
typedef SInt32 OSStatus;
typedef UInt32 OSType;
typedef int pid_t;
typedef const struct __CFString *CFStringRef;

typedef struct AudioStreamBasicDescription {
	Float64 mSampleRate;
	UInt32 mFormatID;
	UInt32 mFormatFlags;
	UInt32 mBytesPerPacket;
	UInt32 mFramesPerPacket;
	UInt32 mBytesPerFrame;
	UInt32 mChannelsPerFrame;
	UInt32 mBitsPerChannel;
	UInt32 mReserved;
} AudioStreamBasicDescription;

typedef struct AudioValueRange {
	Float64 mMinimum;
	Float64 mMaximum;
} AudioValueRange;

typedef struct AudioStreamRangedDescription {
	AudioStreamBasicDescription mFormat;
	AudioValueRange mSampleRateRange;
} AudioStreamRangedDescription;

typedef struct AudioBuffer {
	UInt32 mNumberChannels;
	UInt32 mDataByteSize;
	void *mData;
} AudioBuffer;

typedef struct AudioBufferList {
	UInt32 mNumberBuffers;
	AudioBuffer mBuffers[1];
} AudioBufferList;

typedef struct SMPTETime {
	SInt16 mSubframes;
	SInt16 mSubframeDivisor;
	UInt32 mCounter;
	UInt32 mType;
	UInt32 mFlags;
	SInt16 mHours;
	SInt16 mMinutes;
	SInt16 mSeconds;
	SInt16 mFrames;
} SMPTETime;

typedef struct AudioTimeStamp {
	Float64 mSampleTime;
	UInt64 mHostTime;
	Float64 mRateScalar;
	UInt64 mWordClockTime;
	SMPTETime mSMPTETime;
	UInt32 mFlags;
	UInt32 mReserved;
} AudioTimeStamp;

// AudioComponent, AudioUnit.
typedef struct AudioComponentDescription {
	OSType componentType;
	OSType componentSubType;
	OSType componentManufacturer;
	UInt32 componentFlags;
	UInt32 componentFlagsMask;
} AudioComponentDescription;

typedef struct OpaqueAudioComponent *AudioComponent;
typedef struct ComponentInstanceRecord *AudioComponentInstance;
typedef AudioComponentInstance AudioUnit;
typedef UInt32 AudioUnitPropertyID;
typedef UInt32 AudioUnitScope;
typedef UInt32 AudioUnitElement;

typedef UInt32 AudioUnitRenderActionFlags;
enum {
	kAudioUnitRenderAction_PreRender = 1u << 2,
	kAudioUnitRenderAction_PostRender = 1u << 3,
	kAudioUnitRenderAction_OutputIsSilence = 1u << 4,
	kAudioOfflineUnitRenderAction_Preflight = 1u << 5,
	kAudioOfflineUnitRenderAction_Render = 1u << 6,
	kAudioOfflineUnitRenderAction_Complete = 1u << 7,
	kAudioUnitRenderAction_PostRenderError = 1u << 8,
	kAudioUnitRenderAction_DoNotCheckRenderArgs = 1u << 9,
};

typedef OSStatus (*AURenderCallback)(void *inRefCon, AudioUnitRenderActionFlags *ioActionFlags,
	const AudioTimeStamp *inTimeStamp, UInt32 inBusNumber, UInt32 inNumberFrames,
	AudioBufferList *ioData);

typedef struct AURenderCallbackStruct {
	AURenderCallback inputProc;
	void *inputProcRefCon;
} AURenderCallbackStruct;

enum {
	kAudioUnitManufacturer_Apple = 'appl',
	kAudioUnitProperty_SampleRate = 2,
	kAudioUnitProperty_StreamFormat = 8,
	kAudioUnitProperty_SetRenderCallback = 23,
	kAudioOutputUnitProperty_CurrentDevice = 2000,
	kAudioOutputUnitProperty_EnableIO = 2003,
	kAudioOutputUnitProperty_SetInputCallback = 2005,
};

AudioComponent AudioComponentFindNext(AudioComponent, const AudioComponentDescription *);
OSStatus AudioComponentInstanceNew(AudioComponent, AudioComponentInstance *);
OSStatus AudioComponentInstanceDispose(AudioComponentInstance);
OSStatus AudioUnitInitialize(AudioUnit);
OSStatus AudioUnitUninitialize(AudioUnit);
OSStatus AudioUnitGetProperty(AudioUnit, AudioUnitPropertyID, AudioUnitScope, AudioUnitElement,
	void *, UInt32 *);
OSStatus AudioUnitSetProperty(AudioUnit, AudioUnitPropertyID, AudioUnitScope, AudioUnitElement,
	const void *, UInt32);
OSStatus AudioUnitRender(AudioUnit, AudioUnitRenderActionFlags *, const AudioTimeStamp *, UInt32,
	UInt32, AudioBufferList *);
OSStatus AudioOutputUnitStart(AudioUnit);
OSStatus AudioOutputUnitStop(AudioUnit);

// AudioObject, AudioDevice.
typedef UInt32 AudioObjectID;
typedef AudioObjectID AudioDeviceID;
typedef UInt32 AudioObjectPropertySelector;
typedef UInt32 AudioObjectPropertyScope;
typedef UInt32 AudioObjectPropertyElement;

typedef struct AudioObjectPropertyAddress {
	AudioObjectPropertySelector mSelector;
	AudioObjectPropertyScope mScope;
	AudioObjectPropertyElement mElement;
} AudioObjectPropertyAddress;

typedef OSStatus (*AudioObjectPropertyListenerProc)(AudioObjectID inObjectID,
	UInt32 inNumberAddresses, const AudioObjectPropertyAddress *inAddresses, void *inClientData);

enum {
	kAudioHardwareNoError = 0,
	kAudioObjectSystemObject = 1,
	kAudioObjectPropertyElementMaster = 0,
	kAudioObjectPropertyElementWildcard = 0xFFFFFFFFu,
	kAudioObjectPropertyScopeGlobal = 'glob',
	kAudioObjectPropertyScopeInput = 'inpt',
	kAudioObjectPropertyScopeOutput = 'outp',
	kAudioDevicePropertyScopeOutput = kAudioObjectPropertyScopeOutput,
	kAudioHardwarePropertyDevices = 'dev#',
	kAudioHardwarePropertyDefaultInputDevice = 'dIn ',
	kAudioHardwarePropertyDefaultOutputDevice = 'dOut',
	kAudioDevicePropertyAvailableNominalSampleRates = 'nsr#',
	kAudioDevicePropertyNominalSampleRate = 'nsrt',
	kAudioDevicePropertyBufferFrameSize = 'fsiz',
	kAudioDevicePropertyDeviceIsAlive = 'livn',
	kAudioDevicePropertyDeviceNameCFString = 'lnam',
	kAudioDevicePropertyHogMode = 'oink',
	kAudioDevicePropertyStreamConfiguration = 'slay',
	kAudioDevicePropertyStreamFormat = 'sfmt',
	kAudioStreamPropertyAvailablePhysicalFormats = 'pfta',
	kAudioStreamPropertyPhysicalFormat = 'pft ',
	kCFStringEncodingUTF8 = 0x08000100,
};

OSStatus AudioObjectAddPropertyListener(AudioObjectID, const AudioObjectPropertyAddress *,
	AudioObjectPropertyListenerProc, void *);
OSStatus AudioObjectRemovePropertyListener(AudioObjectID, const AudioObjectPropertyAddress *,
	AudioObjectPropertyListenerProc, void *);
OSStatus AudioObjectGetPropertyDataSize(AudioObjectID, const AudioObjectPropertyAddress *, UInt32,
	const void *, UInt32 *);
OSStatus AudioObjectGetPropertyData(AudioObjectID, const AudioObjectPropertyAddress *, UInt32,
	const void *, UInt32 *, void *);
OSStatus AudioObjectSetPropertyData(AudioObjectID, const AudioObjectPropertyAddress *, UInt32,
	const void *, UInt32, const void *);
