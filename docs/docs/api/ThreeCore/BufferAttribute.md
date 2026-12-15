---
title: "BufferAttribute"
sidebar_label: "BufferAttribute"
description: "Stores typed array data for a geometry attribute, such as vertex positions,"
---

```swift title="Declaration"
open class BufferAttribute: EventDispatcher
```

Stores typed array data for a geometry attribute, such as vertex positions,
indices, normals, colors, UVs, or custom attributes.

```js
const attribute = new THREE.BufferAttribute( new Float32Array( [ 0, 0, 0, 1, 0, 0 ] ), 3 );
const x = attribute.getX( 0 );
```

```swift
let attribute = BufferAttribute(TypedArray([0, 0, 0, 1, 0, 0], kind: .float32), 3)
let x = attribute.getX(0)
```

## Initializers

### init

```swift title="Declaration"
public init(_ array: TypedArray = TypedArray(), _ itemSize: Int = 1, _ normalized: Bool = false)
```

## Properties

### id

```swift title="Declaration"
public let id: Int
```

The ID of the buffer attribute.

### name

```swift title="Declaration"
public var name: String = ""
```

The name of the buffer attribute.

### array

```swift title="Declaration"
public var array: TypedArray
```

The typed array holding the attribute data.

### itemSize

```swift title="Declaration"
public var itemSize: Int
```

The number of values associated with each vertex.

### count

```swift title="Declaration"
public private(set) var count: Int
```

The number of items this buffer attribute stores.

### normalized

```swift title="Declaration"
public var normalized: Bool
```

Whether integer data is normalized into the `[0, 1]` or `[-1, 1]` range.

### isPacked

```swift title="Declaration"
public var isPacked: Bool = false
```

Whether the attribute data uses a packed encoding.

### packingMethod

```swift title="Declaration"
public var packingMethod: String?
```

The name of the packing method used for the attribute data.

### bytes

```swift title="Declaration"
public var bytes: Int?
```

The byte size of the packed attribute data.

### usage

```swift title="Declaration"
public var usage: Usage = StaticDrawUsage
```

The intended usage pattern of the data store.

### updateRanges

```swift title="Declaration"
public var updateRanges: [UpdateRange] = []
```

Ranges of data marked for partial GPU upload.

### gpuType

```swift title="Declaration"
public var gpuType: TextureDataType = FloatType
```

The bound GPU type for shader integer attributes.

### version

```swift title="Declaration"
public var version: Int = 0
```

Incremented whenever `needsUpdate` is set to `true`.

### onUploadCallback

```swift title="Declaration"
public var onUploadCallback: (() -> Void)?
```

A callback executed after the renderer transfers data to the GPU.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool
```

Indicates the attribute data needs to be uploaded to the GPU.

## Methods

### setUsage

```swift title="Declaration"
public func setUsage(_ value: Usage) -> Self
```

Sets the usage of this buffer attribute.

### addUpdateRange

```swift title="Declaration"
public func addUpdateRange(_ start: Int, _ count: Int)
```

Adds a range of components to be updated on the GPU.

### clearUpdateRanges

```swift title="Declaration"
public func clearUpdateRanges()
```

Clears all update ranges.

### copy

```swift title="Declaration"
open func copy(_ source: BufferAttribute) -> Self
```

Copies the values of the given buffer attribute to this instance.

### copyAt

```swift title="Declaration"
public func copyAt(_ index1: Int, _ attribute: BufferAttribute, _ index2: Int) -> Self
```

Copies one vector from the given attribute into this attribute.

### copyArray

```swift title="Declaration"
public func copyArray(_ array: TypedArray) -> Self
```

Copies the given typed array data into this buffer attribute.

### copyArray (2)

```swift title="Declaration"
public func copyArray(_ values: [CGFloat]) -> Self
```

Copies the given array data into this buffer attribute.

### applyMatrix3

```swift title="Declaration"
public func applyMatrix3(_ m: Matrix3) -> Self
```

Applies the given 3x3 matrix to the attribute (item sizes 2 and 3).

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

### set

```swift title="Declaration"
public func set(_ value: TypedArray, offset: Int = 0) -> Self
```

Sets array data in this buffer attribute without normalization.

### set (2)

```swift title="Declaration"
public func set(_ value: [CGFloat], offset: Int = 0) -> Self
```

Sets array data in this buffer attribute without normalization.

### fromArray

```swift title="Declaration"
public func fromArray(_ value: TypedArray, _ offset: Int = 0) -> Self
```

Copies array data into this attribute from a typed array.

### fromArray (2)

```swift title="Declaration"
public func fromArray(_ value: [CGFloat], _ offset: Int = 0) -> Self
```

Copies array data into this attribute from an array of floats.

### toArray

```swift title="Declaration"
public func toArray() -> [CGFloat]
```

Returns the attribute data as an array of floats.

### toArray (2)

```swift title="Declaration"
public func toArray(_ target: inout [CGFloat], _ offset: Int = 0) -> [CGFloat]
```

Returns the attribute data as an array of floats, writing into the target.

### equals

```swift title="Declaration"
public func equals(_ attribute: BufferAttribute) -> Bool
```

Returns `true` if the given attribute has the same layout and values.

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

### onUpload

```swift title="Declaration"
public func onUpload(_ callback: @escaping () -> Void) -> Self
```

Sets the callback executed after GPU upload.

### clone

```swift title="Declaration"
open func clone() -> BufferAttribute
```

Returns a new buffer attribute with copied values from this instance.

### toJSON

```swift title="Declaration"
public func toJSON() -> [String: Any]
```

Serializes the buffer attribute into a JSON-compatible dictionary.

### dispose

```swift title="Declaration"
public func dispose()
```

Dispatches a `dispose` event for GPU resources associated with this attribute.

Defined in `Sources/ThreeCore/Buffers/BufferAttribute.swift` and module `ThreeCore`.

