---
title: "PropertyBindingList"
sidebar_label: "PropertyBindingList"
description: "A reference list of property bindings owned by an AnimationObjectGroup."
---

```swift title="Declaration"
public final class PropertyBindingList
```

A reference list of property bindings owned by an `AnimationObjectGroup`.

The list stays live while subscribed: entries added or moved by the group
are reflected through the same list instance.

## Properties

### count

```swift title="Declaration"
public var count: Int
```

The number of object slots in the list, including cached objects.

### isEmpty

```swift title="Declaration"
public var isEmpty: Bool
```

Whether the list contains no object slots.

## Subscripts

### subscript

```swift title="Declaration"
public subscript(index: Int) -> PropertyBinding?
```

Returns the binding for the object slot at the given index.

Defined in `Sources/ThreeAnimation/Mixer/PropertyBinding.swift` and module `ThreeAnimation`.

