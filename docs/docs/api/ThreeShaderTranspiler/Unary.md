---
title: "Unary"
sidebar_label: "Unary"
description: "Public class Unary in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class Unary: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ type: String, _ expression: ASTNode, _ after: Bool = false)
```

## Properties

### expression

```swift title="Declaration"
public var expression: ASTNode
```

### after

```swift title="Declaration"
public var after: Bool
```

### isUnary

```swift title="Declaration"
public override var isUnary: Bool
```

### isAssignment

```swift title="Declaration"
public override var isAssignment: Bool
```

### isNumericExpression

```swift title="Declaration"
public override var isNumericExpression: Bool
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

