---
title: "TSWColorGrading"
sidebar_label: "TSWColorGrading"
description: "Public class TSWColorGrading in ThreeObjC."
---

```swift title="Declaration"
public class TSWColorGrading: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWColorGradingOptions)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### id

```swift title="Declaration"
@objc public var id: String
```

### params

```swift title="Declaration"
@objc public var params: TSWColorGradingParams
```

### lutSize

```swift title="Declaration"
@objc public var lutSize: Int
```

### sceneGradingEnabled

```swift title="Declaration"
@objc public var sceneGradingEnabled: Bool
```

### selectedToneMapping

```swift title="Declaration"
@objc public var selectedToneMapping: Int
```

### activeTab

```swift title="Declaration"
@objc public var activeTab: String
```

### pipelineOrder

```swift title="Declaration"
@objc public var pipelineOrder: [String]
```

### isActive

```swift title="Declaration"
@objc public var isActive: Bool
```

### isVisible

```swift title="Declaration"
@objc public var isVisible: Bool
```

### allowDetach

```swift title="Declaration"
@objc public var allowDetach: Bool
```

### builtin

```swift title="Declaration"
@objc public var builtin: Bool
```

### icon

```swift title="Declaration"
@objc public var icon: String?
```

### onChange

```swift title="Declaration"
@objc public var onChange: ((TSWColorGrading) -> Void)?
```

### onRendererChange

```swift title="Declaration"
@objc public var onRendererChange: ((TSWRendererModule) -> Void)?
```

### onSceneGradingChange

```swift title="Declaration"
@objc public var onSceneGradingChange: ((Bool) -> Void)?
```

### onLUTUpdate

```swift title="Declaration"
@objc public var onLUTUpdate: (([CGFloat], Int) -> Void)?
```

### autoSave

```swift title="Declaration"
@objc public var autoSave: Bool
```

### lastLUTData

```swift title="Declaration"
@objc public var lastLUTData: [CGFloat]?
```

### lutNeedsUpdate

```swift title="Declaration"
@objc public var lutNeedsUpdate: Bool
```

## Methods

### onParameterChange

```swift title="Declaration"
@objc(onParameterChange) public func onParameterChange()
```

### save

```swift title="Declaration"
@objc(save) public func save()
```

### generate3DLUTData

```swift title="Declaration"
@objc(generate3DLUTDataSize:buffer:) public func generate3DLUTData(
    size: NSNumber?,
    buffer: [CGFloat]?,
) -> [CGFloat]
```

### generate3DLUTData (2)

```swift title="Declaration"
@objc(generate3DLUTData:buffer:) public func generate3DLUTData(_ size: Int, buffer: [CGFloat]?) -> [CGFloat]
```

### exportFileName

```swift title="Declaration"
@objc(exportFileNameDefaultBase:) public func exportFileName(defaultBase: String) -> String
```

### exportCubeString

```swift title="Declaration"
@objc(exportCubeStringSize:title:) public func exportCubeString(size: NSNumber?, title: String?) -> String
```

### exportLUTImage

```swift title="Declaration"
@objc(exportLUTImageSize:) public func exportLUTImage(size: NSNumber?) -> CGImage?
```

### addCard

```swift title="Declaration"
@objc(addCardType:insertIndex:initialParams:customId:) public func addCard(
    type: String,
    insertIndex: NSNumber?,
    initialParams: [String: Any],
    customId: String?,
) -> TSWModule?
```

### removeCard

```swift title="Declaration"
@objc(removeCard:) public func removeCard(_ modId: String)
```

### load

```swift title="Declaration"
@objc(load:) public func load(_ data: [String: Any])
```

### load (2)

```swift title="Declaration"
@objc(load2:) public func load(_ jsonString: String)
```

### toJSON

```swift title="Declaration"
@objc(toJSON) public func toJSON() -> [String: Any]
```

### serialize

```swift title="Declaration"
@objc(serialize) public func serialize() -> [String: Any]
```

### deserialize

```swift title="Declaration"
@objc(deserialize:) public func deserialize(_ data: [String: Any])
```

### deserialize (2)

```swift title="Declaration"
@objc(deserialize2:) public func deserialize(_ jsonString: String)
```

### reset

```swift title="Declaration"
@objc(reset) public func reset()
```

### setActive

```swift title="Declaration"
@objc(setActive:) public func setActive(_ isActive: Bool)
```

### setSceneGradingEnabled

```swift title="Declaration"
@objc(setSceneGradingEnabled2:) public func setSceneGradingEnabled(_ enabled: Bool)
```

### toggleSceneGrading

```swift title="Declaration"
@objc(toggleSceneGrading) public func toggleSceneGrading()
```

### applyLiveGrading

```swift title="Declaration"
@objc(applyLiveGrading) public func applyLiveGrading()
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

