---
title: "ImportedCubeModule"
sidebar_label: "ImportedCubeModule"
description: "An imported 3D LUT cube module."
---

```swift title="Declaration"
public final class ImportedCubeModule: Module
```

An imported 3D LUT cube module.

```js
const module = new ImportedCubeModule( 'importedCube_1', cubeInfo, onChange );
```

```swift
let module = ImportedCubeModule(id: "importedCube_1", cubeInfo: cube)
```

## Initializers

### init

```swift title="Declaration"
public init(
    id: String,
    cubeInfo: ImportedCubeInfo = ImportedCubeInfo(),
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
)
```

Creates an imported cube module.

## Properties

### params

```swift title="Declaration"
public var params: ImportedCubeParams
```

The module parameters.

## Methods

### applyPixel

```swift title="Declaration"
public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor
```

### reset

```swift title="Declaration"
public override func reset()
```

### toJSON

```swift title="Declaration"
public override func toJSON() -> [String: Any]
```

### fromJSON

```swift title="Declaration"
public override func fromJSON(_ json: [String: Any])
```

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

