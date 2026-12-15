---
title: "ColladaSkinBuild"
sidebar_label: "ColladaSkinBuild"
description: "Built skin data used by the controller and geometry builder."
---

```swift title="Declaration"
public struct ColladaSkinBuild: Sendable, Equatable
```

Built skin data used by the controller and geometry builder.

## Properties

### joints

```swift title="Declaration"
public var joints: [ColladaSkinJoint]
```

The joints in controller order.

### indices

```swift title="Declaration"
public var indices: ColladaParserSource
```

The skin index source.

### weights

```swift title="Declaration"
public var weights: ColladaParserSource
```

The skin weight source.

### bindMatrix

```swift title="Declaration"
public var bindMatrix: Matrix4
```

The bind shape matrix.

Defined in `Sources/ThreeLoaders/Models/ColladaComposer.swift` and module `ThreeLoaders`.

