---
title: "ShaderTranspilerError"
sidebar_label: "ShaderTranspilerError"
description: "A diagnostic produced while translating a GLSL shader to Metal Shading Language."
---

```swift title="Declaration"
public struct ShaderTranspilerError: Error, Equatable, CustomStringConvertible, Sendable
```

A diagnostic produced while translating a GLSL shader to Metal Shading Language.

Each error records a 1-based line and column in the original GLSL source.

## Nested Types

### Kind

```swift title="Declaration"
public enum Kind: String, Equatable, Sendable
```

The category of a translation failure.

#### Enumeration Cases

##### lexer

```swift title="Declaration"
case lexer
```

The source could not be tokenized.

##### parser

```swift title="Declaration"
case parser
```

The token stream did not match the supported grammar.

##### type

```swift title="Declaration"
case type
```

The shader used types or operations inconsistently.

##### unsupported

```swift title="Declaration"
case unsupported
```

The shader used a construct outside the supported subset.

## Initializers

### init

```swift title="Declaration"
public init(kind: Kind, message: String, line: Int, column: Int)
```

Creates a diagnostic with its kind, message, and source location.

- Parameters:
  - kind: The category of the failure.
  - message: A human-readable explanation of the failure.
  - line: The 1-based source line.
  - column: The 1-based source column.

## Properties

### kind

```swift title="Declaration"
public let kind: Kind
```

The category of the failure.

### message

```swift title="Declaration"
public let message: String
```

A human-readable explanation of the failure.

### line

```swift title="Declaration"
public let line: Int
```

The 1-based line in the GLSL source where the failure occurred.

### column

```swift title="Declaration"
public let column: Int
```

The 1-based column in the GLSL source where the failure occurred.

### description

```swift title="Declaration"
public var description: String
```

A formatted description containing the kind, source location, and message.

Defined in `Sources/ThreeShaderTranspiler/ShaderTranspilerError.swift` and module `ThreeShaderTranspiler`.

