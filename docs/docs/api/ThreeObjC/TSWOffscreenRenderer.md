---
title: "TSWOffscreenRenderer"
sidebar_label: "TSWOffscreenRenderer"
description: "An Objective-C compatible offscreen Metal renderer for snapshots and tests."
---

```swift title="Declaration"
public final class TSWOffscreenRenderer: NSObject
```

An Objective-C compatible offscreen Metal renderer for snapshots and tests.

## Initializers

### init

```swift title="Declaration"
@objc public init(width: Int, height: Int)
```

## Properties

### errorDescription

```swift title="Declaration"
@objc public private(set) var errorDescription: String?
```

The error that prevented renderer creation, if any.

## Methods

### renderPNG

```swift title="Declaration"
public func renderPNG(_ scene: TSWScene, camera: TSWPerspectiveCamera, toPath path: String) -> Bool
```

Renders a scene and camera and writes the result to a PNG file.

Defined in `Sources/ThreeObjC/Helpers/ThreeObjC.swift` and module `ThreeObjC`.

