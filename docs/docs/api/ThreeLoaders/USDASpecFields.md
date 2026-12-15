---
title: "USDASpecFields"
sidebar_label: "USDASpecFields"
description: "Fields of a USD spec."
---

```swift title="Declaration"
public struct USDASpecFields: Sendable, Equatable
```

Fields of a USD spec.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates empty spec fields.

## Properties

### typeName

```swift title="Declaration"
public var typeName: String?
```

The prim type name.

### upAxis

```swift title="Declaration"
public var upAxis: String?
```

The layer up axis.

### defaultPrim

```swift title="Declaration"
public var defaultPrim: String?
```

The layer default prim name.

### metersPerUnit

```swift title="Declaration"
public var metersPerUnit: Double?
```

The layer meters per unit scale.

### framesPerSecond

```swift title="Declaration"
public var framesPerSecond: Double?
```

The layer frames per second.

### timeCodesPerSecond

```swift title="Declaration"
public var timeCodesPerSecond: Double?
```

The layer time codes per second.

### primChildren

```swift title="Declaration"
public var primChildren: [String]?
```

The child prim names in authored order.

### references

```swift title="Declaration"
public var references: [String]?
```

The authored reference values.

### payload

```swift title="Declaration"
public var payload: String?
```

The authored payload value.

### variantSelection

```swift title="Declaration"
public var variantSelection: [String: String]?
```

The selected variants keyed by variant set name.

### xformOpOrder

```swift title="Declaration"
public var xformOpOrder: [String]?
```

The transform op order list.

### targetPaths

```swift title="Declaration"
public var targetPaths: [String]?
```

The relationship target paths.

### bindMaterialAs

```swift title="Declaration"
public var bindMaterialAs: String?
```

The relationship material binding strength.

### connectionPaths

```swift title="Declaration"
public var connectionPaths: [String]?
```

The attribute connection paths.

### timeSamples

```swift title="Declaration"
public var timeSamples: USDATimeSamples?
```

The attribute time samples.

### default

```swift title="Declaration"
public var `default`: USDAFieldValue?
```

The default attribute value.

### elementSize

```swift title="Declaration"
public var elementSize: Int?
```

The inferred element size for skinning primvars.

Defined in `Sources/ThreeLoaders/Models/USDAParser.swift` and module `ThreeLoaders`.

