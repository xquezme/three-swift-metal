---
title: "CurveSet"
sidebar_label: "CurveSet"
description: "The master and per-channel tone curves."
---

```swift title="Declaration"
public struct CurveSet: Sendable, Equatable, Codable
```

The master and per-channel tone curves.

## Properties

### rgb

```swift title="Declaration"
public var rgb: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)]
```

The master RGB curve.

### red

```swift title="Declaration"
public var red: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)]
```

The red curve.

### green

```swift title="Declaration"
public var green: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)]
```

The green curve.

### blue

```swift title="Declaration"
public var blue: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1)]
```

The blue curve.

### identity

```swift title="Declaration"
public static let identity = CurveSet()
```

A linear identity curve.

## Subscripts

### subscript

```swift title="Declaration"
public subscript(channel: String) -> [CGPoint]
```

Returns the point list for a channel name.

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

