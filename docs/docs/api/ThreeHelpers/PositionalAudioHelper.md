---
title: "PositionalAudioHelper"
sidebar_label: "PositionalAudioHelper"
description: "Displays the directional cone of a positional audio source."
---

```swift title="Declaration"
public final class PositionalAudioHelper: Line
```

Displays the directional cone of a positional audio source.

Add the helper as a child of the positional audio object.

```js
const helper = new PositionalAudioHelper( positionalAudio );
positionalAudio.add( helper );
```

```swift
let helper = PositionalAudioHelper(positionalAudio)
positionalAudio.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

Creates an empty helper for subclass initialization.

### init (2)

```swift title="Declaration"
public init(
    _ audio: PositionalAudio,
    range: CGFloat = 1,
    divisionsInnerAngle: Int = 16,
    divisionsOuterAngle: Int = 2,
)
```

Creates a positional audio helper.

## Properties

### audio

```swift title="Declaration"
public let audio: PositionalAudio
```

The audio object to visualize.

### range

```swift title="Declaration"
public var range: CGFloat
```

The range of the directional cone.

### divisionsInnerAngle

```swift title="Declaration"
public var divisionsInnerAngle: Int
```

The number of divisions in the inner cone.

### divisionsOuterAngle

```swift title="Declaration"
public var divisionsOuterAngle: Int
```

The number of divisions in each outer cone section.

## Methods

### update

```swift title="Declaration"
public func update()
```

Updates the helper geometry from the audio cone angles.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases the geometry and materials.

Defined in `Sources/ThreeHelpers/Effects/PositionalAudioHelper.swift` and module `ThreeHelpers`.

