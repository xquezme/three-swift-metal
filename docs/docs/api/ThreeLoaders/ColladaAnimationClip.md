---
title: "ColladaAnimationClip"
sidebar_label: "ColladaAnimationClip"
description: "A parsed animation clip."
---

```swift title="Declaration"
public struct ColladaAnimationClip: Sendable, Equatable
```

A parsed animation clip.

## Properties

### name

```swift title="Declaration"
public var name: String = "default"
/// The clip start time.
```

The clip name.

### start

```swift title="Declaration"
public var start: CGFloat = 0
```

### end

```swift title="Declaration"
public var end: CGFloat = 0
```

The clip end time.

### animations

```swift title="Declaration"
public var animations: [String] = []
```

The animation identifiers in the clip.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

