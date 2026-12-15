---
title: "FullScreenQuad"
sidebar_label: "FullScreenQuad"
description: "A reusable full-screen quad helper for passes that fill the viewport."
---

```swift title="Declaration"
public final class FullScreenQuad
```

A reusable full-screen quad helper for passes that fill the viewport.

The helper renders a `Mesh` with a `PlaneGeometry(2, 2)` through an orthographic camera
spanning clip space. Set the active render target on the renderer before calling
`render(_:)`.

Metal stores render-target rows top-first. The quad flips its texture coordinates when the
material is a `ShaderMaterial` or samples a render-target texture as a `MeshBasicMaterial`
map, so shader passes sample the read buffer upright like Three.js. Shaders that use `vUv`
as a screen-space position see `v = 0` at the top of the image.

```js
const fsQuad = new FullScreenQuad( material );
fsQuad.render( renderer );
```

```swift
let fsQuad = FullScreenQuad(material: material)
fsQuad.render(renderer)
```

## Initializers

### init

```swift title="Declaration"
public convenience init(material: Material)
```

Creates a full-screen quad that renders the given material.

- Parameter material: The material used for the quad.

## Properties

### material

```swift title="Declaration"
public var material: Material
```

The quad's material.

## Methods

### render

```swift title="Declaration"
public func render(_ renderer: MetalRenderer)
```

Renders the quad into the renderer's active target or canvas.

- Parameter renderer: The renderer used for the draw.

### dispose

```swift title="Declaration"
public func dispose()
```

Disposes the quad geometry.

Defined in `Sources/ThreePostprocessing/Core/Pass.swift` and module `ThreePostprocessing`.

