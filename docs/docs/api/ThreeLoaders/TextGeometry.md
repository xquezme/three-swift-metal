---
title: "TextGeometry"
sidebar_label: "TextGeometry"
description: "Generates text geometry from a typeface."
---

```swift title="Declaration"
public final class TextGeometry: ExtrudeGeometry
```

Generates text geometry from a typeface.

```js
const geometry = new TextGeometry( 'Hello three.js!', { font, size: 80, depth: 5, curveSegments: 12 } );
```

```swift
let geometry = TextGeometry("Hello three.js!", options: .init(font: font, size: 80, depth: 5, curveSegments: 12))
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options
```

#### Properties

##### font

```swift title="Declaration"
public var font: Font?
```

##### size

```swift title="Declaration"
public var size: CGFloat
```

##### depth

```swift title="Declaration"
public var depth: CGFloat
```

##### curveSegments

```swift title="Declaration"
public var curveSegments: CGFloat
```

##### steps

```swift title="Declaration"
public var steps: CGFloat
```

##### bevelEnabled

```swift title="Declaration"
public var bevelEnabled: Bool
```

##### bevelThickness

```swift title="Declaration"
public var bevelThickness: CGFloat
```

##### bevelSize

```swift title="Declaration"
public var bevelSize: CGFloat
```

##### bevelOffset

```swift title="Declaration"
public var bevelOffset: CGFloat
```

##### bevelSegments

```swift title="Declaration"
public var bevelSegments: CGFloat
```

##### direction

```swift title="Declaration"
public var direction: String
```

## Initializers

### init

```swift title="Declaration"
public init(_ text: String, options: Options = Options())
```

Defined in `Sources/ThreeLoaders/Data/TextGeometry.swift` and module `ThreeLoaders`.

