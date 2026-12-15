---
title: "MorphBlendMesh"
sidebar_label: "MorphBlendMesh"
description: "An animated mesh that can play several morph target animations at once."
---

```swift title="Declaration"
public final class MorphBlendMesh: Mesh
```

An animated mesh that can play several morph target animations at once.

```js
const mesh = new MorphBlendMesh( geometry, material );
mesh.createAnimation( 'walk', 0, 20, 30 );
mesh.playAnimation( 'walk' );
```

```swift
let mesh = MorphBlendMesh(geometry, material)
mesh.createAnimation("walk", start: 0, end: 20, fps: 30)
mesh.playAnimation("walk")
```

## Nested Types

### Animation

```swift title="Declaration"
public final class Animation
```

The state of one morph animation.

#### Properties

##### start

```swift title="Declaration"
public var start: Int
```

The start frame index.

##### end

```swift title="Declaration"
public var end: Int
```

The end frame index.

##### length

```swift title="Declaration"
public var length: Int
```

The number of frames.

##### fps

```swift title="Declaration"
public var fps: CGFloat
```

The playback rate in frames per second.

##### duration

```swift title="Declaration"
public var duration: CGFloat
```

The duration in seconds.

##### lastFrame

```swift title="Declaration"
public var lastFrame: Int
```

The previously displayed frame.

##### currentFrame

```swift title="Declaration"
public var currentFrame: Int
```

The current frame.

##### active

```swift title="Declaration"
public var active: Bool
```

Whether the animation is active.

##### time

```swift title="Declaration"
public var time: CGFloat
```

The current playback time in seconds.

##### direction

```swift title="Declaration"
public var direction: CGFloat
```

The playback direction, either `1` or `-1`.

##### weight

```swift title="Declaration"
public var weight: CGFloat
```

The animation weight.

##### directionBackwards

```swift title="Declaration"
public var directionBackwards: Bool
```

Whether the animation is playing backward.

##### mirroredLoop

```swift title="Declaration"
public var mirroredLoop: Bool
```

Whether the animation loops back and forth.

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ geometry: BufferGeometry, _ material: Material = MeshBasicMaterial())
```

## Properties

### animationsMap

```swift title="Declaration"
public var animationsMap: [String: Animation] = [:]
```

A dictionary of animations keyed by name.

### animationsList

```swift title="Declaration"
public var animationsList: [Animation] = []
```

A list of animations in creation order.

### firstAnimation

```swift title="Declaration"
public var firstAnimation: String?
```

The name of the first animation created by `autoCreateAnimations(fps:)`.

## Methods

### createAnimation

```swift title="Declaration"
public func createAnimation(_ name: String, start: Int, end: Int, fps: CGFloat)
```

Creates a new animation with the given name, frame range, and frame rate.

### autoCreateAnimations

```swift title="Declaration"
public func autoCreateAnimations(_ fps: CGFloat)
```

Creates animations automatically from the morph target names.

### setAnimationDirectionForward

```swift title="Declaration"
public func setAnimationDirectionForward(_ name: String)
```

Sets the playback direction to forward.

### setAnimationDirectionBackward

```swift title="Declaration"
public func setAnimationDirectionBackward(_ name: String)
```

Sets the playback direction to backward.

### setAnimationFPS

```swift title="Declaration"
public func setAnimationFPS(_ name: String, _ fps: CGFloat)
```

Sets the frame rate of the animation.

### setAnimationDuration

```swift title="Declaration"
public func setAnimationDuration(_ name: String, _ duration: CGFloat)
```

Sets the duration of the animation in seconds.

### setAnimationWeight

```swift title="Declaration"
public func setAnimationWeight(_ name: String, weight: CGFloat)
```

Sets the weight of the animation.

### setAnimationTime

```swift title="Declaration"
public func setAnimationTime(_ name: String, _ time: CGFloat)
```

Sets the playback time of the animation in seconds.

### getAnimationTime

```swift title="Declaration"
public func getAnimationTime(_ name: String) -> CGFloat
```

Returns the playback time of the animation in seconds.

### getAnimationDuration

```swift title="Declaration"
public func getAnimationDuration(_ name: String) -> CGFloat
```

Returns the duration of the animation in seconds, or `-1` when missing.

### playAnimation

```swift title="Declaration"
public func playAnimation(_ name: String)
```

Plays the animation from time zero.

### stopAnimation

```swift title="Declaration"
public func stopAnimation(_ name: String)
```

Stops the animation.

### update

```swift title="Declaration"
public func update(_ delta: CGFloat)
```

Updates all active animations by the given delta time in seconds.

Defined in `Sources/ThreeHelpers/Pipeline/MorphBlendMesh.swift` and module `ThreeHelpers`.

