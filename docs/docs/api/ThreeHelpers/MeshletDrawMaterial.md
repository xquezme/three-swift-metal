---
title: "MeshletDrawMaterial"
sidebar_label: "MeshletDrawMaterial"
description: "A node material that reads live properties from a source material."
---

```swift title="Declaration"
public final class MeshletDrawMaterial: NodeMaterial
```

A node material that reads live properties from a source material.

```js
const material = createDrawMaterial( source, renderer );
```

```swift
let material = createDrawMaterial(source)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### source

```swift title="Declaration"
public weak var source: Material?
```

The source material whose properties are read.

## Methods

### syncFromSource

```swift title="Declaration"
public func syncFromSource()
```

Copies the current source properties to this material.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

