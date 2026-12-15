---
title: "Node"
sidebar_label: "Node"
description: "Base class for all nodes in a node graph."
---

```swift title="Declaration"
open class Node: EventDispatcher
```

Base class for all nodes in a node graph.

## Initializers

### init

```swift title="Declaration"
public init(_ nodeType: String? = nil)
```

Creates a node with an optional result type.

## Properties

### id

```swift title="Declaration"
public let id: Int
```

The unique node identifier.

### nodeType

```swift title="Declaration"
public var nodeType: String?
```

The node result type, such as `float` or `vec3`.

### updateType

```swift title="Declaration"
public var updateType: NodeUpdateType = .none
```

The update timing of `update(_:)`.

### updateBeforeType

```swift title="Declaration"
public var updateBeforeType: NodeUpdateType = .none
```

The update timing of `updateBefore(_:)`.

### updateAfterType

```swift title="Declaration"
public var updateAfterType: NodeUpdateType = .none
```

The update timing of `updateAfter(_:)`.

### version

```swift title="Declaration"
public var version = 0
```

The node version, incremented by `needsUpdate`.

### name

```swift title="Declaration"
public var name = ""
/// Whether the node is global and declared once.
```

The optional node name.

### global

```swift title="Declaration"
public var global = false
```

### parents

```swift title="Declaration"
public var parents = false
```

Whether parents are tracked during the build.

### assignable

```swift title="Declaration"
public var assignable = false
```

Whether the node can be assigned.

### stackTrace

```swift title="Declaration"
public var stackTrace: String?
```

An optional debugging stack trace.

### isNode

```swift title="Declaration"
public var isNode: Bool
```

Whether this object is a node.

### type

```swift title="Declaration"
public var type: String
```

The node class name.

### uuid

```swift title="Declaration"
public var uuid: String
```

