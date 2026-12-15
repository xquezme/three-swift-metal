---
title: "TSWNode"
sidebar_label: "TSWNode"
description: "Public class TSWNode in ThreeObjC."
---

```swift title="Declaration"
public class TSWNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(nodeType: String?)
```

### init (2)

```swift title="Declaration"
@objc public override init()
```

## Properties

### id

```swift title="Declaration"
@objc public var id: Int
```

### nodeType

```swift title="Declaration"
@objc public var nodeType: String?
```

### updateType

```swift title="Declaration"
@objc public var updateType: String
```

### updateBeforeType

```swift title="Declaration"
@objc public var updateBeforeType: String
```

### updateAfterType

```swift title="Declaration"
@objc public var updateAfterType: String
```

### version

```swift title="Declaration"
@objc public var version: Int
```

### name

```swift title="Declaration"
@objc public var name: String
```

### global

```swift title="Declaration"
@objc public var global: Bool
```

### parents

```swift title="Declaration"
@objc public var parents: Bool
```

### assignable

```swift title="Declaration"
@objc public var assignable: Bool
```

### stackTrace

```swift title="Declaration"
@objc public var stackTrace: String?
```

### isNode

```swift title="Declaration"
@objc public var isNode: Bool
```

### type

```swift title="Declaration"
@objc public var type: String
```

### uuid

```swift title="Declaration"
@objc public var uuid: String
```

### needsUpdate

```swift title="Declaration"
@objc public var needsUpdate: Bool
```

### x

```swift title="Declaration"
@objc public var x: TSWNode
```

### y

```swift title="Declaration"
@objc public var y: TSWNode
```

### z

```swift title="Declaration"
@objc public var z: TSWNode
```

### w

```swift title="Declaration"
@objc public var w: TSWNode
```

### xy

```swift title="Declaration"
@objc public var xy: TSWNode
```

### xyz

```swift title="Declaration"
@objc public var xyz: TSWNode
```

### rgb

```swift title="Declaration"
@objc public var rgb: TSWNode
```

### rgba

```swift title="Declaration"
@objc public var rgba: TSWNode
```

### st

```swift title="Declaration"
@objc public var st: TSWNode
```

## Methods

### isCacheable

```swift title="Declaration"
@objc(isCacheableWithBuilder:) public func isCacheable(_ builder: TSWNodeBuilder) -> Bool
```

### customCacheKey

```swift title="Declaration"
@objc public func customCacheKey() -> Int
```

### childNodes

```swift title="Declaration"
@objc public func childNodes() -> [TSWNode]
```

### getChildren

```swift title="Declaration"
@objc public func getChildren() -> [TSWNode]
```

### traverse

```swift title="Declaration"
@objc(traverse:) public func traverse(_ callback: @escaping (TSWNode) -> Void)
```

### getCacheKey

```swift title="Declaration"
@objc(getCacheKeyWithForce:) public func getCacheKey(force: Bool) -> Int
```

### getCacheKey (2)

```swift title="Declaration"
@objc public func getCacheKey() -> Int
```

### getHash

```swift title="Declaration"
@objc(getHashWithBuilder:) public func getHash(_ builder: TSWNodeBuilder) -> String
```

### getScope

```swift title="Declaration"
@objc public func getScope() -> TSWNode
```

### getUpdateType

```swift title="Declaration"
@objc(getUpdateTypeWithFrame:) public func getUpdateType(_ frame: TSWNodeFrame?) -> String
```

### getUpdateBeforeType

```swift title="Declaration"
@objc(getUpdateBeforeTypeWithFrame:) public func getUpdateBeforeType(_ frame: TSWNodeFrame?) -> String
```

### getUpdateAfterType

```swift title="Declaration"
@objc(getUpdateAfterTypeWithFrame:) public func getUpdateAfterType(_ frame: TSWNodeFrame?) -> String
```

### getNodeType

```swift title="Declaration"
@objc(getNodeTypeWithBuilder:) public func getNodeType(_ builder: TSWNodeBuilder) -> String
```

### getElementType

```swift title="Declaration"
@objc(getElementTypeWithBuilder:) public func getElementType(_ builder: TSWNodeBuilder) -> String
```

### getMemberType

```swift title="Declaration"
@objc(getMemberTypeWithBuilder:name:) public func getMemberType(
    _ builder: TSWNodeBuilder,
    _ name: String,
) -> String
```

### isGlobal

