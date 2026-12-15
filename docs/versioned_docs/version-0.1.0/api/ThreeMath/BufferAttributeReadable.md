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
var count: Int
```

## Methods

### getX

```swift title="Declaration"
func getX(_ index: Int) -> Float
```

### getY

```swift title="Declaration"
func getY(_ index: Int) -> Float
```

### getZ

```swift title="Declaration"
func getZ(_ index: Int) -> Float
```

### getW

```swift title="Declaration"
func getW(_ index: Int) -> Float
```

Defined in `Sources/ThreeMath/BufferAttributeReadable.swift` and module `ThreeMath`.

