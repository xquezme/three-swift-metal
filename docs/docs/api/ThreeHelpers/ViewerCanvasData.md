---
title: "ViewerCanvasData"
sidebar_label: "ViewerCanvasData"
description: "The display data for one viewer node."
---

```swift title="Declaration"
public final class ViewerCanvasData
```

The display data for one viewer node.

## Initializers

### init

```swift title="Declaration"
public init(id: String, name: String, path: String, node: AnyObject?, canvasTarget: InspectorCanvasTarget)
```

Creates viewer canvas data.

## Properties

### id

```swift title="Declaration"
public let id: String
```

The node identifier.

### name

```swift title="Declaration"
public let name: String
```

The node display name.

### path

```swift title="Declaration"
public let path: String
```

The folder path.

### node

```swift title="Declaration"
public let node: AnyObject?
```

The inspected node.

### domElement

```swift title="Declaration"
public var domElement: InspectorElement
```

The canvas element.

### canvasTarget

```swift title="Declaration"
public let canvasTarget: InspectorCanvasTarget
```

The canvas target.

### wrapperElement

```swift title="Declaration"
public var wrapperElement: InspectorElement?
```

The wrapper element.

### splitBtn

```swift title="Declaration"
public var splitBtn: InspectorElement?
```

The split button.

### fullscreenBtn

```swift title="Declaration"
public var fullscreenBtn: InspectorElement?
```

The fullscreen button.

### viewBtn

```swift title="Declaration"
public var viewBtn: InspectorElement?
```

The view button.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

