---
title: "MetalSnapshotError"
sidebar_label: "MetalSnapshotError"
description: "Errors raised while capturing pixels from Metal textures."
---

```swift title="Declaration"
public enum MetalSnapshotError: Error, CustomStringConvertible, Sendable
```

Errors raised while capturing pixels from Metal textures.

## Enumeration Cases

### noDevice

```swift title="Declaration"
case noDevice
```

No Metal device is available on this host.

### textureCreationFailed

```swift title="Declaration"
case textureCreationFailed
```

The offscreen texture could not be created for the requested dimensions or format.

### commandBufferFailed

```swift title="Declaration"
case commandBufferFailed
```

A command buffer or render encoder could not be created or failed to complete.

### readbackFailed

```swift title="Declaration"
case readbackFailed
```

The texture could not be blitted into a CPU-readable buffer or has an unsupported format.

## Properties

### description

```swift title="Declaration"
public var description: String
```

Defined in `Sources/ThreeSnapshotTesting/MetalOffscreenTarget.swift` and module `ThreeSnapshotTesting`.

