---
title: "MDDLoaderResult"
sidebar_label: "MDDLoaderResult"
description: "Result of parsing an MDD animation file."
---

```swift title="Declaration"
public struct MDDLoaderResult
```

Result of parsing an MDD animation file.

## Initializers

### init

```swift title="Declaration"
public init(morphTargets: [BufferAttribute], clip: AnimationClip)
```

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

Defined in `Sources/ThreeLoaders/MDDLoader.swift` and module `ThreeLoaders`.

