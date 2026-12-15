---
title: "InstancedFlow"
sidebar_label: "InstancedFlow"
description: "Instanced flow moving many instances along curves."
---

```swift title="Declaration"
public final class InstancedFlow: Flow
```

Instanced flow moving many instances along curves.

```js
const flow = new InstancedFlow( 10, 2, geometry, material );
```

```swift
let flow = InstancedFlow(count: 10, curveCount: 2, geometry: geometry, material: material)
```

## Initializers

### init

```swift title="Declaration"
public init(count: Int, curveCount: Int, geometry: BufferGeometry, material: Material)
```

## Properties

### offsets

```swift title="Declaration"
public var offsets: [CGFloat]
```

### whichCurve

```swift title="Declaration"
public var whichCurve: [Int]
```

### count

```swift title="Declaration"
public var count: Int
```

## Methods

### writeChanges

```swift title="Declaration"
public func writeChanges(_ index: Int)
```

Writes the instance transform for a flow index.

### moveIndividualAlongCurve

```swift title="Declaration"
public func moveIndividualAlongCurve(_ index: Int, offset: CGFloat)
```

Moves one instance along its current curve.

### setCurve

```swift title="Declaration"
public func setCurve(_ index: Int, curveNo: Int)
```

Assigns one instance to a curve index.

Defined in `Sources/ThreeHelpers/Effects/CurveModifier.swift` and module `ThreeHelpers`.

