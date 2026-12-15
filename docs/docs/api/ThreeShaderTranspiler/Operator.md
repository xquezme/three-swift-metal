---
title: "Operator"
sidebar_label: "Operator"
description: "Public class Operator in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class Operator: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ type: String, _ left: ASTNode, _ right: ASTNode)
```

## Properties

### left

```swift title="Declaration"
public var left: ASTNode
```

### right

```swift title="Declaration"
public var right: ASTNode
```

### isOperator

```swift title="Declaration"
public override var isOperator: Bool
```

### isAssignment

```swift title="Declaration"
public override var isAssignment: Bool
```

### isNumericExpression

```swift title="Declaration"
public override var isNumericExpression: Bool
```

## Methods

### getType

```swift title="Declaration"
public override func getType() -> String?
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

