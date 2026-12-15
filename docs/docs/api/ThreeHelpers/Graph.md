---
title: "Graph"
sidebar_label: "Graph"
description: "A native model for the inspector line graph."
---

```swift title="Declaration"
public final class Graph
```

A native model for the inspector line graph.

```js
const graph = new Graph( 512 );
graph.addLine( 'fps', 'var( --color-fps )' );
graph.addPoint( 'fps', 60 );
graph.update();
```

```swift
let graph = Graph()
graph.addLine("fps", "var( --color-fps )")
graph.addPoint("fps", 60)
graph.update()
```

## Nested Types

### ResolvedColor

```swift title="Declaration"
public struct ResolvedColor: Sendable, Equatable
```

A resolved graph color and its transparent gradient end.

#### Properties

##### color

```swift title="Declaration"
public var color: String
```

The stroke color.

##### transparent

```swift title="Declaration"
public var transparent: String
```

### Line

```swift title="Declaration"
public struct Line: Sendable
```

A graph data line.

#### Properties

##### color

```swift title="Declaration"
public var color: String
```

The color string or CSS variable expression.

##### resolved

```swift title="Declaration"
public var resolved: ResolvedColor?
```

The resolved color, or nil.

##### points

```swift title="Declaration"
public var points: [Double]
```

The stored values.

## Initializers

### init

```swift title="Declaration"
public init(maxPoints: Int = 512)
```

Creates a graph.

## Properties

### maxPoints

```swift title="Declaration"
public var maxPoints: Int
```

The maximum number of points for each line.

### lines

```swift title="Declaration"
public var lines: [String: Line] = [:]
```

The graph lines keyed by identifier.

### limit

```swift title="Declaration"
public var limit: Double = 0
```

The current vertical scale limit.

### limitIndex

```swift title="Declaration"
public var limitIndex: Int = 0
```

The frame count since the limit changed.

### domElement

```swift title="Declaration"
public let domElement: InspectorElement
```

The canvas element model.

### width

```swift title="Declaration"
public var width: Double = 0
```

The graph width in points.

### height

```swift title="Declaration"
public var height: Double = 0
```

The graph height in points.

### devicePixelRatio

```swift title="Declaration"
public var devicePixelRatio: Double
```

The display scale factor.

### renderedLines

```swift title="Declaration"
public private(set) var renderedLines: [String: [CGPoint]] = [:]
```

The sampled points from the last draw call.

### drawCount

```swift title="Declaration"
public private(set) var drawCount: Int = 0
```

The number of completed draw calls.

## Methods

### resize

```swift title="Declaration"
public func resize(width: Double, height: Double)
```

Resizes the graph and redraws it.

### addLine

```swift title="Declaration"
public func addLine(id: String, color: String)
```

Adds or replaces a line.

### addPoint

```swift title="Declaration"
public func addPoint(lineId: String, value: Double)
```

Adds a value to a line and trims old points.

### resetLimit

```swift title="Declaration"
public func resetLimit()
```

Resets the vertical scale limit.

### update

```swift title="Declaration"
public func update()
```

Updates the graph size and draws one frame.

### draw

```swift title="Declaration"
public func draw()
```

Draws all lines into sampled canvas points.

### resolveColor

```swift title="Declaration"
public func resolveColor(_ color: String) -> ResolvedColor?
```

Resolves a color string or CSS variable expression.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases graph resources.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

