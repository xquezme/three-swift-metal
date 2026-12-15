---
title: "AnimationObjectGroup"
sidebar_label: "AnimationObjectGroup"
description: "A group of objects that receives a shared animation state."
---

```swift title="Declaration"
public final class AnimationObjectGroup: AnimationRoot
```

A group of objects that receives a shared animation state.

```js
const group = new THREE.AnimationObjectGroup( meshA, meshB );
const mixer = new THREE.AnimationMixer( group );
```

```swift
let group = AnimationObjectGroup(meshA, meshB)
let mixer = AnimationMixer(group)
```

## Nested Types

### Stats

```swift title="Declaration"
public struct Stats: Sendable
```

Statistics for the objects and property bindings in the group.

#### Nested Types

##### ObjectCounts

```swift title="Declaration"
public struct ObjectCounts: Sendable
```

Object slot counts.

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

##### objects

```swift title="Declaration"
public let objects: ObjectCounts
```

##### bindingsPerObject

```swift title="Declaration"
public let bindingsPerObject: Int
```

## Initializers

### init

```swift title="Declaration"
public init(_ objects: Object3D...)
```

Creates a new animation group.

## Properties

### uuid

```swift title="Declaration"
public let uuid: String
```

The UUID of the group.

### nCachedObjects_

```swift title="Declaration"
public var nCachedObjects_: Int = 0
```

The number of cached objects at the start of the object list.

### stats

```swift title="Declaration"
public var stats: Stats
```

Current group statistics.

## Methods

### add

```swift title="Declaration"
public func add(_ objects: Object3D...)
```

Adds objects to the group.

### remove

```swift title="Declaration"
public func remove(_ objects: Object3D...)
```

Removes objects from the group.

### uncache

```swift title="Declaration"
public func uncache(_ objects: Object3D...)
```

Removes objects from the group and discards their cached bindings.

### subscribe_

```swift title="Declaration"
public func subscribe_(
    _ path: String,
    _ parsedPath: PropertyBinding.ParsedPath? = nil,
) -> PropertyBindingList
```

Subscribes a path and returns the live binding list for the group.

### unsubscribe_

```swift title="Declaration"
public func unsubscribe_(_ path: String)
```

Unsubscribes a path from the group.

Defined in `Sources/ThreeAnimation/Mixer/AnimationObjectGroup.swift` and module `ThreeAnimation`.

