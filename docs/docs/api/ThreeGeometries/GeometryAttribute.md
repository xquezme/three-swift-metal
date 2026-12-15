---
title: "GeometryAttribute"
sidebar_label: "GeometryAttribute"
description: "A buffer attribute stored in a geometry attribute dictionary."
---

```swift title="Declaration"
public protocol GeometryAttribute: AnyObject
```

A buffer attribute stored in a geometry attribute dictionary.

Both `BufferAttribute` and `InterleavedBufferAttribute` conform to this protocol.

## Properties

### name

```swift title="Declaration"
var name: String
```

The name of the attribute.

### itemSize

```swift title="Declaration"
var itemSize: Int
```

The number of values associated with each vertex.

### count

```swift title="Declaration"
var count: Int
```

The number of items stored in the attribute.

### normalized

```swift title="Declaration"
var normalized: Bool
```

Whether integer data is normalized.

### array

```swift title="Declaration"
var array: TypedArray
```

The typed array backing the attribute.

### needsUpdate

```swift title="Declaration"
var needsUpdate: Bool
```

Indicates the attribute data needs to be uploaded to the GPU.

## Methods

### getX

```swift title="Declaration"
func getX(_ index: Int) -> CGFloat
```

Returns the x component of the vector at the given index.

### getY

```swift title="Declaration"
func getY(_ index: Int) -> CGFloat
```

Returns the y component of the vector at the given index.

### getZ

```swift title="Declaration"
func getZ(_ index: Int) -> CGFloat
```

Returns the z component of the vector at the given index.

### getW

```swift title="Declaration"
func getW(_ index: Int) -> CGFloat
```

Returns the w component of the vector at the given index.

### clone

```swift title="Declaration"
func clone() -> BufferAttribute
```

Returns a standalone buffer attribute with copied values.

### toJSON

```swift title="Declaration"
func toJSON() -> [String: Any]
```

Serializes the attribute into a JSON-compatible dictionary.

Defined in `Sources/ThreeGeometries/Core/GeometryTypes.swift` and module `ThreeGeometries`.

