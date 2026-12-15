---
title: "ColorGrading"
sidebar_label: "ColorGrading"
description: "A native model for the color grading inspector extension."
---

```swift title="Declaration"
public final class ColorGrading
```

A native model for the color grading inspector extension.

```js
const grading = new ColorGrading( { nonce } );
const data = grading.generate3DLUTData( 32 );
```

```swift
let grading = ColorGrading()
let data = grading.generate3DLUTData(size: 32)
```

## Initializers

### init

```swift title="Declaration"
public init(options: ColorGradingOptions = ColorGradingOptions())
```

Creates a color grading model with default modules.

## Properties

### name

```swift title="Declaration"
public let name = "Color Grading"
/// The extension identifier.
```

The extension name.

### id

```swift title="Declaration"
public let id = "color-grading"
/// The current grading parameters.
```

### params

```swift title="Declaration"
public var params: ColorGradingParams
```

### lutSize

```swift title="Declaration"
public var lutSize: Int
```

The LUT grid size.

### sceneGradingEnabled

```swift title="Declaration"
public var sceneGradingEnabled: Bool
```

Whether real-time scene grading is enabled.

### selectedToneMapping

```swift title="Declaration"
public var selectedToneMapping: ToneMapping
```

The selected renderer tone mapping.

### activeTab

```swift title="Declaration"
public var activeTab: String
```

The active tab name.

### modulesMap

```swift title="Declaration"
public var modulesMap: [String: Module]
```

The modules keyed by identifier.

### pipelineOrder

```swift title="Declaration"
public var pipelineOrder: [String]
```

The module pipeline order.

### isActive

```swift title="Declaration"
public var isActive: Bool
```

Whether the tab is active.

### isVisible

```swift title="Declaration"
public var isVisible: Bool
```

Whether the tab is visible.

### allowDetach

```swift title="Declaration"
public var allowDetach: Bool
```

Whether the tab can detach.

### builtin

```swift title="Declaration"
public var builtin: Bool
```

Whether the tab appears in the profiler button.

### icon

```swift title="Declaration"
public var icon: String?
```

An optional icon string.

### onChange

```swift title="Declaration"
public var onChange: ((ColorGrading) -> Void)?
```

The change callback.

### onRendererChange

```swift title="Declaration"
public var onRendererChange: ((RendererModule) -> Void)?
```

The renderer change callback.

### onSceneGradingChange

```swift title="Declaration"
public var onSceneGradingChange: ((Bool) -> Void)?
```

The scene grading state callback.

### onLUTUpdate

```swift title="Declaration"
public var onLUTUpdate: (([CGFloat], Int) -> Void)?
```

The LUT update callback with the buffer and grid size.

### autoSave

```swift title="Declaration"
public var autoSave: Bool
```

Whether parameter changes save state.

### lastLUTData

```swift title="Declaration"
public var lastLUTData: [CGFloat]?
```

The last generated LUT buffer.

### lutNeedsUpdate

```swift title="Declaration"
public var lutNeedsUpdate: Bool
```

Whether the LUT needs a new generation.

## Methods

### onParameterChange

```swift title="Declaration"
public func onParameterChange()
```

Marks the LUT dirty, synchronizes parameters, applies live grading, and saves state.

### save

```swift title="Declaration"
public func save()
```

Saves the serialized model with the inspector storage helpers.

### generate3DLUTData

```swift title="Declaration"
public func generate3DLUTData(size: Int? = nil, buffer: [CGFloat]? = nil) -> [CGFloat]
```

Generates the RGBA Float32 LUT buffer from the active module pipeline.

### generate3DLUTData (2)

```swift title="Declaration"
public func generate3DLUTData(_ size: Int, buffer: [CGFloat]? = nil) -> [CGFloat]
```

Generates the RGBA Float32 LUT buffer with a positional size.

### exportFileName

```swift title="Declaration"
public func exportFileName(defaultBase: String = "My Color Grading") -> String
```

Returns the output file name base.

### exportCubeString

```swift title="Declaration"
public func exportCubeString(size: Int? = nil, title: String? = nil) -> String
```

Exports the current pipeline as Adobe .CUBE text.

### exportLUTImage

```swift title="Declaration"
public func exportLUTImage(size: Int? = nil) -> CGImage?
```

Exports the current pipeline as a 2D LUT image.

### addCard

```swift title="Declaration"
public func addCard(
    type: String,
    insertIndex: Int? = nil,
    initialParams: [String: Any] = [:],
    customId: String? = nil,
) -> Module?
```

Adds a card module at a pipeline index.

### removeCard

```swift title="Declaration"
public func removeCard(_ modId: String)
```

Removes a card module.

### load

```swift title="Declaration"
public func load(_ data: [String: Any])
```

Loads serialized grading data.

### load (2)

```swift title="Declaration"
public func load(_ jsonString: String)
```

Loads serialized grading data from JSON text.

### toJSON

```swift title="Declaration"
public func toJSON() -> [String: Any]
```

Serializes the model to the Three.js JSON dictionary layout.

### serialize

```swift title="Declaration"
public func serialize() -> [String: Any]
```

Returns the serialized model.

### deserialize

```swift title="Declaration"
public func deserialize(_ data: [String: Any])
```

Loads serialized data.

### deserialize (2)

```swift title="Declaration"
public func deserialize(_ jsonString: String)
```

Loads serialized JSON text.

### reset

```swift title="Declaration"
public func reset()
```

Resets the pipeline, modules, and parameters to neutral defaults.

### setActive

```swift title="Declaration"
public func setActive(_ isActive: Bool)
```

Sets the active state of the extension.

### setSceneGradingEnabled

```swift title="Declaration"
public func setSceneGradingEnabled(_ enabled: Bool)
```

Enables or disables real-time scene grading.

### toggleSceneGrading

```swift title="Declaration"
public func toggleSceneGrading()
```

Toggles real-time scene grading.

### applyLiveGrading

```swift title="Declaration"
public func applyLiveGrading()
```

Regenerates the LUT buffer for live grading.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases module state and callbacks.

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

