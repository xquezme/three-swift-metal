---
title: "InterleavedBufferAttribute"
sidebar_label: "InterleavedBufferAttribute"
description: "An attribute view into an InterleavedBuffer."
---

```swift title="Declaration"
public final class InterleavedBufferAttribute
```

An attribute view into an `InterleavedBuffer`.

```js
const attribute = new THREE.InterleavedBufferAttribute( buffer, 3, 0 );
```

```swift
let attribute = InterleavedBufferAttribute(buffer, 3, 0)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ interleavedBuffer: InterleavedBuffer = InterleavedBuffer(),
    _ itemSize: Int = 1,
    _ offset: Int = 0,
    _ normalized: Bool = false,
)
```

## Properties

### name

```swift title="Declaration"
public var name: String = ""
```

The name of the buffer attribute.

### data

```swift title="Declaration"
public var data: InterleavedBuffer
```

The buffer holding the interleaved data.

### itemSize

```swift title="Declaration"
public var itemSize: Int
```

The item size.

### offset

```swift title="Declaration"
public var offset: Int
```

The attribute offset into the buffer.

### normalized

```swift title="Declaration"
public var normalized: Bool
```

Whether the data are normalized.

### count

```swift title="Declaration"
public var count: Int
```

The number of items in this attribute.

### array

```swift title="Declaration"
public var array: TypedArray
```

The array holding the interleaved buffer attribute data.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool
```

Indicates the attribute data needs to be uploaded to the GPU.

## Methods

### applyMatrix4

```swift title="Declaration"
public func applyMatrix4(_ m: Matrix4) -> Self
```

Applies the given 4x4 matrix to the attribute (item size 3).

### applyNormalMatrix

```swift title="Declaration"
public func applyNormalMatrix(_ m: Matrix3) -> Self
```

Applies the given 3x3 normal matrix to the attribute (item size 3).

### transformDirection

```swift title="Declaration"
public func transformDirection(_ m: Matrix4) -> Self
```

Applies the given 4x4 matrix as a direction transform (item size 3).

### getComponent

```swift title="Declaration"
public func getComponent(_ index: Int, _ component: Int) -> CGFloat
```

Returns the component at the given index and component offset.

### setComponent

```swift title="Declaration"
public func setComponent(_ index: Int, _ component: Int, _ value: CGFloat) -> Self
```

Sets the component at the given index and component offset.

### getX

```swift title="Declaration"
public func getX(_ index: Int) -> CGFloat
```

Returns the x component of the vector at the given index.

### setX

```swift title="Declaration"
public func setX(_ index: Int, _ x: CGFloat) -> Self
```

Sets the x component of the vector at the given index.

### getY

```swift title="Declaration"
public func getY(_ index: Int) -> CGFloat
```

Returns the y component of the vector at the given index.

### setY

```swift title="Declaration"
public func setY(_ index: Int, _ y: CGFloat) -> Self
```

Sets the y component of the vector at the given index.

### getZ

```swift title="Declaration"
public func getZ(_ index: Int) -> CGFloat
```

Returns the z component of the vector at the given index.

### setZ

```swift title="Declaration"
public func setZ(_ index: Int, _ z: CGFloat) -> Self
```

Sets the z component of the vector at the given index.

### getW

```swift title="Declaration"
public func getW(_ index: Int) -> CGFloat
```

Returns the w component of the vector at the given index.

### setW

```swift title="Declaration"
public func setW(_ index: Int, _ w: CGFloat) -> Self
```

Sets the w component of the vector at the given index.

### setXY

```swift title="Declaration"
public func setXY(_ index: Int, _ x: CGFloat, _ y: CGFloat) -> Self
```

Sets the x and y components of the vector at the given index.

### setXYZ

```swift title="Declaration"
public func setXYZ(_ index: Int, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self
```

Sets the x, y, and z components of the vector at the given index.

### setXYZW

```swift title="Declaration"
public func setXYZW(_ index: Int, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> Self
```

Sets the x, y, z, and w components of the vector at the given index.

### clone

```swift title="Declaration"
public func clone() -> BufferAttribute
```

Returns a de-interleaved buffer attribute with copied values.

### clone (2)

```swift title="Declaration"
public func clone(_ context: inout InterleavedBuffer.CloneData) -> InterleavedBufferAttribute
```

Returns a cloned interleaved attribute retaining shared interleaved buffers.

### toJSON

```swift title="Declaration"
public func toJSON() -> [String: Any]
```

Serializes the attribute into a de-interleaved JSON-compatible dictionary.

### toJSON (2)

```swift title="Declaration"
public func toJSON(_ context: inout InterleavedBuffer.CloneData) -> [String: Any]
```

Serializes the attribute as a true interleaved attribute.

Defined in `Sources/ThreeCore/Buffers/InterleavedBufferAttribute.swift` and module `ThreeCore`.

