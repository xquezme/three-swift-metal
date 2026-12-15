---
title: "DataUtils"
sidebar_label: "DataUtils"
description: "Utility functions for half-precision floating point data."
---

```swift title="Declaration"
public enum DataUtils
```

Utility functions for half-precision floating point data.

```js
const bits = THREE.DataUtils.toHalfFloat( Math.PI );
const value = THREE.DataUtils.fromHalfFloat( bits );
```

```swift
let bits = DataUtils.toHalfFloat(Float.pi)
let value = DataUtils.fromHalfFloat(bits)
```

## Methods

### toHalfFloat

```swift title="Declaration"
public static func toHalfFloat(_ val: Float) -> UInt16
```

Returns the FP16 bit pattern for the given FP32 value.

Values outside the finite half precision range are clamped to `-65504...65504`.

### fromHalfFloat

```swift title="Declaration"
public static func fromHalfFloat(_ val: UInt16) -> Float
```

Returns the FP32 value represented by the given FP16 bit pattern.

Defined in `Sources/ThreeMath/DataUtils.swift` and module `ThreeMath`.

