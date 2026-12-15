---
title: "AnimationPathHelper"
sidebar_label: "AnimationPathHelper"
description: "Visualizes the motion path of an animated object from position keyframes."
---

```swift title="Declaration"
public final class AnimationPathHelper: Object3D
```

Visualizes the motion path of an animated object from position keyframes.

```js
const helper = new AnimationPathHelper( model, clip, object );
scene.add( helper );
```

```swift
let helper = AnimationPathHelper(root: model, clip: clip, object: object)
scene.add(helper)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options
```

#### Properties

##### color

```swift title="Declaration"
public var color: Color
```

##### markerColor

```swift title="Declaration"
public var markerColor: Color
```

##### divisions

```swift title="Declaration"
public var divisions: Int
```

##### showMarkers

```swift title="Declaration"
public var showMarkers: Bool
```

##### markerSize

```swift title="Declaration"
public var markerSize: CGFloat
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public init(root: Object3D, clip: AnimationClip, object: Object3D, options: Options = Options())
```

## Properties

### isAnimationPathHelper

```swift title="Declaration"
public let isAnimationPathHelper = true
```

### root

```swift title="Declaration"
public let root: Object3D
```

### clip

```swift title="Declaration"
public let clip: AnimationClip
```

### object

```swift title="Declaration"
public let object: Object3D
```

### divisions

```swift title="Declaration"
public var divisions: Int
```

### line

```swift title="Declaration"
public private(set) var line: Line!
```

### points

```swift title="Declaration"
public private(set) var points: Points?
```

## Methods

### updateMatrixWorld

```swift title="Declaration"
public override func updateMatrixWorld(_ force: Bool = false)
```

### setColor

```swift title="Declaration"
public func setColor(_ color: Color)
```

### setMarkerColor

```swift title="Declaration"
public func setMarkerColor(_ color: Color)
```

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Sources/ThreeHelpers/Helpers/AnimationPathHelper.swift` and module `ThreeHelpers`.

