---
title: "AudioDistanceModel"
sidebar_label: "AudioDistanceModel"
description: "The distance attenuation model used by positional audio."
---

```swift title="Declaration"
public enum AudioDistanceModel: String, Sendable, Hashable, CaseIterable
```

The distance attenuation model used by positional audio.

## Enumeration Cases

### linear

```swift title="Declaration"
case linear
```

Volume decreases linearly between the reference and maximum distances.

### inverse

```swift title="Declaration"
case inverse
```

Volume decreases inversely with distance from the reference distance.

### exponential

```swift title="Declaration"
case exponential
```

Volume decreases exponentially from the reference distance.

Defined in `Sources/ThreeAudio/Nodes/PositionalAudio.swift` and module `ThreeAudio`.

