---
title: "Fog"
sidebar_label: "Fog"
description: "A linear fog that grows linearly denser with distance."
---

```swift title="Declaration"
open class Fog
```

A linear fog that grows linearly denser with distance.

```js
const scene = new THREE.Scene();
scene.fog = new THREE.Fog( 0xcccccc, 10, 15 );
```

```swift
let scene = Scene()
scene.fog = Fog(0xcccccc, 10, 15)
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
    _ near: CGFloat = 1,
    _ far: CGFloat = 1000,
)
```

Creates fog with the given color, near distance, and far distance.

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

### near

```swift title="Declaration"
public var near: CGFloat
```

The minimum distance at which fog starts to be applied.

### far

```swift title="Declaration"
public var far: CGFloat
```

The maximum distance at which fog stops being applied.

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

Defined in `Sources/ThreeObjects/Scene/Fog.swift` and module `ThreeObjects`.

