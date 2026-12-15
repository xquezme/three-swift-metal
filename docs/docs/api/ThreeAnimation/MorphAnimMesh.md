---
title: "MorphAnimMesh"
sidebar_label: "MorphAnimMesh"
description: "A mesh with a simple animation playback interface for morph animations."
---

```swift title="Declaration"
public final class MorphAnimMesh: Mesh
```

A mesh with a simple animation playback interface for morph animations.

```js
const mesh = new MorphAnimMesh( geometry, material );
mesh.playAnimation( 'run', 24 );
```

```swift
let mesh = MorphAnimMesh(geometry, material)
try mesh.playAnimation("run", fps: 24)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ geometry: BufferGeometry = BufferGeometry(),
    _ material: Material = MeshBasicMaterial(),
)
```

Creates a morph animation mesh.

## Properties

### mixer

```swift title="Declaration"
public lazy var mixer: AnimationMixer = AnimationMixer(self)
```

The internal animation mixer.

### activeAction

```swift title="Declaration"
public var activeAction: AnimationAction?
```

The current active animation action, or `nil`.

## Methods

### setDirectionForward

```swift title="Declaration"
public func setDirectionForward()
```

Sets the animation playback direction to forward.

### setDirectionBackward

```swift title="Declaration"
public func setDirectionBackward()
```

Sets the animation playback direction to backward.

### playAnimation

```swift title="Declaration"
public func playAnimation(_ label: String, fps: CGFloat) throws
```

Plays the named clip from the mesh animation list.

### updateAnimation

```swift title="Declaration"
public func updateAnimation(_ delta: CGFloat)
```

Advances the internal mixer.

### copy

```swift title="Declaration"
public override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

Copies the mesh and creates a fresh mixer for the copy.

Defined in `Sources/ThreeAnimation/Mixer/MorphAnimMesh.swift` and module `ThreeAnimation`.

