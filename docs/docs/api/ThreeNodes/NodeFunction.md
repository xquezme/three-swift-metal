---
title: "NodeFunction"
sidebar_label: "NodeFunction"
description: "Base class for native node functions."
---

```swift title="Declaration"
open class NodeFunction
```

Base class for native node functions.

## Initializers

### init

```swift title="Declaration"
public init(type: String, inputs: [NodeFunctionInput], name: String = "", precision: String = "")
```

Creates a node function.

## Properties

### type

```swift title="Declaration"
public let type: String
```

The return type.

### inputs

```swift title="Declaration"
public let inputs: [NodeFunctionInput]
```

The function inputs.

### name

```swift title="Declaration"
public var name: String
```

The function name.

### precision

```swift title="Declaration"
public var precision: String
```

An optional precision qualifier.

## Methods

### getCode

```swift title="Declaration"
open func getCode(_ name: String) -> String
```

Returns the native shader code for the function.

Defined in `Sources/ThreeNodes/Core/NodeCore.swift` and module `ThreeNodes`.

