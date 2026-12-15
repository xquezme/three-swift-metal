---
title: "TSWMaterialXNodeDefs"
sidebar_label: "TSWMaterialXNodeDefs"
description: "Public class TSWMaterialXNodeDefs in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXNodeDefs: NSObject
```

## Methods

### nodeDefNames

```swift title="Declaration"
@objc(nodeDefNamesForCategory:) public static func nodeDefNames(for category: String) -> [String]
```

### resolveNodeDef

```swift title="Declaration"
@objc(resolveNodeDefForNode:type:documentNodeDefs:) public static func resolveNodeDef(
    _ node: TSWMaterialXXMLNode,
    type: String?,
    documentNodeDefs: [TSWMaterialXNodeDef],
) -> TSWMaterialXNodeDef?
```

Defined in `Sources/ThreeObjC/Materials/TSWMaterialXNodeDefs.swift` and module `ThreeObjC`.