```swift title="Declaration"
@objc(isGlobalWithBuilder:) public func isGlobal(_ builder: TSWNodeBuilder) -> Bool
```

### onUpdate

```swift title="Declaration"
public func onUpdate(_ callback: @escaping (TSWNodeFrame) -> Void, updateType: String) -> TSWNode
```

### onFrameUpdate

```swift title="Declaration"
@objc(onFrameUpdate:) public func onFrameUpdate(_ callback: @escaping (TSWNodeFrame) -> Void) -> TSWNode
```

### onRenderUpdate

```swift title="Declaration"
@objc(onRenderUpdate:) public func onRenderUpdate(_ callback: @escaping (TSWNodeFrame) -> Void) -> TSWNode
```

### onObjectUpdate

```swift title="Declaration"
@objc(onObjectUpdate:) public func onObjectUpdate(_ callback: @escaping (TSWNodeFrame) -> Void) -> TSWNode
```

### update

```swift title="Declaration"
@objc(update:) public func update(_ frame: TSWNodeFrame)
```

### updateBefore

```swift title="Declaration"
@objc(updateBefore:) public func updateBefore(_ frame: TSWNodeFrame)
```

### updateAfter

```swift title="Declaration"
@objc(updateAfter:) public func updateAfter(_ frame: TSWNodeFrame)
```

### setup

```swift title="Declaration"
@objc(setupWithBuilder:) public func setup(_ builder: TSWNodeBuilder) -> TSWNode?
```

### analyze

```swift title="Declaration"
@objc(analyzeWithBuilder:output:) public func analyze(_ builder: TSWNodeBuilder, output: TSWNode?)
```

### generate

```swift title="Declaration"
@objc(generateWithBuilder:outputType:) public func generate(
    _ builder: TSWNodeBuilder,
    _ outputType: String?,
) -> String
```

### build

