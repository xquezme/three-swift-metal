---
title: "BufferAttributeReadable"
sidebar_label: "BufferAttributeReadable"
description: "A source of vector components for fromBufferAttribute(_:_:) methods."
---

```swift title="Declaration"
public protocol BufferAttributeReadable
```

A source of vector components for `fromBufferAttribute(_:_:)` methods.

The concrete `BufferAttribute` in ThreeCore conforms to this protocol. Math types accept any conforming source so they stay independent of the scene modules.

```js
const v = new THREE.Vector3();
v.fromBufferAttribute( attribute, 1 );
```

```swift
var v = Vector3()
v.fromBufferAttribute(attribute, 1)
```

## Properties

### count

```swift title="Declaration"
var count: Int
```

### count (2)

```swift title="Declaration"
public var count: Int
```

## Methods

### getX

```swift title="Declaration"
func getX(_ index: Int) -> CGFloat
```

### getY

```swift title="Declaration"
func getY(_ index: Int) -> CGFloat
```

### getZ

```swift title="Declaration"
func getZ(_ index: Int) -> CGFloat
```

### getW

```swift title="Declaration"
func getW(_ index: Int) -> CGFloat
```

Defined in `Sources/ThreeMath/Camera/BufferAttributeReadable.swift` and module `ThreeMath`.

