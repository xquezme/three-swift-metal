---
title: "SVGRenderer"
sidebar_label: "SVGRenderer"
description: "Renders a scene to an SVG element tree."
---

```swift title="Declaration"
public final class SVGRenderer
```

Renders a scene to an SVG element tree.

Native Swift equivalent: geometry is projected with `Projector` and emitted
as `path` elements inside a retained `SVGElement` tree.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an SVG renderer.

## Properties

### domElement

```swift title="Declaration"
public let domElement = SVGElement(tagName: "svg")
```

The root SVG element.

### autoClear

```swift title="Declaration"
public var autoClear = true
```

Whether rendering clears previous child elements first.

### sortObjects

```swift title="Declaration"
public var sortObjects = true
```

Whether projected objects are sorted by render order and depth.

### sortElements

```swift title="Declaration"
public var sortElements = true
```

Whether projected elements are sorted by render order and depth.

### overdraw

```swift title="Declaration"
public var overdraw: CGFloat = 0.5
```

Number of pixels used to overdraw triangle edges.

### outputColorSpace

```swift title="Declaration"
public var outputColorSpace: ColorSpace = SRGBColorSpace
```

The output color space.

### info

```swift title="Declaration"
public var info: [String: [String: Int]] = ["render": ["vertices": 0, "faces": 0]]
```

Render statistics with `vertices` and `faces` counts under `render`.

## Methods

### setQuality

```swift title="Declaration"
public func setQuality(_ value: String)
```

Sets rendering quality to `"high"` or `"low"`.

### setClearColor

```swift title="Declaration"
public func setClearColor(_ value: Color)
```

Sets the clear color.

### setClearColor (2)

```swift title="Declaration"
public func setClearColor(hex: Int)
```

Sets the clear color from a hex value.

### setClearColor (3)

```swift title="Declaration"
public func setClearColor(style: String)
```

Sets the clear color from a CSS style string.

### setPixelRatio

```swift title="Declaration"
public func setPixelRatio(_ value: CGFloat)
```

Pixel ratio is ignored for vector output.

### setSize

```swift title="Declaration"
public func setSize(width: CGFloat, height: CGFloat)
```

Resizes the SVG view box.

### getSize

```swift title="Declaration"
public func getSize() -> (width: CGFloat, height: CGFloat)
```

Returns the current renderer size.

### setPrecision

```swift title="Declaration"
public func setPrecision(_ value: Int?)
```

Sets the number of fractional digits written to path coordinates.

### clear

```swift title="Declaration"
public func clear()
```

Removes all child elements and applies the clear color.

### render

```swift title="Declaration"
public func render(_ scene: Object3D, _ camera: Camera)
```

Renders the scene with the given camera to SVG elements.

Defined in `Sources/ThreeHelpers/Pipeline/SVGRenderer.swift` and module `ThreeHelpers`.

