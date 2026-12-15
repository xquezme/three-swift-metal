---
title: "CSS3DSprite"
sidebar_label: "CSS3DSprite"
description: "A CSS3D object rendered as a billboard sprite."
---

```swift title="Declaration"
public final class CSS3DSprite: CSS3DObject
```

A CSS3D object rendered as a billboard sprite.

## Initializers

### init

```swift title="Declaration"
public override init(element: AnyObject? = nil)
```

Creates a CSS3D sprite with an optional platform view.

### init (2)

```swift title="Declaration"
public required init()
```

Creates an empty CSS3D sprite.

## Properties

### isCSS3DSprite

```swift title="Declaration"
public let isCSS3DSprite = true
```

Whether this object is a CSS3D sprite.

### rotation2D

```swift title="Declaration"
public var rotation2D: CGFloat = 0
```

The sprite's 2D rotation in radians.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

Copies properties from another CSS3D object.

Defined in `Sources/ThreeHelpers/Pipeline/CSS3DRenderer.swift` and module `ThreeHelpers`.

