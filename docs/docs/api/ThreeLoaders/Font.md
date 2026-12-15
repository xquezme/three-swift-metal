---
title: "Font"
sidebar_label: "Font"
description: "A typeface loaded from typeface JSON data."
---

```swift title="Declaration"
public final class Font
```

A typeface loaded from typeface JSON data.

```js
const font = new Font( data );
const shapes = font.generateShapes( 'Hello', 100 );
```

```swift
let font = Font(data)
let shapes = font.generateShapes("Hello", size: 100)
```

## Initializers

### init

```swift title="Declaration"
public init(_ data: [String: Any])
```

## Properties

### directions

```swift title="Declaration"
public static let directions = ["ltr", "rtl", "tb"]
```

### isFont

```swift title="Declaration"
public let isFont = true
```

### type

```swift title="Declaration"
public let type = "Font"
public var data: [String: Any]
```

## Methods

### generateShapes

```swift title="Declaration"
public func generateShapes(_ text: String, size: CGFloat = 100, direction: String = "ltr") -> [Shape]
```

Defined in `Sources/ThreeLoaders/Models/FontLoader.swift` and module `ThreeLoaders`.

