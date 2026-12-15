---
title: "AnimationMixer"
sidebar_label: "AnimationMixer"
description: "A player for animations on objects in a scene."
---

```swift title="Declaration"
public final class AnimationMixer: EventDispatcher
```

A player for animations on objects in a scene.

```js
const mixer = new THREE.AnimationMixer( mesh );
const action = mixer.clipAction( clip );
action.play();
mixer.update( delta );
```

```swift
let mixer = AnimationMixer(mesh)
let action = mixer.clipAction(clip)
action.play()
mixer.update(delta)
```

## Nested Types

### Stats

```swift title="Declaration"
public struct Stats: Sendable
```

Mixer memory statistics.

#### Nested Types

##### Counts

```swift title="Declaration"
public struct Counts: Sendable
```

Usage counts.

###### Properties

###### total

```swift title="Declaration"
public let total: Int
```

###### inUse

```swift title="Declaration"
public let inUse: Int
```

#### Properties

##### actions

```swift title="Declaration"
public let actions: Counts
```

##### bindings

```swift title="Declaration"
public let bindings: Counts
```

##### controlInterpolants

```swift title="Declaration"
public let controlInterpolants: Counts
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

Creates a mixer without a root object.

### init (2)

```swift title="Declaration"
public init(_ root: any AnimationRoot)
```

Creates a mixer for the given root object or animation group.

## Properties

### time

```swift title="Declaration"
public var time: CGFloat = 0
```

The global mixer time in seconds.

### timeScale

```swift title="Declaration"
public var timeScale: CGFloat = 1
```

A scaling factor for the global time.

### stats

```swift title="Declaration"
public var stats: Stats
```

Current mixer statistics.

## Methods

### clipAction

```swift title="Declaration"
public func clipAction(
    _ clip: AnimationClip,
    _ optionalRoot: (any AnimationRoot)? = nil,
    _ blendMode: AnimationBlendMode? = nil,
) -> AnimationAction
```

Returns the action for the given clip, creating it on demand.

### clipAction (2)

```swift title="Declaration"
public func clipAction(
    _ clipName: String,
    _ optionalRoot: (any AnimationRoot)? = nil,
    _ blendMode: AnimationBlendMode? = nil,
) -> AnimationAction?
```

Returns the action for the named clip on the root, creating it on demand.

### existingAction

```swift title="Declaration"
public func existingAction(
    _ clip: AnimationClip,
    _ optionalRoot: (any AnimationRoot)? = nil,
) -> AnimationAction?
```

Returns an existing action for the given clip, if any.

### existingAction (2)

```swift title="Declaration"
public func existingAction(
    _ clipName: String,
    _ optionalRoot: (any AnimationRoot)? = nil,
) -> AnimationAction?
```

Returns an existing action for the named clip, if any.

### stopAllAction

```swift title="Declaration"
public func stopAllAction() -> Self
```

Deactivates all active actions on this mixer.

### update

```swift title="Declaration"
public func update(_ deltaTime: CGFloat) -> Self
```

Advances the global mixer time and updates all active actions.

### setTime

```swift title="Declaration"
public func setTime(_ time: CGFloat) -> Self
```

Sets the global mixer time and updates the animation accordingly.

### getRoot

```swift title="Declaration"
public func getRoot() -> (any AnimationRoot)?
```

Returns this mixer's root object.

### uncacheClip

```swift title="Declaration"
public func uncacheClip(_ clip: AnimationClip)
```

Deallocates cached resources for a clip.

### uncacheRoot

```swift title="Declaration"
public func uncacheRoot(_ root: any AnimationRoot)
```

Deallocates cached resources for a root object.

### uncacheAction

```swift title="Declaration"
public func uncacheAction(
    _ clip: AnimationClip,
    _ optionalRoot: (any AnimationRoot)? = nil,
)
```

Deallocates cached resources for an action.

### uncacheAction (2)

```swift title="Declaration"
public func uncacheAction(
    _ clipName: String,
    _ optionalRoot: (any AnimationRoot)? = nil,
)
```

Deallocates cached resources for an action identified by clip name.

Defined in `Sources/ThreeAnimation/Mixer/AnimationMixer.swift` and module `ThreeAnimation`.