The node UUID, created lazily.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool
```

Setting this property to `true` increments the node version.

### x

```swift title="Declaration"
var x: Node
```

The x component.

### y

```swift title="Declaration"
var y: Node
```

The y component.

### z

```swift title="Declaration"
var z: Node
```

The z component.

### w

```swift title="Declaration"
var w: Node
```

The w component.

### r

```swift title="Declaration"
var r: Node
```

The red component.

### g

```swift title="Declaration"
var g: Node
```

The green component.

### b

```swift title="Declaration"
var b: Node
```

The blue component.

### a

```swift title="Declaration"
var a: Node
```

The alpha component.

### xy

```swift title="Declaration"
var xy: Node
```

The xy swizzle.

### xz

```swift title="Declaration"
var xz: Node
```

The xz swizzle.

### yz

```swift title="Declaration"
var yz: Node
```

The yz swizzle.

### xyz

```swift title="Declaration"
var xyz: Node
```

The xyz swizzle.

### rgb

```swift title="Declaration"
var rgb: Node
```

The rgb swizzle.

### rgba

```swift title="Declaration"
var rgba: Node
```

The rgba swizzle.

### st

```swift title="Declaration"
var st: Node
```

The st swizzle.

## Methods

### isCacheable

```swift title="Declaration"
open func isCacheable(_ builder: NodeBuilder) -> Bool
```

Whether the node allows temporary caching in a variable.

### customCacheKey

```swift title="Declaration"
open func customCacheKey() -> Int
```

Returns a custom component of the node cache key.

### childNodes

```swift title="Declaration"
open func childNodes() -> [Node]
```

Returns the child nodes referenced by this node.

### getChildren

```swift title="Declaration"
public func getChildren() -> [Node]
```

Returns child nodes for traversal.

### traverse

```swift title="Declaration"
public func traverse(_ callback: (Node) -> Void)
```

Traverses this node and its children in depth-first order.

### getCacheKey

```swift title="Declaration"
public func getCacheKey(force: Bool = false) -> Int
```

Returns the node cache key with optional forced recomputation.

### getHash

```swift title="Declaration"
open func getHash(_ builder: NodeBuilder) -> String
```

Returns the node hash used to share equal nodes.

### getScope

```swift title="Declaration"
open func getScope() -> Node
```

Returns the node scope.

### getUpdateType

```swift title="Declaration"
open func getUpdateType(_ frame: NodeFrame? = nil) -> NodeUpdateType
```

Returns the update type for this node.

### getUpdateBeforeType

```swift title="Declaration"
open func getUpdateBeforeType(_ frame: NodeFrame? = nil) -> NodeUpdateType
```

Returns the before-update type for this node.

### getUpdateAfterType

```swift title="Declaration"
open func getUpdateAfterType(_ frame: NodeFrame? = nil) -> NodeUpdateType
```

Returns the after-update type for this node.

### getNodeType

```swift title="Declaration"
open func getNodeType(_ builder: NodeBuilder) -> String
```

Returns the node result type.

### getElementType

```swift title="Declaration"
open func getElementType(_ builder: NodeBuilder) -> String
```

Returns the scalar element type of this node.

### getMemberType

```swift title="Declaration"
open func getMemberType(_ builder: NodeBuilder, _ name: String) -> String
```

Returns a member type for structures.

### isGlobal

```swift title="Declaration"
open func isGlobal(_ builder: NodeBuilder) -> Bool
```

Returns whether this node is global.

### onUpdate

```swift title="Declaration"
public func onUpdate(_ callback: @escaping @MainActor (NodeFrame) -> Void, _ updateType: NodeUpdateType = .frame) -> Self
```

Installs an update callback and update type.

### onFrameUpdate

```swift title="Declaration"
public func onFrameUpdate(_ callback: @escaping @MainActor (NodeFrame) -> Void) -> Self
```

Installs a per-frame update callback.

### onRenderUpdate

```swift title="Declaration"
public func onRenderUpdate(_ callback: @escaping @MainActor (NodeFrame) -> Void) -> Self
```

Installs a per-render update callback.

### onObjectUpdate

```swift title="Declaration"
public func onObjectUpdate(_ callback: @escaping @MainActor (NodeFrame) -> Void) -> Self
```

Installs a per-object update callback.

### update

```swift title="Declaration"
open func update(_ frame: NodeFrame)
```

Invokes the node update callback.

### updateBefore

```swift title="Declaration"
open func updateBefore(_ frame: NodeFrame)
```

Invokes the node before-update callback.

### updateAfter

```swift title="Declaration"
open func updateAfter(_ frame: NodeFrame)
```

Invokes the node after-update callback.

### setup

```swift title="Declaration"
open func setup(_ builder: NodeBuilder) -> Node?
```

Prepares output nodes during the setup stage.

### analyze

```swift title="Declaration"
open func analyze(_ builder: NodeBuilder, _ output: Node? = nil)
```

Analyzes the node graph during the analyze stage.

### generate

```swift title="Declaration"
open func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Generates the shader snippet for this node.

Subclasses return an expression in the node's natural type. The builder converts it to a
requested output type and records any compiler diagnostics.

### build

