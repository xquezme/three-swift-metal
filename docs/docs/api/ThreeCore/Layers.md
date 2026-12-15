---
title: "Layers"
sidebar_label: "Layers"
description: "A layers object assigns an object to one or more of 32 layers numbered"
---

```swift title="Declaration"
public struct Layers: Sendable, Equatable, Hashable
```

A layers object assigns an object to one or more of 32 layers numbered
`0` to `31`, stored as a bit mask.

```js
const layers = new THREE.Layers();
layers.set( 1 );
layers.enable( 2 );
```

```swift
var layers = Layers()
layers.set(1)
layers.enable(2)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### mask

```swift title="Declaration"
public var mask: UInt32
```

The bit mask storing which of the 32 layers this object belongs to.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ layer: Int)
```

Sets membership to the given layer and removes membership of all others.

### enable

```swift title="Declaration"
public mutating func enable(_ layer: Int)
```

Adds membership of the given layer.

### enableAll

```swift title="Declaration"
public mutating func enableAll()
```

Adds membership to all layers.

### toggle

```swift title="Declaration"
public mutating func toggle(_ layer: Int)
```

Toggles membership of the given layer.

### disable

```swift title="Declaration"
public mutating func disable(_ layer: Int)
```

Removes membership of the given layer.

### disableAll

```swift title="Declaration"
public mutating func disableAll()
```

Removes membership from all layers.

### test

```swift title="Declaration"
public func test(_ layers: Layers) -> Bool
```

Returns `true` if this and the given layers have at least one layer in common.

### isEnabled

```swift title="Declaration"
public func isEnabled(_ layer: Int) -> Bool
```

Returns `true` if the given layer is enabled.

Defined in `Sources/ThreeCore/Core/Layers.swift` and module `ThreeCore`.

