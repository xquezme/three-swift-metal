---
title: "MDDLoaderResult"
sidebar_label: "MDDLoaderResult"
description: "Result of parsing an MDD animation file."
---

```swift title="Declaration"
public struct MDDLoaderResult
```

Result of parsing an MDD animation file.

## Properties

### morphTargets

```swift title="Declaration"
public var morphTargets: [BufferAttribute]
```

Morph target position attributes, one per frame.

### clip

```swift title="Declaration"
public var clip: AnimationClip
```

The morph target influence animation clip.

Defined in `Sources/ThreeLoaders/Models/MDDLoader.swift` and module `ThreeLoaders`.