```swift title="Declaration"
public func build(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Builds this node and returns a shader snippet formatted for `outputType`.

### dispose

```swift title="Declaration"
public func dispose()
```

Dispatches the `dispose` event.

### add

```swift title="Declaration"
func add(_ other: Node) -> Node
```

Adds another node.

### add (2)

```swift title="Declaration"
func add(_ value: Float) -> Node
```

Adds a scalar.

### sub

```swift title="Declaration"
func sub(_ other: Node) -> Node
```

Subtracts another node.

### sub (2)

```swift title="Declaration"
func sub(_ value: Float) -> Node
```

Subtracts a scalar.

### mul

```swift title="Declaration"
func mul(_ other: Node) -> Node
```

Multiplies by another node.

### mul (2)

```swift title="Declaration"
func mul(_ value: Float) -> Node
```

Multiplies by a scalar.

### div

```swift title="Declaration"
func div(_ other: Node) -> Node
```

Divides by another node.

### div (2)

```swift title="Declaration"
func div(_ value: Float) -> Node
```

Divides by a scalar.

### mod

```swift title="Declaration"
func mod(_ other: Node) -> Node
```

Computes the remainder with another node.

### mod (2)

```swift title="Declaration"
func mod(_ value: Float) -> Node
```

Computes the remainder with a scalar.

### negate

```swift title="Declaration"
func negate() -> Node
```

Negates the node.

### equal

```swift title="Declaration"
func equal(_ other: Node) -> Node
```

Tests equality.

### equal (2)

```swift title="Declaration"
func equal(_ value: Float) -> Node
```

Tests equality with a scalar.

### notEqual

```swift title="Declaration"
func notEqual(_ other: Node) -> Node
```

Tests inequality.

### notEqual (2)

```swift title="Declaration"
func notEqual(_ value: Float) -> Node
```

Tests inequality with a scalar.

### lessThan

```swift title="Declaration"
func lessThan(_ other: Node) -> Node
```

Tests less-than.

### lessThan (2)

```swift title="Declaration"
func lessThan(_ value: Float) -> Node
```

Tests less-than with a scalar.

### greaterThan

```swift title="Declaration"
func greaterThan(_ other: Node) -> Node
```

Tests greater-than.

### greaterThan (2)

```swift title="Declaration"
func greaterThan(_ value: Float) -> Node
```

Tests greater-than with a scalar.

### lessThanEqual

```swift title="Declaration"
func lessThanEqual(_ other: Node) -> Node
```

Tests less-than-or-equal.

### lessThanEqual (2)

```swift title="Declaration"
func lessThanEqual(_ value: Float) -> Node
```

Tests less-than-or-equal with a scalar.

### greaterThanEqual

```swift title="Declaration"
func greaterThanEqual(_ other: Node) -> Node
```

Tests greater-than-or-equal.

### greaterThanEqual (2)

```swift title="Declaration"
func greaterThanEqual(_ value: Float) -> Node
```

Tests greater-than-or-equal with a scalar.

### and

```swift title="Declaration"
func and(_ other: Node) -> Node
```

Logical and.

### or

```swift title="Declaration"
func or(_ other: Node) -> Node
```

Logical or.

### not

```swift title="Declaration"
func not() -> Node
```

Logical not.

### xor

```swift title="Declaration"
func xor(_ other: Node) -> Node
```

Logical exclusive-or.

### bitAnd

```swift title="Declaration"
func bitAnd(_ other: Node) -> Node
```

Bitwise and.

### bitOr

```swift title="Declaration"
func bitOr(_ other: Node) -> Node
```

Bitwise or.

### bitXor

```swift title="Declaration"
func bitXor(_ other: Node) -> Node
```

Bitwise xor.

### bitNot

```swift title="Declaration"
func bitNot() -> Node
```

Bitwise not.

### shiftLeft

```swift title="Declaration"
func shiftLeft(_ other: Node) -> Node
```

Shifts left.

### shiftRight

```swift title="Declaration"
func shiftRight(_ other: Node) -> Node
```

Shifts right.

### assign

```swift title="Declaration"
func assign(_ source: Node) -> AssignNode
```

Assigns a source node to this node.

### assign (2)

```swift title="Declaration"
func assign(_ value: Float) -> AssignNode
```

Assigns a scalar to this node.

### addAssign

```swift title="Declaration"
func addAssign(_ other: Node) -> AssignNode
```

Adds and assigns a node.

### addAssign (2)

```swift title="Declaration"
func addAssign(_ value: Float) -> AssignNode
```

Adds and assigns a scalar.

### subAssign

```swift title="Declaration"
func subAssign(_ other: Node) -> AssignNode
```

Subtracts and assigns a node.

### subAssign (2)

```swift title="Declaration"
func subAssign(_ value: Float) -> AssignNode
```

Subtracts and assigns a scalar.

### mulAssign

```swift title="Declaration"
func mulAssign(_ other: Node) -> AssignNode
```

Multiplies and assigns a node.

### mulAssign (2)

```swift title="Declaration"
func mulAssign(_ value: Float) -> AssignNode
```

Multiplies and assigns a scalar.

### divAssign

```swift title="Declaration"
func divAssign(_ other: Node) -> AssignNode
```

Divides and assigns a node.

### divAssign (2)

```swift title="Declaration"
func divAssign(_ value: Float) -> AssignNode
```

Divides and assigns a scalar.

### modAssign

```swift title="Declaration"
func modAssign(_ other: Node) -> AssignNode
```

Modulo and assign.

### modAssign (2)

```swift title="Declaration"
func modAssign(_ value: Float) -> AssignNode
```

Modulo and assign.

### abs

```swift title="Declaration"
func abs() -> Node
```

Returns the absolute value.

### sign

```swift title="Declaration"
func sign() -> Node
```

Returns the sign.

### floor

```swift title="Declaration"
func floor() -> Node
```

Returns the floor.

### ceil

```swift title="Declaration"
func ceil() -> Node
```

Returns the ceiling.

### fract

```swift title="Declaration"
func fract() -> Node
```

Returns the fractional part.

### sqrt

```swift title="Declaration"
func sqrt() -> Node
```

Returns the square root.

### inverseSqrt

```swift title="Declaration"
func inverseSqrt() -> Node
```

Returns the inverse square root.

### sin

```swift title="Declaration"
func sin() -> Node
```

Returns the sine.

### cos

```swift title="Declaration"
func cos() -> Node
```

Returns the cosine.

### tan

```swift title="Declaration"
func tan() -> Node
```

Returns the tangent.

### asin

```swift title="Declaration"
func asin() -> Node
```

Returns the arc sine.

### acos

```swift title="Declaration"
func acos() -> Node
```

Returns the arc cosine.

### atan

```swift title="Declaration"
func atan() -> Node
```

Returns the arc tangent.

### atan (2)

```swift title="Declaration"
func atan(_ other: Node) -> Node
```

Returns the two-argument arc tangent.

### sinh

```swift title="Declaration"
func sinh() -> Node
```

Returns the hyperbolic sine.

### cosh

```swift title="Declaration"
func cosh() -> Node
```

Returns the hyperbolic cosine.

### tanh

```swift title="Declaration"
func tanh() -> Node
```

Returns the hyperbolic tangent.

### exp

```swift title="Declaration"
func exp() -> Node
```

Returns e raised to the input power.

### exp2

```swift title="Declaration"
func exp2() -> Node
```

Returns 2 raised to the input power.

### log

```swift title="Declaration"
func log() -> Node
```

Returns the natural logarithm.

### log2

```swift title="Declaration"
func log2() -> Node
```

Returns the base-2 logarithm.

### round

```swift title="Declaration"
func round() -> Node
```

Returns the rounded value.

### trunc

```swift title="Declaration"
func trunc() -> Node
```

Returns the truncated value.

### reciprocal

```swift title="Declaration"
func reciprocal() -> Node
```

Returns the reciprocal.

### oneMinus

```swift title="Declaration"
func oneMinus() -> Node
```

Returns one minus the value.

### degrees

```swift title="Declaration"
func degrees() -> Node
```

Returns the degrees value.

### radians

```swift title="Declaration"
func radians() -> Node
```

Returns the radians value.

### normalize

```swift title="Declaration"
func normalize() -> Node
```

Normalizes the node.

### length

```swift title="Declaration"
func length() -> Node
```

Returns the length.

### lengthSq

```swift title="Declaration"
func lengthSq() -> Node
```

Returns the squared length.

### distance

```swift title="Declaration"
func distance(_ other: Node) -> Node
```

Returns the distance to another node.

### dot

```swift title="Declaration"
func dot(_ other: Node) -> Node
```

Returns the dot product.

### cross

```swift title="Declaration"
func cross(_ other: Node) -> Node
```

Returns the cross product.

### pow

```swift title="Declaration"
func pow(_ other: Node) -> Node
```

Raises to a power.

### pow (2)

```swift title="Declaration"
func pow(_ value: Float) -> Node
```

Raises to a scalar power.

### mix

```swift title="Declaration"
func mix(_ other: Node, _ t: Node) -> Node
```

Mixes with another node by a factor.

### mix (2)

```swift title="Declaration"
func mix(_ other: Node, _ t: Float) -> Node
```

Mixes with another node by a scalar factor.

### clamp

```swift title="Declaration"
func clamp(_ low: Node, _ high: Node) -> Node
```

Clamps between two nodes.

### clamp (2)

```swift title="Declaration"
func clamp(_ low: Float, _ high: Float) -> Node
```

Clamps between scalar bounds.

### saturate

```swift title="Declaration"
func saturate() -> Node
```

Clamps to the unit range.

### min

```swift title="Declaration"
func min(_ other: Node) -> Node
```

Returns the minimum with another node.

### min (2)

```swift title="Declaration"
func min(_ value: Float) -> Node
```

Returns the minimum with a scalar.

### max

```swift title="Declaration"
func max(_ other: Node) -> Node
```

Returns the maximum with another node.

### max (2)

```swift title="Declaration"
func max(_ value: Float) -> Node
```

Returns the maximum with a scalar.

### step

```swift title="Declaration"
func step(_ edge: Node) -> Node
```

Steps by an edge.

### step (2)

```swift title="Declaration"
func step(_ edge: Float) -> Node
```

Steps by a scalar edge.

### smoothstep

```swift title="Declaration"
func smoothstep(_ low: Node, _ high: Node) -> Node
```

Smooth-steps between bounds.

### reflect

```swift title="Declaration"
func reflect(_ normal: Node) -> Node
```

Reflects about a normal.

### refract

```swift title="Declaration"
func refract(_ normal: Node, _ eta: Node) -> Node
```

Refracts through a normal.

### difference

```swift title="Declaration"
func difference(_ other: Node) -> Node
```

Returns the absolute difference to another node.

### all

```swift title="Declaration"
func all() -> Node
```

Tests whether all components are true.

### any

```swift title="Declaration"
func any() -> Node
```

Tests whether any component is true.

### dFdx

```swift title="Declaration"
func dFdx() -> Node
```

Returns the screen-space x derivative.

### dFdy

```swift title="Declaration"
func dFdy() -> Node
```

Returns the screen-space y derivative.

### fwidth

```swift title="Declaration"
func fwidth() -> Node
```

Returns the derivative width.

### transpose

```swift title="Declaration"
func transpose() -> Node
```

Transposes a matrix.

### determinant

```swift title="Declaration"
func determinant() -> Node
```

Returns the matrix determinant.

### inverse

```swift title="Declaration"
func inverse() -> Node
```

Returns the matrix inverse.

### faceForward

```swift title="Declaration"
func faceForward(_ viewDir: Node, _ ref: Node) -> Node
```

Faces a direction.

### transformDirection

```swift title="Declaration"
func transformDirection(_ matrix: Node) -> Node
```

Transforms a direction by a matrix.

### toFloat

```swift title="Declaration"
func toFloat() -> Node
```

Converts to float.

### toInt

```swift title="Declaration"
func toInt() -> Node
```

Converts to int.

### toUint

```swift title="Declaration"
func toUint() -> Node
```

Converts to unsigned int.

### toBool

```swift title="Declaration"
func toBool() -> Node
```

Converts to bool.

### toVec2

```swift title="Declaration"
func toVec2() -> Node
```

Converts to vec2.

### toVec3

```swift title="Declaration"
func toVec3() -> Node
```

Converts to vec3.

### toVec4

```swift title="Declaration"
func toVec4() -> Node
```

Converts to vec4.

### toColor

```swift title="Declaration"
func toColor() -> Node
```

Converts to color.

### toVar

```swift title="Declaration"
func toVar(_ name: String? = nil) -> VarNode
```

Declares a mutable variable holding this node.

### toConst

```swift title="Declaration"
func toConst(_ name: String? = nil) -> VarNode
```

Declares a read-only variable holding this node.

### toVarying

```swift title="Declaration"
func toVarying(_ name: String = "") -> VaryingNode
```

Interpolates this node between stages.

### select

```swift title="Declaration"
func select(_ ifTrue: Node, _ elseNode: Node? = nil) -> ConditionalNode
```

Selects this value when the current node condition is true.

### cond

```swift title="Declaration"
func cond(_ ifTrue: Node, _ elseNode: Node? = nil) -> ConditionalNode
```

Alias for `select`.

### split

```swift title="Declaration"
func split(_ components: String) -> SplitNode
```

Extracts a swizzle from this node.

### get

```swift title="Declaration"
func get(_ member: String) -> MemberNode
```

Returns a member node for a structure member name.

Defined in `Sources/ThreeNodes/NodeCore.swift` and module `ThreeNodes`.

