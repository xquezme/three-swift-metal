---
title: "SVGObject"
sidebar_label: "SVGObject"
description: "A scene object whose custom SVG node is inserted by SVGRenderer."
---

```swift title="Declaration"
open class SVGObject: Object3D
```

A scene object whose custom SVG node is inserted by `SVGRenderer`.

## Initializers

### init

```swift title="Declaration"
public init(node: SVGElement = SVGElement())
```

Creates an SVG object with the given node.

### init (2)

```swift title="Declaration"
public required init()
```

Creates an SVG object with a group node.

## Properties

### isSVGObject

```swift title="Declaration"
public let isSVGObject = true
```

Whether this object is an SVG object.

### node

```swift title="Declaration"
public var node: SVGElement
```

The SVG node rendered at the object's projected position.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

Copies properties from another SVG object.

Defined in `Sources/ThreeHelpers/Pipeline/SVGRenderer.swift` and module `ThreeHelpers`.

