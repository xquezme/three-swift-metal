---
title: "ImportedCubeParams"
sidebar_label: "ImportedCubeParams"
description: "Parameters for ImportedCubeModule."
---

```swift title="Declaration"
public struct ImportedCubeParams: Sendable, Equatable, Codable
```

Parameters for `ImportedCubeModule`.

## Properties

### title

```swift title="Declaration"
public var title: String = "Imported LUT"
/// The cube grid size.
```

The cube title.

### size

```swift title="Declaration"
public var size: Int = 32
```

### dataLines

```swift title="Declaration"
public var dataLines: [[Double]] = []
```

The RGB samples.

### weight

```swift title="Declaration"
public var weight: Double = 1.0
```

The mix weight.

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

