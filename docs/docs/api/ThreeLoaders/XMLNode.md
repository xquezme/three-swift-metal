---
title: "XMLNode"
sidebar_label: "XMLNode"
description: "Minimal XML node used when FoundationXML is unavailable."
---

```swift title="Declaration"
public class XMLNode
```

Minimal XML node used when FoundationXML is unavailable.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty node.

## Properties

### name

```swift title="Declaration"
public var name: String?
```

The element name, or nil for non-element nodes.

### stringValue

```swift title="Declaration"
public var stringValue: String?
```

The textual content of the node.

### children

```swift title="Declaration"
public var children: [XMLNode]?
```

The child nodes.

### kind

```swift title="Declaration"
public var kind: XMLNodeKind = .element
```

The node kind.

### attributes

```swift title="Declaration"
public var attributes: [XMLNode] = []
```

The attribute nodes when this node is an element.

### parent

```swift title="Declaration"
public weak var parent: XMLNode?
```

The parent node, if any.

## Methods

### attribute

```swift title="Declaration"
public func attribute(forName name: String) -> XMLNode?
```

Returns the attribute node with the given name.

### elements

```swift title="Declaration"
public func elements(forName name: String) -> [XMLNode]
```

Returns direct element children with the given name.

### attribute (2)

```swift title="Declaration"
public static func attribute(withName name: String, stringValue value: String) -> Any
```

Creates an attribute node.

### addAttribute

```swift title="Declaration"
public func addAttribute(_ attribute: XMLNode)
```

Appends an attribute node to this element.

Defined in `Sources/ThreeLoaders/Utilities/FoundationXMLFallback.swift` and module `ThreeLoaders`.

