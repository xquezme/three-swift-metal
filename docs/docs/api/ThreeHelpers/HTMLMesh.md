---
title: "HTMLMesh"
sidebar_label: "HTMLMesh"
description: "Renders a native platform view onto a textured plane mesh."
---

```swift title="Declaration"
public final class HTMLMesh: Mesh
```

Renders a native platform view onto a textured plane mesh.

Native Swift equivalent: the DOM element is an `NSView` on macOS or a `UIView`
on iOS, captured into a `CGImage` texture and forwarded pointer events.

```js
const mesh = new HTMLMesh( domElement );
scene.add( mesh );
```

```swift
let mesh = HTMLMesh(dom: view)
scene.add(mesh)
```

## Initializers

### init

```swift title="Declaration"
public init(dom: AnyObject)
```

Creates an HTML mesh displaying the given platform view.

### init (2)

```swift title="Declaration"
public required init()
```

Creates an empty HTML mesh.

## Methods

### update

```swift title="Declaration"
public func update()
```

Re-captures the platform view into the texture.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases geometry, material, texture, and event listeners.

Defined in `Sources/ThreeHelpers/Effects/HTMLMesh.swift` and module `ThreeHelpers`.

