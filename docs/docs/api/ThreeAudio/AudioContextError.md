---
title: "AudioContextError"
sidebar_label: "AudioContextError"
description: "Errors thrown when the AVFoundation audio context cannot be created, started, or rendered."
---

```swift title="Declaration"
public enum AudioContextError: Error, Sendable, Equatable, LocalizedError
```

Errors thrown when the AVFoundation audio context cannot be created, started, or rendered.

## Enumeration Cases

### audioHardwareUnavailable

```swift title="Declaration"
case audioHardwareUnavailable
```

No audio output hardware is available on this device.

### invalidAudioFormat

```swift title="Declaration"
case invalidAudioFormat
```

The requested PCM format cannot be used for audio rendering.

### engineStartFailed

```swift title="Declaration"
case engineStartFailed(String)
```

The underlying audio engine failed to start.

### manualRenderingUnavailable

```swift title="Declaration"
case manualRenderingUnavailable
```

Offline manual rendering is not active on this context.

### offlineRenderBufferTooLarge

```swift title="Declaration"
case offlineRenderBufferTooLarge
```

The requested offline render length is zero or exceeds the configured maximum frame count.

### offlineRenderFailed

```swift title="Declaration"
case offlineRenderFailed(Int)
```

AVAudioEngine returned a failure status while rendering offline.

## Properties

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

A localized description of the error.

Defined in `Sources/ThreeAudio/Core/AudioContext.swift` and module `ThreeAudio`.

