---
title: "LOD"
sidebar_label: "LOD"
description: "A component that switches between levels of detail based on distance."
---

```swift title="Declaration"
open class LOD: Object3D
```

A component that switches between levels of detail based on distance.

```js
const lod = new THREE.LOD();
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
for ( let i = 0; i < 3; i ++ ) {
  const mesh = new THREE.Mesh( new THREE.IcosahedronGeometry( 10, 3 - i ), material );
  lod.addLevel( mesh, i * 75 );
}
scene.add( lod );
```

```swift
let lod = LOD()
let material = MeshBasicMaterial(parameters: .init(color: 0xffff00))
for i in 0..<3 {
    let mesh = Mesh(IcosahedronGeometry(10, 3 - i), material)
    lod.addLevel(mesh, Float(i * 75))
}
scene.add(lod)
```

## Nested Types

### Level

```swift title="Declaration"
public struct Level
```

A single level of detail entry.

#### Initializers

##### init

```swift title="Declaration"
public init(object: Object3D, distance: Float, hysteresis: Float = 0)
```

#### Properties

##### object

```swift title="Declaration"
public var object: Object3D
```

The object rendered at this level.

##### distance

```swift title="Declaration"
public var distance: Float
```

The minimum distance at which this level is used.

##### hysteresis

```swift title="Declaration"
public var hysteresis: Float
```

The hysteresis fraction used to avoid flicker at the boundary.

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### levels

```swift title="Declaration"
public var levels: [Level] = []
```

The levels of detail, sorted by distance.

### autoUpdate

```swift title="Declaration"
public var autoUpdate: Bool = true
```

Whether the renderer updates the LOD automatically each frame.

## Methods

### addLevel

```swift title="Declaration"
public func addLevel(_ object: Object3D, _ distance: Float = 0, _ hysteresis: Float = 0) -> Self
```

Adds an object that is displayed at the given distance and beyond.

### removeLevel

```swift title="Declaration"
public func removeLevel(_ distance: Float) -> Bool
```

Removes the level with the given distance and returns whether it was removed.

### getCurrentLevel

```swift title="Declaration"
public func getCurrentLevel() -> Int
```

Returns the currently active level index.

### getObjectForDistance

```swift title="Declaration"
public func getObjectForDistance(_ distance: Float) -> Object3D?
```

Returns the object for the given distance, or `nil` when no levels exist.

### raycast

```swift title="Declaration"
open override func raycast(
    _ raycaster: Raycaster,
    _ intersects: inout [Raycaster.Intersection]
) -> Bool
```

### update

```swift title="Declaration"
public func update(_ camera: Camera)
```

Updates the visible level for the given camera.

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

### toJSON

```swift title="Declaration"
open override func toJSON() -> [String: Any]
```

### toJSON (2)

```swift title="Declaration"
open override func toJSON(_ meta: inout [String: Any]) -> [String: Any]
```

Defined in `Sources/ThreeObjects/LOD.swift` and module `ThreeObjects`.

