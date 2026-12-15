---
title: "TSWMaterialXParseResult"
sidebar_label: "TSWMaterialXParseResult"
description: "Public class TSWMaterialXParseResult in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXParseResult: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    materials: [String: TSWNodeMaterial],
    log: [TSWMaterialXLogEntry],
    errors: [TSWMaterialXLogEntry],
    warnings: [TSWMaterialXLogEntry],
)
```

## Properties

### materials

```swift title="Declaration"
@objc public var materials: [String: TSWNodeMaterial]
```

### log

```swift title="Declaration"
@objc public var log: [TSWMaterialXLogEntry]
```

### errors

```swift title="Declaration"
@objc public var errors: [TSWMaterialXLogEntry]
```

### warnings

```swift title="Declaration"
@objc public var warnings: [TSWMaterialXLogEntry]
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

