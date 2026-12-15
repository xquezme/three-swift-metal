---
title: "UnwrapUVsResult"
sidebar_label: "UnwrapUVsResult"
description: "The result of an unwrap pass."
---

```swift title="Declaration"
public struct UnwrapUVsResult: Sendable
```

The result of an unwrap pass.

## Properties

### attribute

```swift title="Declaration"
public var attribute: String
```

### resolution

```swift title="Declaration"
public var resolution: Int
```

### padding

```swift title="Declaration"
public var padding: Int
```

### texelsPerUnit

```swift title="Declaration"
public var texelsPerUnit: CGFloat
```

### charts

```swift title="Declaration"
public var charts: [UnwrapUVsChart]
```

### meshes

```swift title="Declaration"
public var meshes: [UnwrapUVsMesh]
```

### warnings

```swift title="Declaration"
public var warnings: UnwrapUVsWarnings
```

Defined in `Sources/ThreeHelpers/Pipeline/UnwrapUVs.swift` and module `ThreeHelpers`.

