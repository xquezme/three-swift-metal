---
title: "TSWFunctionNode"
sidebar_label: "TSWFunctionNode"
description: "Public class TSWFunctionNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWFunctionNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(name: String, inputs: [TSWNodeFunctionInput], returnType: String, nativeCode: String?)
```

### init (2)

```swift title="Declaration"
public convenience init(name: String, inputs: [TSWNodeFunctionInput], returnType: String)
```

### init (3)

```swift title="Declaration"
public init(
    name: String,
    inputs: [TSWNodeFunctionInput],
    returnType: String,
    body: @escaping ([TSWNode], TSWNodeBuilder) -> TSWNode,
)
```

## Properties

### code

```swift title="Declaration"
@objc public var code: String
```

### includes

```swift title="Declaration"
@objc public var includes: [TSWNode]
```

### language

```swift title="Declaration"
@objc public var language: String
```

### returnType

```swift title="Declaration"
@objc public var returnType: String
```

### inputs

```swift title="Declaration"
@objc public var inputs: [TSWNodeFunctionInput]
```

### nativeCode

```swift title="Declaration"
@objc public var nativeCode: String?
```

### hasBodyBuilder

```swift title="Declaration"
@objc public var hasBodyBuilder: Bool
```

## Methods

### native

```swift title="Declaration"
public static func native(
    name: String,
    inputNames: [String],
    inputTypes: [String],
    returnType: String,
    code: String,
) -> TSWFunctionNode
```

### call

```swift title="Declaration"
@objc public func call(_ arguments: [TSWNode]) -> TSWFunctionCallNode
```

### callNamed

```swift title="Declaration"
public func callNamed(_ arguments: [String: TSWNode]) -> TSWFunctionCallNode
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

