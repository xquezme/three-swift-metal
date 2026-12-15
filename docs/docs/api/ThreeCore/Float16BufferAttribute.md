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
public override func getX(_ index: Int) -> CGFloat
```

### setX

```swift title="Declaration"
public override func setX(_ index: Int, _ x: CGFloat) -> Self
```

### getY

```swift title="Declaration"
public override func getY(_ index: Int) -> CGFloat
```

### setY

```swift title="Declaration"
public override func setY(_ index: Int, _ y: CGFloat) -> Self
```

### getZ

```swift title="Declaration"
public override func getZ(_ index: Int) -> CGFloat
```

### setZ

```swift title="Declaration"
public override func setZ(_ index: Int, _ z: CGFloat) -> Self
```

### getW

```swift title="Declaration"
public override func getW(_ index: Int) -> CGFloat
```

### setW

```swift title="Declaration"
public override func setW(_ index: Int, _ w: CGFloat) -> Self
```

### setXY

```swift title="Declaration"
public override func setXY(_ index: Int, _ x: CGFloat, _ y: CGFloat) -> Self
```

### setXYZ

```swift title="Declaration"
public override func setXYZ(_ index: Int, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self
```

### setXYZW

```swift title="Declaration"
public override func setXYZW(_ index: Int, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> Self
```

Defined in `Sources/ThreeCore/Buffers/BufferAttribute.swift` and module `ThreeCore`.

