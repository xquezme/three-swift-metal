---
title: "ColladaParserSource"
sidebar_label: "ColladaParserSource"
description: "A parsed source array."
---

```swift title="Declaration"
public struct ColladaParserSource: Sendable, Equatable
```

A parsed source array.

## Properties

### array

```swift title="Declaration"
public var array: [CGFloat] = []
```

Floating-point source values.

### names

```swift title="Declaration"
public var names: [String] = []
```

String source values from a name array.

### stride

```swift title="Declaration"
public var stride: Int = 3
```

The element stride.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

