---
title: "UpdateRange"
sidebar_label: "UpdateRange"
description: "A range of components to update on the GPU."
---

```swift title="Declaration"
public struct UpdateRange: Sendable, Equatable
```

A range of components to update on the GPU.

```js
attribute.addUpdateRange( 0, 12 );
```

```swift
attribute.addUpdateRange(0, 12)
```

## Initializers

### init

```swift title="Declaration"
public init(start: Int, count: Int)
```

## Properties

### start

```swift title="Declaration"
public var start: Int
```

### count

```swift title="Declaration"
public var count: Int
```

Defined in `Sources/ThreeCore/BufferAttribute.swift` and module `ThreeCore`.

