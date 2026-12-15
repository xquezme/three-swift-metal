---
title: "GLBufferAttribute"
sidebar_label: "GLBufferAttribute"
description: "A buffer attribute with externally managed GPU buffer state."
---

```swift title="Declaration"
public final class GLBufferAttribute
```

A buffer attribute with externally managed GPU buffer state.

```js
const attribute = new THREE.GLBufferAttribute( buffer, gl.FLOAT, 3, 4, count, false );
```

```swift
let attribute = GLBufferAttribute(buffer, 0, 3, 4, count, false)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ buffer: AnyObject? = nil,
    _ type: Int = 0,
    _ itemSize: Int = 1,
    _ elementSize: Int = 0,
    _ count: Int = 0,
    _ normalized: Bool = false,
)
```

## Properties

### name

```swift title="Declaration"
public var name: String = ""
```

The name of the buffer attribute.

### buffer

```swift title="Declaration"
public var buffer: AnyObject?
```

The external buffer handle.

### type

```swift title="Declaration"
public var type: Int
```

The native data type.

### itemSize

```swift title="Declaration"
public var itemSize: Int
```

The item size.

### elementSize

```swift title="Declaration"
public var elementSize: Int
```

The corresponding size in bytes for `type`.

### count

```swift title="Declaration"
public var count: Int
```

The expected number of vertices in the buffer.

### normalized

```swift title="Declaration"
public var normalized: Bool
```

Whether integer data is normalized.

### version

```swift title="Declaration"
public var version: Int = 0
```

Incremented whenever `needsUpdate` is set to `true`.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool
```

Indicates the attribute data needs to be uploaded to the GPU.

## Methods

### setBuffer

```swift title="Declaration"
public func setBuffer(_ buffer: AnyObject?) -> Self
```

Sets the native buffer handle.

### setType

```swift title="Declaration"
public func setType(_ type: Int, _ elementSize: Int) -> Self
```

Sets the native data type and element size.

### setItemSize

```swift title="Declaration"
public func setItemSize(_ itemSize: Int) -> Self
```

Sets the item size.

### setCount

```swift title="Declaration"
public func setCount(_ count: Int) -> Self
```

Sets the expected number of vertices in the buffer.

Defined in `Sources/ThreeCore/Buffers/GLBufferAttribute.swift` and module `ThreeCore`.

