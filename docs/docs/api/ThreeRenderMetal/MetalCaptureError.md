---
title: "MetalCaptureError"
sidebar_label: "MetalCaptureError"
description: "Errors raised by Metal GPU frame capture."
---

```swift title="Declaration"
public enum MetalCaptureError: Error, CustomStringConvertible, Sendable, Equatable
```

Errors raised by Metal GPU frame capture.

## Enumeration Cases

### alreadyCapturing

```swift title="Declaration"
case alreadyCapturing
```

A capture session is already running.

### unsupportedDestination

```swift title="Declaration"
case unsupportedDestination
```

The requested capture destination is not supported in this process.

### unavailable

```swift title="Declaration"
case unavailable
```

The system reported no available capture device.

### startFailed

```swift title="Declaration"
case startFailed(String)
```

Starting a capture session failed with the provided diagnostic message.

## Properties

### description

```swift title="Declaration"
public var description: String
```

Defined in `Sources/ThreeRenderMetal/Resources/MetalDeviceCapabilities.swift` and module `ThreeRenderMetal`.

