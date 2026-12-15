---
title: "MaterialXXMLNode"
sidebar_label: "MaterialXXMLNode"
description: "XML element node consumed by the MaterialX parser helpers."
---

```swift title="Declaration"
public final class MaterialXXMLNode
```

XML element node consumed by the MaterialX parser helpers.

## Initializers

### init

```swift title="Declaration"
public init(element: String, attributes: [String: String] = [:], nodePath: String = "")
```

## Properties

### element

```swift title="Declaration"
public let element: String
```

The XML element name.

### attributes

```swift title="Declaration"
public let attributes: [String: String]
```

The XML attributes.

### children

```swift title="Declaration"
public var children: [MaterialXXMLNode] = []
```

Child nodes in document order.

### nodePath

```swift title="Declaration"
public var nodePath: String
```

Mesh/document path assigned by the document parser.

## Methods

### getAttribute

```swift title="Declaration"
public func getAttribute(_ name: String) -> String?
```

Returns an attribute value by name.

### add

```swift title="Declaration"
public func add(_ child: MaterialXXMLNode)
```

Appends a child node.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXParser.swift` and module `ThreeLoaders`.

