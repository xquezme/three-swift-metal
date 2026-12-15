---
title: "ParametricFunctions"
sidebar_label: "ParametricFunctions"
description: "Parametric surface functions for ParametricGeometry."
---

```swift title="Declaration"
public enum ParametricFunctions
```

Parametric surface functions for `ParametricGeometry`.

```js
const geometry = new ParametricGeometry( ParametricFunctions.klein, 10, 10 );
```

```swift
let geometry = ParametricGeometry(ParametricFunctions.klein, 10, 10)
```

## Methods

### klein

```swift title="Declaration"
public static func klein(_ u: Float, _ v: Float) -> Vector3
```

Returns a point on a Klein bottle.

### plane

```swift title="Declaration"
public static func plane(_ u: Float, _ v: Float) -> Vector3
```

Returns a point on a flat plane.

### mobius

```swift title="Declaration"
public static func mobius(_ u: Float, _ t: Float) -> Vector3
```

Returns a point on a flat Möbius strip.

### mobius3d

```swift title="Declaration"
public static func mobius3d(_ u: Float, _ t: Float) -> Vector3
```

Returns a point on a volumetric Möbius strip.

Defined in `Sources/ThreeGeometries/ParametricFunctions.swift` and module `ThreeGeometries`.

