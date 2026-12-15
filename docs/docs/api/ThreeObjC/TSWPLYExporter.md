---
title: "TSWPLYExporter"
sidebar_label: "TSWPLYExporter"
description: "Public class TSWPLYExporter in ThreeObjC."
---

```swift title="Declaration"
public final class TSWPLYExporter: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithBinary:) public init(binary: Bool)
```

### init (2)

```swift title="Declaration"
@objc public override convenience init()
```

## Methods

### parse

```swift title="Declaration"
@objc(parseObject:) public func parse(_ object: TSWObject3D) -> String?
```

### binaryData

```swift title="Declaration"
@objc(binaryDataForObject:) public func binaryData(for object: TSWObject3D) -> Data?
```

Defined in `Sources/ThreeObjC/Helpers/TSWExporters.swift` and module `ThreeObjC`.

