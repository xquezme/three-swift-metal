---
title: "TSWMaterialXParser"
sidebar_label: "TSWMaterialXParser"
description: "Public class TSWMaterialXParser in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXParser: NSObject
```

## Methods

### parseText

```swift title="Declaration"
@objc(parseMaterialXText:error:) public static func parseText(_ text: String) throws -> TSWMaterialXXMLNode
```

### validateInterfaces

```swift title="Declaration"
@objc(validateInterfacesWithRoot:log:) public static func validateInterfaces(
    _ root: TSWMaterialXXMLNode,
    log: TSWMaterialXLog,
)
```

### parseNodeTree

```swift title="Declaration"
@objc(parseMaterialXNodeTreeWithRoot:createNode:addNode:) public static func parseNodeTree(
    _ root: TSWMaterialXXMLNode,
    createNode: @escaping (TSWMaterialXXMLNode, String) -> TSWMaterialXXMLNode,
    addNode: @escaping (TSWMaterialXXMLNode) -> Void,
) -> TSWMaterialXXMLNode
```

Defined in `Sources/ThreeObjC/Materials/TSWMaterialXParser.swift` and module `ThreeObjC`.

