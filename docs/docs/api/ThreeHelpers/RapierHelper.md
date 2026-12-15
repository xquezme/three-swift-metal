---
title: "RapierHelper"
sidebar_label: "RapierHelper"
description: "Displays collider outlines supplied by a physics debug renderer."
---

```swift title="Declaration"
public final class RapierHelper: LineSegments
```

Displays collider outlines supplied by a physics debug renderer.

Native Swift equivalent: supply a closure that returns vertex and color
float arrays instead of an external Rapier world object.

```js
const helper = new RapierHelper( world );
helper.update();
```

```swift
let helper = RapierHelper { ([vertices], colors) }
helper.update()
```

## Initializers

### init

```swift title="Declaration"
public init(debugRender: @escaping () -> (vertices: [CGFloat], colors: [CGFloat]))
```

Creates a debug helper from a render closure.

### init (2)

```swift title="Declaration"
public required init()
```

Creates an empty debug helper.

## Properties

### debugRender

```swift title="Declaration"
public var debugRender: () -> (vertices: [CGFloat], colors: [CGFloat])
```

The debug render closure returning line vertices and per-vertex colors.

## Methods

### update

```swift title="Declaration"
public func update()
```

Rebuilds position and color attributes from the latest debug render.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases geometry and material resources.

Defined in `Sources/ThreeHelpers/Helpers/RapierHelper.swift` and module `ThreeHelpers`.

