---
title: "TileShadowNodeHelper"
sidebar_label: "TileShadowNodeHelper"
description: "Visual debug helper for TileShadowNode."
---

```swift title="Declaration"
public final class TileShadowNodeHelper: Group
```

Visual debug helper for `TileShadowNode`.

The helper adds one screen-space display quad and one camera helper for each tile.

```js
const helper = new TileShadowNodeHelper( tileShadowNode );
scene.add( helper );
```

```swift
let helper = TileShadowNodeHelper(tileShadowNode: tileShadowNode)
scene.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

Creates a helper with a default tile shadow node.

```js
const helper = new TileShadowNodeHelper( tileShadowNode );
```

```swift
let helper = TileShadowNodeHelper()
```

### init (2)

```swift title="Declaration"
public init(tileShadowNode: TileShadowNode)
```

Creates a helper for a tile shadow node.

```js
const helper = new TileShadowNodeHelper( tileShadowNode );
```

```swift
let helper = TileShadowNodeHelper(tileShadowNode: tileShadowNode)
```

### init (3)

```swift title="Declaration"
public convenience init(tileShadowNode: TileShadowNode?) throws
```

Creates a helper from an optional tile shadow node.

```js
const helper = new TileShadowNodeHelper( tileShadowNode );
```

```swift
let helper = try TileShadowNodeHelper(tileShadowNode: tileShadowNode)
```

## Properties

### tileShadowNode

```swift title="Declaration"
public let tileShadowNode: TileShadowNode
```

The tile shadow node being debugged.

### config

```swift title="Declaration"
public let config: TileShadowNodeConfig
```

The tile shadow configuration.

### tiles

```swift title="Declaration"
public let tiles: [TileShadowTile]
```

The tile subdivisions.

### debugMeshes

```swift title="Declaration"
public private(set) var debugMeshes: [Mesh] = []
```

The debug display meshes.

### shadowCamHelpers

```swift title="Declaration"
public private(set) var shadowCamHelpers: [CameraHelper?] = []
```

The debug shadow camera helpers.

### initialized

```swift title="Declaration"
public private(set) var initialized = false
```

Whether the helper created its debug visuals.

### screenSize

```swift title="Declaration"
public var screenSize: Vector2
```

The viewport size used by the screen-space display quads.

## Methods

### initialize

```swift title="Declaration"
public func initialize()
```

Creates the debug display quads and camera helpers.

```js
helper.init();
```

```swift
helper.initialize()
```

### update

```swift title="Declaration"
public func update()
```

Updates the debug camera helpers.

```js
helper.update();
```

```swift
helper.update()
```

### dispose

```swift title="Declaration"
public override func dispose()
```

Removes all debug objects.

```js
helper.dispose();
```

```swift
helper.dispose()
```

Defined in `Sources/ThreeHelpers/Pipeline/TileShadowNodeHelper.swift` and module `ThreeHelpers`.

