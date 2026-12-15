---
title: "TSWTTFFontData"
sidebar_label: "TSWTTFFontData"
description: "Public class TSWTTFFontData in ThreeObjC."
---

```swift title="Declaration"
public final class TSWTTFFontData: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    glyphs: [String: TSWTTFFontGlyph],
    familyName: String,
    ascender: Int,
    descender: Int,
    underlinePosition: Int,
    underlineThickness: Int,
    boundingBox: TSWTTFFontBoundingBox,
    resolution: Int,
    originalFontInformation: [String: String],
)
```

## Properties

### glyphs

```swift title="Declaration"
@objc public var glyphs: [String: TSWTTFFontGlyph]
```

### familyName

```swift title="Declaration"
@objc public var familyName: String
```

### ascender

```swift title="Declaration"
@objc public var ascender: Int
```

### descender

```swift title="Declaration"
@objc public var descender: Int
```

### underlinePosition

```swift title="Declaration"
@objc public var underlinePosition: Int
```

### underlineThickness

```swift title="Declaration"
@objc public var underlineThickness: Int
```

### boundingBox

```swift title="Declaration"
@objc public var boundingBox: TSWTTFFontBoundingBox
```

### resolution

```swift title="Declaration"
@objc public var resolution: Int
```

### originalFontInformation

```swift title="Declaration"
@objc public var originalFontInformation: [String: String]
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

