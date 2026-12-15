---
title: "Float16BufferAttribute"
sidebar_label: "Float16BufferAttribute"
description: "Convenience attribute backed by 16-bit half-float storage encoded as UInt16."
---

```swift title="Declaration"
public final class Float16BufferAttribute: BufferAttribute
```

Convenience attribute backed by 16-bit half-float storage encoded as `UInt16`.

```js
const attribute = new THREE.Float16BufferAttribute( new Uint16Array( [ 15360 ] ), 1 );
```

```swift
let attribute = Float16BufferAttribute([0x3C00], itemSize: 1)
```

## Initializers

### init

```swift title="Declaration"
public init(_ values: [UInt16] = [], _ itemSize: Int = 1, _ normalized: Bool = false)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> Float16BufferAttribute
```

### getX

```swift title="Declaration"
public override func getX(_ index: Int) -> Float
```

### setX

```swift title="Declaration"
public override func setX(_ index: Int, _ x: Float) -> Self
```

### getY

```swift title="Declaration"
public override func getY(_ index: Int) -> Float
```

### setY

```swift title="Declaration"
public override func setY(_ index: Int, _ y: Float) -> Self
```

### getZ

```swift title="Declaration"
public override func getZ(_ index: Int) -> Float
```

### setZ

```swift title="Declaration"
public override func setZ(_ index: Int, _ z: Float) -> Self
```

### getW

```swift title="Declaration"
public override func getW(_ index: Int) -> Float
```

### setW

```swift title="Declaration"
public override func setW(_ index: Int, _ w: Float) -> Self
```

### setXY

```swift title="Declaration"
public override func setXY(_ index: Int, _ x: Float, _ y: Float) -> Self
```

### setXYZ

```swift title="Declaration"
public override func setXYZ(_ index: Int, _ x: Float, _ y: Float, _ z: Float) -> Self
```

### setXYZW

```swift title="Declaration"
public override func setXYZW(_ index: Int, _ x: Float, _ y: Float, _ z: Float, _ w: Float) -> Self
```

Defined in `Sources/ThreeCore/BufferAttribute.swift` and module `ThreeCore`.

