---
title: "ColladaBoneBuild"
sidebar_label: "ColladaBoneBuild"
description: "A bone entry collected while building a skeleton."
---

```swift title="Declaration"
public struct ColladaBoneBuild: Sendable
```

A bone entry collected while building a skeleton.

## Properties

### bone

```swift title="Declaration"
public var bone: Bone
```

The bone object.

### boneInverse

```swift title="Declaration"
public var boneInverse: Matrix4
```

The inverse bind matrix.

### processed

```swift title="Declaration"
public var processed: Bool
```

Whether the bone is already sorted.

Defined in `Sources/ThreeLoaders/Models/ColladaComposer.swift` and module `ThreeLoaders`.

