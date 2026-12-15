---
title: "TTFFontData"
sidebar_label: "TTFFontData"
description: "The typeface data produced by TTFLoader."
---

```swift title="Declaration"
public struct TTFFontData: Sendable
```

The typeface data produced by `TTFLoader`.

The structure matches the JSON consumed by Three.js font and text geometry
APIs: a per-character glyph map, font metrics scaled to a resolution of
1000 units, and raw font bounding box and metadata values.

## Nested Types

### Glyph

```swift title="Declaration"
public struct Glyph: Sendable, Equatable
```

A single glyph outline and horizontal metrics.

#### Initializers

##### init

```swift title="Declaration"
public init(ha: Int = 0, xMin: Int = 0, xMax: Int = 0, o: String = "")
```

#### Properties

##### ha

```swift title="Declaration"
public var ha: Int
```

The horizontal advance, scaled to the typeface resolution.

##### xMin

```swift title="Declaration"
public var xMin: Int
```

The minimum x value of the glyph bounding box, scaled to the typeface resolution.

##### xMax

```swift title="Declaration"
public var xMax: Int
```

The maximum x value of the glyph bounding box, scaled to the typeface resolution.

##### o

```swift title="Declaration"
public var o: String
```

The outline commands: `m`, `l`, `q`, `b`, and `z` with rounded coordinates.

### BoundingBox

```swift title="Declaration"
public struct BoundingBox: Sendable, Equatable
```

The font bounding box in raw font units.

#### Initializers

##### init

```swift title="Declaration"
public init(xMin: Int = 0, xMax: Int = 0, yMin: Int = 0, yMax: Int = 0)
```

#### Properties

##### xMin

```swift title="Declaration"
public var xMin: Int
```

##### xMax

```swift title="Declaration"
public var xMax: Int
```

##### yMin

```swift title="Declaration"
public var yMin: Int
```

##### yMax

```swift title="Declaration"
public var yMax: Int
```

## Initializers

### init

```swift title="Declaration"
public init(
    glyphs: [String: Glyph] = [:],
    familyName: String = "",
    ascender: Int = 0,
    descender: Int = 0,
    underlinePosition: Int = 0,
    underlineThickness: Int = 0,
    boundingBox: BoundingBox = BoundingBox(),
    resolution: Int = 1000,
    originalFontInformation: [String: String] = [:]
)
```

## Properties

### glyphs

```swift title="Declaration"
public var glyphs: [String: Glyph]
```

Glyph data keyed by the Unicode character string.

### familyName

```swift title="Declaration"
public var familyName: String
```

The font's full name, or family name when no full name is present.

### ascender

```swift title="Declaration"
public var ascender: Int
```

The ascender scaled to the typeface resolution.

### descender

```swift title="Declaration"
public var descender: Int
```

The descender scaled to the typeface resolution.

### underlinePosition

```swift title="Declaration"
public var underlinePosition: Int
```

The underline position from the `post` table.

### underlineThickness

```swift title="Declaration"
public var underlineThickness: Int
```

The underline thickness from the `post` table.

### boundingBox

```swift title="Declaration"
public var boundingBox: BoundingBox
```

The raw font bounding box.

### resolution

```swift title="Declaration"
public var resolution: Int
```

The typeface resolution, always `1000`.

### originalFontInformation

```swift title="Declaration"
public var originalFontInformation: [String: String]
```

Decoded name-table strings keyed by OpenType name keys.

Defined in `Sources/ThreeLoaders/TTFLoader.swift` and module `ThreeLoaders`.

