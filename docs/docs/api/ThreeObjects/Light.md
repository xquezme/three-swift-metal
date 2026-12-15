---
title: "Light"
sidebar_label: "Light"
description: "Abstract base class for lights."
---

```swift title="Declaration"
open class Light: Object3D
```

Abstract base class for lights.

```js
const light = new THREE.Light( 0xffffff, 1 );
```

```swift
let light = Light(0xffffff, 1)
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
    _ intensity: CGFloat = 1,
)
```

Creates a light with the given color and intensity.

## Properties

### color

```swift title="Declaration"
public var color: Color = Color(0xffffff)
```

The light's color.

### intensity

```swift title="Declaration"
public var intensity: CGFloat = 1
```

The light's intensity.

### usesInvertedLookAt

```swift title="Declaration"
open override var usesInvertedLookAt: Bool
```

## Methods

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

### toJSON

```swift title="Declaration"
open override func toJSON() -> [String: Any]
```

### toJSON (2)

```swift title="Declaration"
open override func toJSON(_ meta: inout [String: Any]) -> [String: Any]
```

Defined in `Sources/ThreeObjects/Lights/Light.swift` and module `ThreeObjects`.

