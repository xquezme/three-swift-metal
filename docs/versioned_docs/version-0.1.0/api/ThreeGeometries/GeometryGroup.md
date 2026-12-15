---
title: "GeometryGroup"
sidebar_label: "GeometryGroup"
description: "A contiguous range of vertices or indices assigned to one material."
---

```swift title="Declaration"
public struct GeometryGroup: Sendable, Equatable, Hashable
```

A contiguous range of vertices or indices assigned to one material.

```js
geometry.addGroup( 0, 6, 0 );
geometry.addGroup( 6, 6, 1 );
```

```swift
geometry.addGroup(0, 6, 0)
geometry.addGroup(6, 6, 1)
```

## Initializers

### init

```swift title="Declaration"
public init(start: Int, count: Int, materialIndex: Int = 0)
```

## Properties

### start

```swift title="Declaration"
public var start: Int
```

The first element in this draw call.

### count

```swift title="Declaration"
public var count: Int
```

The number of vertices or indices in this draw call.

### materialIndex

```swift title="Declaration"
public var materialIndex: Int
```

The material array index used for this group.

Defined in `Sources/ThreeGeometries/GeometryTypes.swift` and module `ThreeGeometries`.

