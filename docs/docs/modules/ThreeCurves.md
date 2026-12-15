---
title: ThreeCurves
sidebar_label: ThreeCurves
description: Curves, paths, and shapes following the Three.js API.
sidebar_position: 7
---
Build curves, paths, and shapes from control points.

## Curves

```js
const curve = new THREE.CubicBezierCurve(
	new THREE.Vector2( -10, 0 ),
	new THREE.Vector2( -5, 15 ),
	new THREE.Vector2( 20, 15 ),
	new THREE.Vector2( 10, 0 )
);
const points = curve.getPoints( 50 );
const length = curve.getLength();
```

```swift
let curve = CubicBezierCurve(
    Vector2(-10, 0),
    Vector2(-5, 15),
    Vector2(20, 15),
    Vector2(10, 0)
)
let points = curve.getPoints(50)
let length = curve.getLength()
```

## Paths

```js
const path = new THREE.Path();
path.lineTo( 0, 0.8 );
path.quadraticCurveTo( 0, 1, 0.2, 1 );
path.lineTo( 1, 1 );
const points = path.getPoints();
```

```swift
let path = Path()
path.lineTo(0, 0.8)
path.quadraticCurveTo(0, 1, 0.2, 1)
path.lineTo(1, 1)
let points = path.getPoints()
```

## Shapes

```js
const shape = new THREE.Shape();
shape.moveTo( 0, 0 );
shape.lineTo( 10, 0 );
shape.lineTo( 10, 10 );
shape.lineTo( 0, 10 );
const contours = shape.extractPoints( 12 );
```

```swift
let shape = Shape()
shape.moveTo(0, 0)
shape.lineTo(10, 0)
shape.lineTo(10, 10)
shape.lineTo(0, 10)
let contours = shape.extractPoints(12)
```
