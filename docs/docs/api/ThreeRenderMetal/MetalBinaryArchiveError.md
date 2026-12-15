---
title: "MetalBinaryArchiveError"
sidebar_label: "MetalBinaryArchiveError"
description: "Errors raised while building or serializing Metal binary archives."
---

```swift title="Declaration"
public enum MetalBinaryArchiveError: Error, CustomStringConvertible, Sendable, Equatable
```

Errors raised while building or serializing Metal binary archives.

## Enumeration Cases

### noDevice

```swift title="Declaration"
case noDevice
```

No Metal device is available.

### creationFailed

```swift title="Declaration"
case creationFailed
```

Metal could not create the binary archive.

### pipelineAdditionFailed

```swift title="Declaration"
case pipelineAdditionFailed(String)
```

Adding a pipeline to the archive failed with the provided diagnostic message.

### serializationFailed

```swift title="Declaration"
case serializationFailed(String)
```

Serializing the archive failed with the provided diagnostic message.

## Properties

### description

```swift title="Declaration"
public var description: String
```

Defined in `Sources/ThreeRenderMetal/Shaders/MetalPipelineArchive.swift` and module `ThreeRenderMetal`.

