---
title: "FogExp2"
sidebar_label: "FogExp2"
description: "An exponential squared fog."
---

```swift title="Declaration"
open class FogExp2
```

An exponential squared fog.

```js
const scene = new THREE.Scene();
scene.fog = new THREE.FogExp2( 0xcccccc, 0.002 );
```

```swift
let scene = Scene()
scene.fog = FogExp2(0xcccccc, 0.002)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ color: any MaterialColorConvertible,
    _ density: CGFloat = 0.00025,
)
```

Creates fog with the given color and density.

## Properties

### name

```swift title="Declaration"
public var name: String = ""
```

The name of the fog.

### color

```swift title="Declaration"
public var color: Color
```

The fog color.

### density

```swift title="Declaration"
public var density: CGFloat
```

How quickly the fog grows dense.

## Methods

### clone

```swift title="Declaration"
open func clone() -> Self
```

Returns a new fog with copied values from this instance.

### toJSON

```swift title="Declaration"
public func toJSON() -> [String: Any]
```

Serializes the fog into a JSON-compatible dictionary.

### cloneFog

```swift title="Declaration"
public func cloneFog() -> any SceneFog
```

Defined in `Sources/ThreeObjects/Scene/FogExp2.swift` and module `ThreeObjects`.

