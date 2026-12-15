---
title: "TreeGenerator"
sidebar_label: "TreeGenerator"
description: "A procedural tree mesh generator using tapered tube branches."
---

```swift title="Declaration"
public final class TreeGenerator
```

A procedural tree mesh generator using tapered tube branches.

```js
const tree = new TreeGenerator().setSeed( 1 ).setLevels( 4 ).build();
```

```swift
let tree = TreeGenerator().setSeed(1).setLevels(4).build()
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Generator defaults matching the Three.js parameter set.

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### seed

```swift title="Declaration"
public var seed: CGFloat = 1
```

##### levels

```swift title="Declaration"
public var levels: Int = 4
```

##### children

```swift title="Declaration"
public var children: [Int] = [3, 12, 8]
```

##### branchAngle

```swift title="Declaration"
public var branchAngle: [CGFloat] = [38, 50, 58]
```

##### angleVariance

```swift title="Declaration"
public var angleVariance: CGFloat = 14
```

##### lengthRatio

```swift title="Declaration"
public var lengthRatio: CGFloat = 0.62
```

##### lengthVariance

```swift title="Declaration"
public var lengthVariance: CGFloat = 0
```

##### branchLengthFalloff

```swift title="Declaration"
public var branchLengthFalloff: CGFloat = 0
```

##### trunkLength

```swift title="Declaration"
public var trunkLength: CGFloat = 9
```

##### trunkRadius

```swift title="Declaration"
public var trunkRadius: CGFloat = 0.42
```

##### taper

```swift title="Declaration"
public var taper: CGFloat = 0.55
```

##### taperCurve

```swift title="Declaration"
public var taperCurve: CGFloat = 0.7
```

##### rootFlare

```swift title="Declaration"
public var rootFlare: CGFloat = 0.6
```

##### flareFrac

```swift title="Declaration"
public var flareFrac: CGFloat = 0.18
```

##### radiusExponent

```swift title="Declaration"
public var radiusExponent: CGFloat = 2.3
```

##### minRadius

```swift title="Declaration"
public var minRadius: CGFloat = 0.05
```

##### minLength

```swift title="Declaration"
public var minLength: CGFloat = 0.6
```

##### droop

```swift title="Declaration"
public var droop: CGFloat = 0.05
```

##### upPull

```swift title="Declaration"
public var upPull: CGFloat = 0.3
```

##### gnarl

```swift title="Declaration"
public var gnarl: [CGFloat] = [0.05, 0.16, 0.26, 0.32]
```

##### radialSegments

```swift title="Declaration"
public var radialSegments: Int = 6
```

##### sectionLength

```swift title="Declaration"
public var sectionLength: CGFloat = 1.3
```

##### childStart

```swift title="Declaration"
public var childStart: CGFloat = 0.12
```

##### trunkClear

```swift title="Declaration"
public var trunkClear: CGFloat = 0.25
```

## Initializers

### init

```swift title="Declaration"
public init(material: Material? = nil)
```

## Properties

### defaults

```swift title="Declaration"
public static let defaults = Options()
```

### material

```swift title="Declaration"
public var material: Material?
```

### parameters

```swift title="Declaration"
public var parameters = Options()
```

## Methods

### setSeed

```swift title="Declaration"
@discardableResult public func setSeed(_ value: CGFloat) -> TreeGenerator
```

### setLevels

```swift title="Declaration"
@discardableResult public func setLevels(_ value: Int) -> TreeGenerator
```

### setChildren

```swift title="Declaration"
@discardableResult public func setChildren(_ value: [Int]) -> TreeGenerator
```

### setBranchAngle

```swift title="Declaration"
@discardableResult public func setBranchAngle(_ value: [CGFloat]) -> TreeGenerator
```

### setAngleVariance

```swift title="Declaration"
@discardableResult public func setAngleVariance(_ value: CGFloat) -> TreeGenerator
```

### setLengthRatio

```swift title="Declaration"
@discardableResult public func setLengthRatio(_ value: CGFloat) -> TreeGenerator
```

### setLengthVariance

```swift title="Declaration"
@discardableResult public func setLengthVariance(_ value: CGFloat) -> TreeGenerator
```

### setBranchLengthFalloff

```swift title="Declaration"
@discardableResult public func setBranchLengthFalloff(_ value: CGFloat) -> TreeGenerator
```

### setTrunkLength

```swift title="Declaration"
@discardableResult public func setTrunkLength(_ value: CGFloat) -> TreeGenerator
```

### setTrunkRadius

```swift title="Declaration"
@discardableResult public func setTrunkRadius(_ value: CGFloat) -> TreeGenerator
```

### setTaper

```swift title="Declaration"
@discardableResult public func setTaper(_ value: CGFloat) -> TreeGenerator
```

### setTaperCurve

```swift title="Declaration"
@discardableResult public func setTaperCurve(_ value: CGFloat) -> TreeGenerator
```

### setRootFlare

```swift title="Declaration"
@discardableResult public func setRootFlare(_ value: CGFloat) -> TreeGenerator
```

### setFlareFrac

```swift title="Declaration"
@discardableResult public func setFlareFrac(_ value: CGFloat) -> TreeGenerator
```

### setRadiusExponent

```swift title="Declaration"
@discardableResult public func setRadiusExponent(_ value: CGFloat) -> TreeGenerator
```

### setMinRadius

```swift title="Declaration"
@discardableResult public func setMinRadius(_ value: CGFloat) -> TreeGenerator
```

### setMinLength

```swift title="Declaration"
@discardableResult public func setMinLength(_ value: CGFloat) -> TreeGenerator
```

### setDroop

```swift title="Declaration"
@discardableResult public func setDroop(_ value: CGFloat) -> TreeGenerator
```

### setUpPull

```swift title="Declaration"
@discardableResult public func setUpPull(_ value: CGFloat) -> TreeGenerator
```

### setGnarl

```swift title="Declaration"
@discardableResult public func setGnarl(_ value: [CGFloat]) -> TreeGenerator
```

### setRadialSegments

```swift title="Declaration"
@discardableResult public func setRadialSegments(_ value: Int) -> TreeGenerator
```

### setSectionLength

```swift title="Declaration"
@discardableResult public func setSectionLength(_ value: CGFloat) -> TreeGenerator
```

### setChildStart

```swift title="Declaration"
@discardableResult public func setChildStart(_ value: CGFloat) -> TreeGenerator
```

### setTrunkClear

```swift title="Declaration"
@discardableResult public func setTrunkClear(_ value: CGFloat) -> TreeGenerator
```

### build

```swift title="Declaration"
public func build() -> Mesh
```

Builds a fresh tree mesh from the current parameters.

Defined in `Sources/ThreeHelpers/Generators/TreeGenerator.swift` and module `ThreeHelpers`.

