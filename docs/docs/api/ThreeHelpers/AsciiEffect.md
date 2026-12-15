---
title: "AsciiEffect"
sidebar_label: "AsciiEffect"
description: "Renders a scene into a character-cell ASCII frame."
---

```swift title="Declaration"
public final class AsciiEffect
```

Renders a scene into a character-cell ASCII frame.

```js
const effect = new AsciiEffect( renderer, ' .:-=+*#%@' );
effect.render( scene, camera );
```

```swift
let effect = AsciiEffect(renderer: renderer)
effect.render(scene: scene, camera: camera)
let frame = effect.lastFrame
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

ASCII rendering options.

#### Properties

##### resolution

```swift title="Declaration"
public var resolution: CGFloat = 0.15
```

##### scale

```swift title="Declaration"
public var scale: CGFloat = 1
```

##### color

```swift title="Declaration"
public var color: Bool = false
```

##### alpha

```swift title="Declaration"
public var alpha: Bool = false
```

##### block

```swift title="Declaration"
public var block: Bool = false
```

##### invert

```swift title="Declaration"
public var invert: Bool = false
```

##### strResolution

```swift title="Declaration"
public var strResolution: String = "low"
public init()
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: MetalRenderer, charSet: String = " .:-=+*#%@", options: Options = Options())
```

## Properties

### renderer

```swift title="Declaration"
public let renderer: MetalRenderer
```

### charSet

```swift title="Declaration"
public let charSet: String
```

### options

```swift title="Declaration"
public let options: Options
```

### lastFrame

```swift title="Declaration"
public private(set) var lastFrame: String = ""
public private(set) var width: Int = 0
```

### height

```swift title="Declaration"
public private(set) var height: Int = 0
```

## Methods

### setSize

```swift title="Declaration"
public func setSize(_ width: Int, _ height: Int)
```

Resizes the renderer and target frame.

### render

```swift title="Declaration"
public func render(scene: Scene, camera: Camera)
```

Renders the scene and converts the frame into ASCII characters.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the internal render target.

Defined in `Sources/ThreeHelpers/Effects/AsciiEffect.swift` and module `ThreeHelpers`.

