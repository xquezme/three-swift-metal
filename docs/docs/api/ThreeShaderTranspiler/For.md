---
title: "For"
sidebar_label: "For"
description: "Public class For in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class For: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ initialization: ASTNode?, _ condition: ASTNode?, _ afterthought: ASTNode?, _ body: [ASTNode] = [])
```

## Properties

### initialization

```swift title="Declaration"
public var initialization: ASTNode?
```

### condition

```swift title="Declaration"
public var condition: ASTNode?
```

### afterthought

```swift title="Declaration"
public var afterthought: ASTNode?
```

### body

```swift title="Declaration"
public var body: [ASTNode]
```

### isFor

```swift title="Declaration"
public override var isFor: Bool
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

