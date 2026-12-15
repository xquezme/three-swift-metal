---
title: "ParsedCube"
sidebar_label: "ParsedCube"
description: "The result of parsing an Adobe .CUBE file."
---

```swift title="Declaration"
public struct ParsedCube: Sendable, Equatable
```

The result of parsing an Adobe .CUBE file.

## Initializers

### init

```swift title="Declaration"
public init(title: String = "Imported LUT", size: Int = 0, data: [[Double]] = [])
```

Creates a parsed cube.

## Properties

### title

```swift title="Declaration"
public var title: String
```

The cube title.

### size

```swift title="Declaration"
public var size: Int
```

The cube grid size.

### data

```swift title="Declaration"
public var data: [[Double]]
```

The RGB samples.

### dataLines

```swift title="Declaration"
public var dataLines: [[Double]]
```

The RGB samples. This alias matches the Three.js format.

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

