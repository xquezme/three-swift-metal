---
title: "MaterialXNodeDefs"
sidebar_label: "MaterialXNodeDefs"
description: "Registry lookup and nodedef resolution for MaterialX nodes."
---

```swift title="Declaration"
public enum MaterialXNodeDefs
```

Registry lookup and nodedef resolution for MaterialX nodes.

## Methods

### getNodeDefNames

```swift title="Declaration"
public static func getNodeDefNames(_ category: String) -> [String]
```

Returns the names of the standard library node definitions for a category.

### resolveNodeDef

```swift title="Declaration"
public static func resolveNodeDef(
    _ nodeX: MaterialXXMLNode,
    documentNodeDefs: [String: MaterialXNodeDef] = [:],
    type: String? = nil,
) -> MaterialXNodeDef?
```

Resolves a node definition for an XML node instance.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXNodeDefs.swift` and module `ThreeLoaders`.

