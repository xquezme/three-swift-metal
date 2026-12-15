---
title: "TSWColladaGeometry"
sidebar_label: "TSWColladaGeometry"
description: "Public class TSWColladaGeometry in ThreeObjC."
---

```swift title="Declaration"
public final class TSWColladaGeometry: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String? = nil
```

### sources

```swift title="Declaration"
@objc public var sources: [String: TSWColladaParserSource] = [:]
```

### vertices

```swift title="Declaration"
@objc public var vertices: [String: String] = [:]
```

### primitives

```swift title="Declaration"
@objc public var primitives: [TSWColladaGeometryPrimitive] = []
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades1.swift` and module `ThreeObjC`.

