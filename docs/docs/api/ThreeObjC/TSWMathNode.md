---
title: "TSWMathNode"
sidebar_label: "TSWMathNode"
description: "Public class TSWMathNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMathNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(method: String, aNode: TSWNode, bNode: TSWNode?, cNode: TSWNode?, extra: [TSWNode])
```

### init (2)

```swift title="Declaration"
public convenience init(method: String, aNode: TSWNode, bNode: TSWNode?, cNode: TSWNode?)
```

## Properties

### all

```swift title="Declaration"
@objc(methodAll) public static let all = MathNode.all
```

### any

```swift title="Declaration"
@objc(methodAny) public static let any = MathNode.any
```

### radians

```swift title="Declaration"
@objc(methodRadians) public static let radians = MathNode.radians
```

### degrees

```swift title="Declaration"
@objc(methodDegrees) public static let degrees = MathNode.degrees
```

### exp

```swift title="Declaration"
@objc(methodExp) public static let exp = MathNode.exp
```

### exp2

```swift title="Declaration"
@objc(methodExp2) public static let exp2 = MathNode.exp2
```

### log

```swift title="Declaration"
@objc(methodLog) public static let log = MathNode.log
```

### log2

```swift title="Declaration"
@objc(methodLog2) public static let log2 = MathNode.log2
```

### sqrt

```swift title="Declaration"
@objc(methodSqrt) public static let sqrt = MathNode.sqrt
```

### inverseSqrt

```swift title="Declaration"
@objc(methodInverseSqrt) public static let inverseSqrt = MathNode.inverseSqrt
```

### floor

```swift title="Declaration"
@objc(methodFloor) public static let floor = MathNode.floor
```

### ceil

```swift title="Declaration"
@objc(methodCeil) public static let ceil = MathNode.ceil
```

### normalize

```swift title="Declaration"
@objc(methodNormalize) public static let normalize = MathNode.normalize
```

### fract

```swift title="Declaration"
@objc(methodFract) public static let fract = MathNode.fract
```

### sin

```swift title="Declaration"
@objc(methodSin) public static let sin = MathNode.sin
```

### sinh

```swift title="Declaration"
@objc(methodSinh) public static let sinh = MathNode.sinh
```

### cos

```swift title="Declaration"
@objc(methodCos) public static let cos = MathNode.cos
```

### cosh

```swift title="Declaration"
@objc(methodCosh) public static let cosh = MathNode.cosh
```

### tan

```swift title="Declaration"
@objc(methodTan) public static let tan = MathNode.tan
```

### tanh

```swift title="Declaration"
@objc(methodTanh) public static let tanh = MathNode.tanh
```

### asin

```swift title="Declaration"
@objc(methodAsin) public static let asin = MathNode.asin
```

### asinh

```swift title="Declaration"
@objc(methodAsinh) public static let asinh = MathNode.asinh
```

### acos

```swift title="Declaration"
@objc(methodAcos) public static let acos = MathNode.acos
```

### acosh

```swift title="Declaration"
@objc(methodAcosh) public static let acosh = MathNode.acosh
```

### atan

```swift title="Declaration"
@objc(methodAtan) public static let atan = MathNode.atan
```

### atanh

```swift title="Declaration"
@objc(methodAtanh) public static let atanh = MathNode.atanh
```

### abs

```swift title="Declaration"
@objc(methodAbs) public static let abs = MathNode.abs
```

### sign

```swift title="Declaration"
@objc(methodSign) public static let sign = MathNode.sign
```

### length

```swift title="Declaration"
@objc(methodLength) public static let length = MathNode.length
```

### negate

```swift title="Declaration"
@objc(methodNegate) public static let negate = MathNode.negate
```

### oneMinus

```swift title="Declaration"
@objc(methodOneMinus) public static let oneMinus = MathNode.oneMinus
```

### dFdx

```swift title="Declaration"
@objc(methodDFdx) public static let dFdx = MathNode.dFdx
```

### dFdy

```swift title="Declaration"
@objc(methodDFdy) public static let dFdy = MathNode.dFdy
```

### round

```swift title="Declaration"
@objc(methodRound) public static let round = MathNode.round
```

### reciprocal

```swift title="Declaration"
@objc(methodReciprocal) public static let reciprocal = MathNode.reciprocal
```

### trunc

```swift title="Declaration"
@objc(methodTrunc) public static let trunc = MathNode.trunc
```

### fwidth

```swift title="Declaration"
@objc(methodFwidth) public static let fwidth = MathNode.fwidth
```

### transpose

```swift title="Declaration"
@objc(methodTranspose) public static let transpose = MathNode.transpose
```

### determinant

```swift title="Declaration"
@objc(methodDeterminant) public static let determinant = MathNode.determinant
```

### inverse

```swift title="Declaration"
@objc(methodInverse) public static let inverse = MathNode.inverse
```

### min

```swift title="Declaration"
@objc(methodMin) public static let min = MathNode.min
```

### max

```swift title="Declaration"
@objc(methodMax) public static let max = MathNode.max
```

### step

```swift title="Declaration"
@objc(methodStep) public static let step = MathNode.step
```

### reflect

```swift title="Declaration"
@objc(methodReflect) public static let reflect = MathNode.reflect
```

### distance

```swift title="Declaration"
@objc(methodDistance) public static let distance = MathNode.distance
```

### difference

```swift title="Declaration"
@objc(methodDifference) public static let difference = MathNode.difference
```

### dot

```swift title="Declaration"
@objc(methodDot) public static let dot = MathNode.dot
```

### cross

```swift title="Declaration"
@objc(methodCross) public static let cross = MathNode.cross
```

### pow

```swift title="Declaration"
@objc(methodPow) public static let pow = MathNode.pow
```

### transformDirection

```swift title="Declaration"
@objc(methodTransformDirection) public static let transformDirection = MathNode.transformDirection
```

### mix

```swift title="Declaration"
@objc(methodMix) public static let mix = MathNode.mix
```

### clamp

```swift title="Declaration"
@objc(methodClamp) public static let clamp = MathNode.clamp
```

### saturate

```swift title="Declaration"
@objc(methodSaturate) public static let saturate = MathNode.saturate
```

### refract

```swift title="Declaration"
@objc(methodRefract) public static let refract = MathNode.refract
```

### smoothstep

```swift title="Declaration"
@objc(methodSmoothstep) public static let smoothstep = MathNode.smoothstep
```

### faceForward

```swift title="Declaration"
@objc(methodFaceForward) public static let faceForward = MathNode.faceForward
```

### method

```swift title="Declaration"
@objc public var method: String
```

### operands

```swift title="Declaration"
@objc public var operands: [TSWNode]
```

### isMathNode

```swift title="Declaration"
@objc public var isMathNode: Bool
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

