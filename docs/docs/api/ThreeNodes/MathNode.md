---
title: "MathNode"
sidebar_label: "MathNode"
description: "Applies a built-in shader math function to nodes."
---

```swift title="Declaration"
public final class MathNode: Node
```

Applies a built-in shader math function to nodes.

## Initializers

### init

```swift title="Declaration"
public init(_ method: String, _ aNode: Node, _ bNode: Node? = nil, _ cNode: Node? = nil, extra: [Node] = [])
```

Creates a math node.

## Properties

### method

```swift title="Declaration"
public let method: String
```

The math method name.

### operands

```swift title="Declaration"
public let operands: [Node]
```

The input operand nodes.

### isMathNode

```swift title="Declaration"
public var isMathNode: Bool
```

Whether this object is a math node.

### all

```swift title="Declaration"
public static let all = "all"
public static let any = "any"
public static let radians = "radians"
public static let degrees = "degrees"
public static let exp = "exp"
public static let exp2 = "exp2"
public static let log = "log"
public static let log2 = "log2"
public static let sqrt = "sqrt"
public static let inverseSqrt = "inverseSqrt"
public static let floor = "floor"
public static let ceil = "ceil"
public static let normalize = "normalize"
public static let fract = "fract"
public static let sin = "sin"
public static let sinh = "sinh"
public static let cos = "cos"
public static let cosh = "cosh"
public static let tan = "tan"
public static let tanh = "tanh"
public static let asin = "asin"
public static let asinh = "asinh"
public static let acos = "acos"
public static let acosh = "acosh"
public static let atan = "atan"
public static let atanh = "atanh"
public static let abs = "abs"
public static let sign = "sign"
public static let length = "length"
public static let negate = "negate"
public static let oneMinus = "oneMinus"
public static let dFdx = "dFdx"
public static let dFdy = "dFdy"
public static let round = "round"
public static let reciprocal = "reciprocal"
public static let trunc = "trunc"
public static let fwidth = "fwidth"
public static let transpose = "transpose"
public static let determinant = "determinant"
public static let inverse = "inverse"
public static let min = "min"
```

Method name constants mirroring the Three.js node API.

### step

```swift title="Declaration"
public static let step = "step"
public static let reflect = "reflect"
public static let distance = "distance"
public static let difference = "difference"
public static let dot = "dot"
public static let cross = "cross"
public static let pow = "pow"
public static let transformDirection = "transformDirection"
public static let mix = "mix"
public static let clamp = "clamp"
public static let saturate = "saturate"
public static let refract = "refract"
public static let smoothstep = "smoothstep"
public static let faceForward = "faceForward"
```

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

Defined in `Sources/ThreeNodes/Nodes/MathNodes.swift` and module `ThreeNodes`.

