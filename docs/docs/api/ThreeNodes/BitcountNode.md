---
title: "BitcountNode"
sidebar_label: "BitcountNode"
description: "Counts the bits of an integer value."
---

```swift title="Declaration"
public final class BitcountNode: Node
```

Counts the bits of an integer value.

## Initializers

### init

```swift title="Declaration"
public init(_ method: String, _ aNode: Node)
```

Creates a bit count node.

## Properties

### countTrailingZeros

```swift title="Declaration"
public static let countTrailingZeros = "countTrailingZeros"
/// The leading-zero count method name.
```

The bit count method name.

### countLeadingZeros

```swift title="Declaration"
public static let countLeadingZeros = "countLeadingZeros"
/// The set-bit count method name.
```

### countOneBits

```swift title="Declaration"
public static let countOneBits = "countOneBits"
```

### method

```swift title="Declaration"
public let method: String
```

The bit count method.

### aNode

```swift title="Declaration"
public let aNode: Node
```

The input value node.

### isBitcountNode

```swift title="Declaration"
public var isBitcountNode: Bool
```

Whether this object is a bit count node.

## Methods

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/TSL/TSLMathMoreNodes.swift` and module `ThreeNodes`.

