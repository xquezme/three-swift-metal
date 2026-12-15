---
title: "TSWXMLNode"
sidebar_label: "TSWXMLNode"
description: "Objective-C facade for XML nodes."
---

```swift title="Declaration"
@objc(TSWXMLNode) public class TSWXMLNode: NSObject
```

Objective-C facade for XML nodes.

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

Creates an empty XML node.

### init (2)

```swift title="Declaration"
public init(node: XMLNode)
```

Creates a facade around an XML node.

## Properties

### name

```swift title="Declaration"
@objc public var name: String?
```

The node name.

### stringValue

```swift title="Declaration"
@objc public var stringValue: String?
```

The node string value.

Defined in `Sources/ThreeObjC/Helpers/TSWXMLNode.swift` and module `ThreeObjC`.

