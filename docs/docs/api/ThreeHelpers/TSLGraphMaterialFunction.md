---
title: "TSLGraphMaterialFunction"
sidebar_label: "TSLGraphMaterialFunction"
description: "A function that applies one parsed TSL graph to a node material."
---

```swift title="Declaration"
public typealias TSLGraphMaterialFunction = @MainActor (NodeMaterial) -> Void
```

A function that applies one parsed TSL graph to a node material.

```js
const tslGraphFns = loader.parseMaterials( json.materials );
tslGraphFns[ 'mat_4-basic' ]( material );
```

```swift
let tslGraphFns = try loader.parseMaterials(materials)
tslGraphFns["mat_4-basic"]?(material)
```

Defined in `Sources/ThreeHelpers/Utilities/TSLGraphLoader.swift` and module `ThreeHelpers`.

