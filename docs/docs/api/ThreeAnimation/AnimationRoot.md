---
title: "AnimationRoot"
sidebar_label: "AnimationRoot"
description: "A root object whose animations can be played by an AnimationMixer."
---

```swift title="Declaration"
public protocol AnimationRoot: AnyObject
```

A root object whose animations can be played by an `AnimationMixer`.

`Object3D` and `AnimationObjectGroup` both conform to this protocol.

## Properties

### uuid

```swift title="Declaration"
var uuid: String
```

The UUID used to key animation bindings.

Defined in `Sources/ThreeAnimation/Mixer/AnimationRoot.swift` and module `ThreeAnimation`.

