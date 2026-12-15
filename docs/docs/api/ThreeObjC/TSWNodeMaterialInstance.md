---
title: "TSWNodeMaterialInstance"
sidebar_label: "TSWNodeMaterialInstance"
description: "Objective-C facade for NodeMaterialInstance."
---

```swift title="Declaration"
@MainActor @objc(TSWNodeMaterialInstance) public final class TSWNodeMaterialInstance: NSObject
```

Objective-C facade for NodeMaterialInstance.

## Initializers

### init

```swift title="Declaration"
public init(_ material: NodeMaterialInstance)
```

## Properties

### material

```swift title="Declaration"
public let material: NodeMaterialInstance
```

### isNodeMaterialInstance

```swift title="Declaration"
@objc public var isNodeMaterialInstance: Bool
```

### nodeMaterial

```swift title="Declaration"
public var nodeMaterial: NodeMaterial
```

## Methods

### clone

```swift title="Declaration"
@objc public func clone() -> TSWNodeMaterialInstance
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeParityFacades.swift` and module `ThreeObjC`.

