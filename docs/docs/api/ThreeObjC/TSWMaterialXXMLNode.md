---
title: "TSWMaterialXXMLNode"
sidebar_label: "TSWMaterialXXMLNode"
description: "Public class TSWMaterialXXMLNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXXMLNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(value: MaterialXXMLNode)
```

### init (2)

```swift title="Declaration"
@objc(initWithElement:attributes:nodePath:) public init(
    element: String,
    attributes: [String: String],
    nodePath: String,
)
```

## Properties

### element

```swift title="Declaration"
@objc public var element: String
```

### nodePath

```swift title="Declaration"
@objc public var nodePath: String
```

### attributes

```swift title="Declaration"
@objc public var attributes: [String: String]
```

### children

```swift title="Declaration"
@objc public var children: [TSWMaterialXXMLNode]
```

## Methods

### getAttribute

```swift title="Declaration"
@objc(getAttributeWithName:) public func getAttribute(_ name: String) -> String?
```

### add

```swift title="Declaration"
@objc(addChild:) public func add(_ child: TSWMaterialXXMLNode)
```

Defined in `Sources/ThreeObjC/Materials/TSWMaterialXParser.swift` and module `ThreeObjC`.