```swift title="Declaration"
@objc(buildWithBuilder:outputType:) public func build(_ builder: TSWNodeBuilder, _ outputType: String?) -> String
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

### add

```swift title="Declaration"
@objc(addNode:) public func add(_ other: TSWNode) -> TSWNode
```

### add (2)

```swift title="Declaration"
@objc(addScalar:) public func add(_ value: CGFloat) -> TSWNode
```

### sub

```swift title="Declaration"
@objc(subNode:) public func sub(_ other: TSWNode) -> TSWNode
```

### sub (2)

```swift title="Declaration"
@objc(subScalar:) public func sub(_ value: CGFloat) -> TSWNode
```

### mul

```swift title="Declaration"
@objc(mulNode:) public func mul(_ other: TSWNode) -> TSWNode
```

### mul (2)

```swift title="Declaration"
@objc(mulScalar:) public func mul(_ value: CGFloat) -> TSWNode
```

### div

```swift title="Declaration"
@objc(divNode:) public func div(_ other: TSWNode) -> TSWNode
```

### div (2)

```swift title="Declaration"
@objc(divScalar:) public func div(_ value: CGFloat) -> TSWNode
```

### mod

```swift title="Declaration"
@objc(modNode:) public func mod(_ other: TSWNode) -> TSWNode
```

### mod (2)

```swift title="Declaration"
@objc(modScalar:) public func mod(_ value: CGFloat) -> TSWNode
```

### negate

```swift title="Declaration"
@objc public func negate() -> TSWNode
```

### equal

```swift title="Declaration"
@objc(equalNode:) public func equal(_ other: TSWNode) -> TSWNode
```

### notEqual

```swift title="Declaration"
@objc(notEqualNode:) public func notEqual(_ other: TSWNode) -> TSWNode
```

### lessThan

```swift title="Declaration"
@objc(lessThanNode:) public func lessThan(_ other: TSWNode) -> TSWNode
```

### greaterThan

```swift title="Declaration"
@objc(greaterThanNode:) public func greaterThan(_ other: TSWNode) -> TSWNode
```

### lessThanEqual

```swift title="Declaration"
@objc(lessThanEqualNode:) public func lessThanEqual(_ other: TSWNode) -> TSWNode
```

### greaterThanEqual

```swift title="Declaration"
@objc(greaterThanEqualNode:) public func greaterThanEqual(_ other: TSWNode) -> TSWNode
```

### and

```swift title="Declaration"
@objc(andNode:) public func and(_ other: TSWNode) -> TSWNode
```

### or

```swift title="Declaration"
@objc(orNode:) public func or(_ other: TSWNode) -> TSWNode
```

### not

```swift title="Declaration"
@objc public func not() -> TSWNode
```

### assign

```swift title="Declaration"
@objc(assign:) public func assign(_ source: TSWNode) -> TSWNode
```

### assign (2)

```swift title="Declaration"
@objc(assignScalar:) public func assign(_ value: CGFloat) -> TSWNode
```

### addAssign

```swift title="Declaration"
@objc(addAssign:) public func addAssign(_ other: TSWNode) -> TSWNode
```

### subAssign

```swift title="Declaration"
@objc(subAssign:) public func subAssign(_ other: TSWNode) -> TSWNode
```

### mulAssign

```swift title="Declaration"
@objc(mulAssign:) public func mulAssign(_ other: TSWNode) -> TSWNode
```

### divAssign

```swift title="Declaration"
@objc(divAssign:) public func divAssign(_ other: TSWNode) -> TSWNode
```

### abs

```swift title="Declaration"
@objc public func abs() -> TSWNode
```

### sign

```swift title="Declaration"
@objc public func sign() -> TSWNode
```

### floor

```swift title="Declaration"
@objc public func floor() -> TSWNode
```

### ceil

```swift title="Declaration"
@objc public func ceil() -> TSWNode
```

### fract

```swift title="Declaration"
@objc public func fract() -> TSWNode
```

### sqrt

```swift title="Declaration"
@objc public func sqrt() -> TSWNode
```

### inverseSqrt

```swift title="Declaration"
@objc public func inverseSqrt() -> TSWNode
```

### sin

```swift title="Declaration"
@objc public func sin() -> TSWNode
```

### cos

```swift title="Declaration"
@objc public func cos() -> TSWNode
```

### tan

```swift title="Declaration"
@objc public func tan() -> TSWNode
```

### asin

```swift title="Declaration"
@objc public func asin() -> TSWNode
```

### acos

```swift title="Declaration"
@objc public func acos() -> TSWNode
```

### atan

```swift title="Declaration"
@objc public func atan() -> TSWNode
```

### atan (2)

```swift title="Declaration"
@objc(atanNode:) public func atan(_ other: TSWNode) -> TSWNode
```

### exp

```swift title="Declaration"
@objc public func exp() -> TSWNode
```

### exp2

```swift title="Declaration"
@objc public func exp2() -> TSWNode
```

### log

```swift title="Declaration"
@objc public func log() -> TSWNode
```

### log2

```swift title="Declaration"
@objc public func log2() -> TSWNode
```

### round

```swift title="Declaration"
@objc public func round() -> TSWNode
```

### trunc

```swift title="Declaration"
@objc public func trunc() -> TSWNode
```

### reciprocal

```swift title="Declaration"
@objc public func reciprocal() -> TSWNode
```

### oneMinus

```swift title="Declaration"
@objc public func oneMinus() -> TSWNode
```

### degrees

```swift title="Declaration"
@objc public func degrees() -> TSWNode
```

### radians

```swift title="Declaration"
@objc public func radians() -> TSWNode
```

### normalize

```swift title="Declaration"
@objc public func normalize() -> TSWNode
```

### length

```swift title="Declaration"
@objc public func length() -> TSWNode
```

### lengthSq

```swift title="Declaration"
@objc public func lengthSq() -> TSWNode
```

### distance

```swift title="Declaration"
@objc(distanceTo:) public func distance(_ other: TSWNode) -> TSWNode
```

### dot

```swift title="Declaration"
@objc(dot:) public func dot(_ other: TSWNode) -> TSWNode
```

### cross

```swift title="Declaration"
@objc(cross:) public func cross(_ other: TSWNode) -> TSWNode
```

### pow

```swift title="Declaration"
@objc(powNode:) public func pow(_ other: TSWNode) -> TSWNode
```

### pow (2)

```swift title="Declaration"
@objc(powScalar:) public func pow(_ value: CGFloat) -> TSWNode
```

### mix

```swift title="Declaration"
@objc(mixWithNode:factorNode:) public func mix(_ other: TSWNode, _ t: TSWNode) -> TSWNode
```

### mix (2)

```swift title="Declaration"
@objc(mixWithNode:factorScalar:) public func mix(_ other: TSWNode, _ t: CGFloat) -> TSWNode
```

### clamp

```swift title="Declaration"
@objc(clampLowNode:highNode:) public func clamp(_ low: TSWNode, _ high: TSWNode) -> TSWNode
```

### clamp (2)

```swift title="Declaration"
@objc(clampLow:high:) public func clamp(_ low: CGFloat, _ high: CGFloat) -> TSWNode
```

### saturate

```swift title="Declaration"
@objc public func saturate() -> TSWNode
```

### min

```swift title="Declaration"
@objc(minNode:) public func min(_ other: TSWNode) -> TSWNode
```

### min (2)

```swift title="Declaration"
@objc(minScalar:) public func min(_ value: CGFloat) -> TSWNode
```

### max

```swift title="Declaration"
@objc(maxNode:) public func max(_ other: TSWNode) -> TSWNode
```

### max (2)

```swift title="Declaration"
@objc(maxScalar:) public func max(_ value: CGFloat) -> TSWNode
```

### step

```swift title="Declaration"
@objc(stepEdgeNode:) public func step(_ edge: TSWNode) -> TSWNode
```

### step (2)

```swift title="Declaration"
@objc(stepEdgeScalar:) public func step(_ edge: CGFloat) -> TSWNode
```

### smoothstep

```swift title="Declaration"
@objc(smoothstepLow:high:) public func smoothstep(_ low: TSWNode, _ high: TSWNode) -> TSWNode
```

### reflect

```swift title="Declaration"
@objc(reflectNormal:) public func reflect(_ normal: TSWNode) -> TSWNode
```

### refract

```swift title="Declaration"
@objc(refractNormal:eta:) public func refract(_ normal: TSWNode, _ eta: TSWNode) -> TSWNode
```

### difference

```swift title="Declaration"
@objc(differenceWithNode:) public func difference(_ other: TSWNode) -> TSWNode
```

### all

```swift title="Declaration"
@objc public func all() -> TSWNode
```

### any

```swift title="Declaration"
@objc public func any() -> TSWNode
```

### dFdx

```swift title="Declaration"
@objc public func dFdx() -> TSWNode
```

### dFdy

```swift title="Declaration"
@objc public func dFdy() -> TSWNode
```

### fwidth

```swift title="Declaration"
@objc public func fwidth() -> TSWNode
```

### transpose

```swift title="Declaration"
@objc public func transpose() -> TSWNode
```

### determinant

```swift title="Declaration"
@objc public func determinant() -> TSWNode
```

### inverse

```swift title="Declaration"
@objc public func inverse() -> TSWNode
```

### faceForward

```swift title="Declaration"
@objc(faceForwardViewDir:normal:) public func faceForward(_ viewDir: TSWNode, _ ref: TSWNode) -> TSWNode
```

### toFloat

```swift title="Declaration"
@objc public func toFloat() -> TSWNode
```

### toInt

```swift title="Declaration"
@objc public func toInt() -> TSWNode
```

### toUint

```swift title="Declaration"
@objc public func toUint() -> TSWNode
```

### toBool

```swift title="Declaration"
@objc public func toBool() -> TSWNode
```

### toVec2

```swift title="Declaration"
@objc public func toVec2() -> TSWNode
```

### toVec3

```swift title="Declaration"
@objc public func toVec3() -> TSWNode
```

### toVec4

```swift title="Declaration"
@objc public func toVec4() -> TSWNode
```

### toColor

```swift title="Declaration"
@objc public func toColor() -> TSWNode
```

### toVar

```swift title="Declaration"
@objc(toVarNamed:) public func toVar(_ name: String?) -> TSWVarNode
```

### toVar (2)

```swift title="Declaration"
@objc public func toVar() -> TSWVarNode
```

### toConst

```swift title="Declaration"
@objc(toConstNamed:) public func toConst(_ name: String?) -> TSWVarNode
```

### toConst (2)

```swift title="Declaration"
@objc public func toConst() -> TSWVarNode
```

### toVarying

```swift title="Declaration"
@objc(toVaryingNamed:) public func toVarying(_ name: String) -> TSWVaryingNode
```

### select

```swift title="Declaration"
@objc(selectIfTrue:elseNode:) public func select(_ ifTrue: TSWNode, _ elseNode: TSWNode?) -> TSWConditionalNode
```

### split

```swift title="Declaration"
@objc(splitComponents:) public func split(_ components: String) -> TSWSplitNode
```

### member

```swift title="Declaration"
@objc(getMember:) public func member(_ name: String) -> TSWMemberNode
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades.swift` and module `ThreeObjC`.

