---
title: "ASTNode"
sidebar_label: "ASTNode"
description: "Base class for transpiler AST nodes."
---

```swift title="Declaration"
public class ASTNode
```

Base class for transpiler AST nodes.

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### isASTNode

```swift title="Declaration"
public let isASTNode = true
```

### linker

```swift title="Declaration"
public var linker = ASTLinker()
```

### parent

```swift title="Declaration"
public weak var parent: ASTNode?
```

### type

```swift title="Declaration"
public var type: String?
```

### isNumericExpression

```swift title="Declaration"
open var isNumericExpression: Bool
```

### isAssignment

```swift title="Declaration"
open var isAssignment: Bool
```

### hasAssignment

```swift title="Declaration"
public var hasAssignment: Bool
```

### isProgram

```swift title="Declaration"
public var isProgram: Bool
```

### isComment

```swift title="Declaration"
public var isComment: Bool
```

### isVariableDeclaration

```swift title="Declaration"
public var isVariableDeclaration: Bool
```

### isUniform

```swift title="Declaration"
public var isUniform: Bool
```

### isVarying

```swift title="Declaration"
public var isVarying: Bool
```

### isFunctionParameter

```swift title="Declaration"
public var isFunctionParameter: Bool
```

### isFunctionDeclaration

```swift title="Declaration"
public var isFunctionDeclaration: Bool
```

### isExpression

```swift title="Declaration"
public var isExpression: Bool
```

### isTernary

```swift title="Declaration"
public var isTernary: Bool
```

### isOperator

```swift title="Declaration"
public var isOperator: Bool
```

### isUnary

```swift title="Declaration"
public var isUnary: Bool
```

### isNumber

```swift title="Declaration"
public var isNumber: Bool
```

### isString

```swift title="Declaration"
public var isString: Bool
```

### isConditional

```swift title="Declaration"
public var isConditional: Bool
```

### isFunctionCall

```swift title="Declaration"
public var isFunctionCall: Bool
```

### isReturn

```swift title="Declaration"
public var isReturn: Bool
```

### isDiscard

```swift title="Declaration"
public var isDiscard: Bool
```

### isContinue

```swift title="Declaration"
public var isContinue: Bool
```

### isBreak

```swift title="Declaration"
public var isBreak: Bool
```

### isAccessor

```swift title="Declaration"
public var isAccessor: Bool
```

### isStaticElement

```swift title="Declaration"
public var isStaticElement: Bool
```

### isDynamicElement

```swift title="Declaration"
public var isDynamicElement: Bool
```

### isAccessorElements

```swift title="Declaration"
public var isAccessorElements: Bool
```

### isFor

```swift title="Declaration"
public var isFor: Bool
```

### isWhile

```swift title="Declaration"
public var isWhile: Bool
```

### isSwitch

```swift title="Declaration"
public var isSwitch: Bool
```

### isSwitchCase

```swift title="Declaration"
public var isSwitchCase: Bool
```

### isStructDefinition

```swift title="Declaration"
public var isStructDefinition: Bool
```

## Methods

### getType

```swift title="Declaration"
public func getType() -> String?
```

### getProgram

```swift title="Declaration"
public func getProgram() -> ASTNode?
```

### getParent

```swift title="Declaration"
public func getParent() -> [ASTNode]
```

### initialize

```swift title="Declaration"
public func initialize()
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

