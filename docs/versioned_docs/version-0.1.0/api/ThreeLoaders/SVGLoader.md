---
title: "SVGLoader"
sidebar_label: "SVGLoader"
description: "Loads SVG documents into ShapePath arrays, colors, and styles."
---

```swift title="Declaration"
open class SVGLoader: Loader
```

Loads SVG documents into `ShapePath` arrays, colors, and styles.

Supported elements are `path`, `rect`, `polygon`, `polyline`, `circle`,
`ellipse`, `line`, `g`, `defs`, `use`, and `style`. Path commands, basic
CSS class/id rules, presentation attributes, inline styles, and SVG
transforms are applied. Gradient fills, filters, and embedded images are not
supported.

```js
const loader = new SVGLoader();
const data = await loader.loadAsync( 'data/svgSample.svg' );

const paths = data.paths;
const group = new THREE.Group();
for ( let i = 0; i < paths.length; i ++ ) {
  const shapes = SVGLoader.createShapes( paths[ i ] );
  const geometry = new THREE.ShapeGeometry( shapes );
  group.add( new THREE.Mesh( geometry, new THREE.MeshBasicMaterial() ) );
}
scene.add( group );
```

```swift
let loader = SVGLoader()
let data = try await loader.loadAsync("data/svgSample.svg") as? SVGResult
let group = Group()
for path in data?.paths ?? [] {
    let shapes = SVGLoader.createShapes(path)
    let geometry = ShapeGeometry(shapes)
    group.add(Mesh(geometry, MeshBasicMaterial()))
}
scene.add(group)
```

## Nested Types

### StrokeStyle

```swift title="Declaration"
public struct StrokeStyle: Sendable, Equatable
```

A stroke style describing line width, color, joins, caps, and miter limit.

#### Initializers

##### init

```swift title="Declaration"
public init(
    strokeColor: String = "#000",
    strokeWidth: Float = 1,
    strokeLineJoin: String = "miter",
    strokeLineCap: String = "butt",
    strokeMiterLimit: Float = 4
)
```

#### Properties

##### strokeColor

```swift title="Declaration"
public var strokeColor: String
```

##### strokeWidth

```swift title="Declaration"
public var strokeWidth: Float
```

##### strokeLineJoin

```swift title="Declaration"
public var strokeLineJoin: String
```

##### strokeLineCap

```swift title="Declaration"
public var strokeLineCap: String
```

##### strokeMiterLimit

```swift title="Declaration"
public var strokeMiterLimit: Float
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### defaultDPI

```swift title="Declaration"
public var defaultDPI: Float = 90
```

Default dots per inch used for unit conversions.

### defaultUnit

```swift title="Declaration"
public var defaultUnit: String = "px"
```

Default unit used when an attribute has no unit suffix.

## Methods

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((SVGResult) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil
)
```

Starts loading an SVG file from the given URL.

```js
loader.load( 'image.svg', ( data ) => console.log( data.paths ) );
```

```swift
loader.load("image.svg") { data in
    print(data.paths.count)
}
```

### load (2)

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil
)
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil
) async throws -> Any
```

Loads an SVG file asynchronously.

```js
const data = await loader.loadAsync( 'image.svg' );
```

```swift
let data = try await loader.loadAsync("image.svg") as? SVGResult
```

### parse

```swift title="Declaration"
public func parse(_ text: String) throws -> SVGResult
```

Parses SVG text and returns the extracted shape paths.

```js
const data = loader.parse( svgText );
```

```swift
let data = try loader.parse(svgText)
```

### parse (2)

```swift title="Declaration"
public func parse(_ data: Data) throws -> SVGResult
```

Parses SVG bytes and returns the extracted shape paths.

### parse (3)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses SVG data through the untyped `Loader` entry point.

### createShapes

```swift title="Declaration"
public static func createShapes(_ shapePath: ShapePath) -> [Shape]
```

Converts a shape path into shapes. Prefer `shapePath.toShapes()`.

### createFillMaterial

```swift title="Declaration"
public static func createFillMaterial(_ shapePath: ShapePath) -> MeshBasicMaterial?
```

Creates a fill material for a parsed shape path.

### createStrokeMaterial

```swift title="Declaration"
public static func createStrokeMaterial(_ shapePath: ShapePath) -> MeshBasicMaterial?
```

Creates a stroke material for a parsed shape path.

### getStrokeStyle

```swift title="Declaration"
public static func getStrokeStyle(
    width: Float = 1,
    color: String = "#000",
    lineJoin: String = "miter",
    lineCap: String = "butt",
    miterLimit: Float = 4
) -> StrokeStyle
```

Returns a stroke style value describing width, color, joins, caps, and miter limit.

### pointsToStroke

```swift title="Declaration"
public static func pointsToStroke(
    _ points: [Vector2],
    _ style: StrokeStyle,
    _ arcDivisions: Float = 12,
    _ minDistance: Float = 0.001
) -> BufferGeometry?
```

Creates a stroke `BufferGeometry` from a point list and stroke style.

### pointsToStrokeWithBuffers

```swift title="Declaration"
public static func pointsToStrokeWithBuffers(
    _ points: [Vector2],
    _ style: StrokeStyle,
    _ arcDivisions: Float = 12,
    _ minDistance: Float = 0.001,
    _ vertices: inout [Float],
    _ normals: inout [Float],
    _ uvs: inout [Float],
    _ vertexOffset: Int = 0
) -> Int
```

Appends stroke geometry from a point list into vertex, normal, and UV buffers.

Defined in `Sources/ThreeLoaders/SVGLoader.swift` and module `ThreeLoaders`.

