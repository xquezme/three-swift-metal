---
title: "AudioSourceType"
sidebar_label: "AudioSourceType"
description: "The audio source types tracked by Audio.sourceType."
---

```swift title="Declaration"
public enum AudioSourceType: String, Sendable, Hashable, CaseIterable
```

The audio source types tracked by `Audio.sourceType`.

## Enumeration Cases

### empty

```swift title="Declaration"
case empty
```

No source has been assigned.

### audioNode

```swift title="Declaration"
case audioNode
```

The source is an external audio node assigned through `setNodeSource(_:)`.

### mediaNode

```swift title="Declaration"
case mediaNode
```

The source is a browser media element.

### mediaStreamNode

```swift title="Declaration"
case mediaStreamNode
```

The source is a browser media stream.

### buffer

```swift title="Declaration"
case buffer
```

The source is a PCM buffer assigned through `setBuffer(_:)`.

Defined in `Sources/ThreeAudio/Core/Audio.swift` and module `ThreeAudio`.

