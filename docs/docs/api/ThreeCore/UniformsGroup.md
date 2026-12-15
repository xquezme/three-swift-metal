---
title: "UniformsGroup"
sidebar_label: "UniformsGroup"
description: "A group of uniforms that the renderer processes as a single uniform block."
---

```swift title="Declaration"
public final class UniformsGroup: EventDispatcher
```

A group of uniforms that the renderer processes as a single uniform block.

```js
const group = new THREE.UniformsGroup();
group.add( new THREE.Uniform( 1.0 ) );
group.setName( 'values' );
```

```swift
let group = UniformsGroup()
group.add(Uniform(1.0))
group.setName("values")
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### id

```swift title="Declaration"
public let id: Int
```

The ID of the uniforms group.

### name

```swift title="Declaration"
public var name: String = ""
```

The name of the uniforms group.

### usage

```swift title="Declaration"
public var usage: Usage = StaticDrawUsage
```

The buffer usage of the uniforms group.

### uniforms

```swift title="Declaration"
public var uniforms: [Uniform] = []
```

An array holding the uniforms.

## Methods

### add

```swift title="Declaration"
public func add(_ uniform: Uniform) -> Self
```

Adds the given uniform to this uniforms group.

### remove

```swift title="Declaration"
public func remove(_ uniform: Uniform) -> Self
```

Removes the given uniform from this uniforms group.

### setName

```swift title="Declaration"
public func setName(_ name: String) -> Self
```

Sets the name of this uniforms group.

### setUsage

```swift title="Declaration"
public func setUsage(_ value: Usage) -> Self
```

Sets the usage of this uniforms group.

### dispose

```swift title="Declaration"
public func dispose()
```

Dispatches a `dispose` event for GPU resources associated with this group.

### copy

```swift title="Declaration"
public func copy(_ source: UniformsGroup) -> Self
```

Copies the values of the given uniforms group to this instance.

### clone

```swift title="Declaration"
public func clone() -> UniformsGroup
```

Returns a new uniforms group with copied values from this instance.

Defined in `Sources/ThreeCore/Uniforms/UniformsGroup.swift` and module `ThreeCore`.

