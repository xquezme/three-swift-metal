---
title: "TSLGraphLoaderApplier"
sidebar_label: "TSLGraphLoaderApplier"
description: "Applies parsed TSL graph functions to scene materials."
---

```swift title="Declaration"
public struct TSLGraphLoaderApplier
```

Applies parsed TSL graph functions to scene materials.

The applier reads `material.userData["graphId"]` and calls the matching graph function.

```js
const applier = loader.parse( json );
applier.apply( scene );
```

```swift
let applier = try loader.parse(json)
applier.apply(scene)
```

## Properties

### tslGraphFns

```swift title="Declaration"
public let tslGraphFns: [String: TSLGraphMaterialFunction]
```

The graph functions keyed by graph identifier.

## Methods

### apply

```swift title="Declaration"
public func apply(_ scene: Object3D)
```

Traverses the scene and applies each matching graph to mesh materials.

```js
applier.apply( scene );
```

```swift
applier.apply(scene)
```

Defined in `Sources/ThreeHelpers/Utilities/TSLGraphLoader.swift` and module `ThreeHelpers`.

