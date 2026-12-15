---
title: "TSWMaterialXNodeDef"
sidebar_label: "TSWMaterialXNodeDef"
description: "Public class TSWMaterialXNodeDef in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXNodeDef: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithName:node:version:isDefaultVersion:) public init(
    name: String,
    node: String,
    version: String?,
    isDefaultVersion: Bool,
)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### node

```swift title="Declaration"
@objc public var node: String
```

### version

```swift title="Declaration"
@objc public var version: String?
```

### isDefaultVersion

```swift title="Declaration"
@objc public var isDefaultVersion: Bool
```

### inputNames

```swift title="Declaration"
@objc public var inputNames: [String]
```

### outputNames

```swift title="Declaration"
@objc public var outputNames: [String]
```

## Methods

### inputType

```swift title="Declaration"
@objc(inputTypeForName:) public func inputType(_ name: String) -> String?
```

### outputType

```swift title="Declaration"
@objc(outputTypeForName:) public func outputType(_ name: String) -> String?
```

Defined in `Sources/ThreeObjC/Materials/TSWMaterialXNodeDefs.swift` and module `ThreeObjC`.

