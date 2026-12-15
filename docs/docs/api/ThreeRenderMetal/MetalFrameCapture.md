---
title: "MetalFrameCapture"
sidebar_label: "MetalFrameCapture"
description: "Starts and stops Metal GPU frame captures for profiling renderer workloads."
---

```swift title="Declaration"
public final class MetalFrameCapture
```

Starts and stops Metal GPU frame captures for profiling renderer workloads.

Capture uses `MTLCaptureManager` and writes a GPU trace document or sends the frame to the
developer tools capture destination, depending on the selected `Destination`.

## Nested Types

### Destination

```swift title="Declaration"
public enum Destination: Sendable, Equatable
```

The destination for a captured frame.

#### Enumeration Cases

##### gpuTrace

```swift title="Declaration"
case gpuTrace
```

Save a `.gputrace` document to disk. Requires an output URL.

##### developerTools

```swift title="Declaration"
case developerTools
```

Send the capture to the connected developer tools.

## Properties

### outputURL

```swift title="Declaration"
public private(set) var outputURL: URL?
```

The URL of the most recently started trace document, if any.

### isCapturing

```swift title="Declaration"
public var isCapturing: Bool
```

Whether a capture session is currently active.

## Methods

### start

```swift title="Declaration"
public func start(destination: Destination = .gpuTrace, outputURL: URL? = nil) throws
```

Starts capturing GPU work for the renderer's Metal device.

- Parameters:
  - destination: Where to deliver the capture.
  - outputURL: The destination URL for `.gpuTrace` captures.
- Throws: `MetalCaptureError.alreadyCapturing` when a session is already active,
  `MetalCaptureError.unsupportedDestination` when the destination cannot be used, or
  `MetalCaptureError.startFailed` when the system rejects the request.

### stop

```swift title="Declaration"
public func stop()
```

Stops the active capture session.

Defined in `Sources/ThreeRenderMetal/Platform/MetalFrameCapture.swift` and module `ThreeRenderMetal`.

