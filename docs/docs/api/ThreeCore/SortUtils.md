---
title: "SortUtils"
sidebar_label: "SortUtils"
description: "Unsigned 32-bit radix sort helpers."
---

```swift title="Declaration"
public enum SortUtils: Sendable
```

Unsigned 32-bit radix sort helpers.

```js
SortUtils.radixSort( array, { get: ( item ) => item.key } );
```

```swift
SortUtils.radixSort(&array) { $0.key }
```

## Methods

### radixSort

```swift title="Declaration"
public static func radixSort<T>(
    _ array: inout [T],
    reversed: Bool = false,
    get: (T) -> UInt32,
)
```

Sorts values by unsigned 32-bit keys with a stable LSD radix sort.
Set `reversed` to `true` for descending order.

### radixSort (2)

```swift title="Declaration"
public static func radixSort(_ array: inout [UInt32], reversed: Bool = false)
```

Sorts unsigned 32-bit values in ascending order. Set `reversed` for descending order.

Defined in `Sources/ThreeCore/Utilities/SortUtils.swift` and module `ThreeCore`.

