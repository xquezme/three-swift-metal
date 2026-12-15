---
title: "TSWSettings"
sidebar_label: "TSWSettings"
description: "Public class TSWSettings in ThreeObjC."
---

```swift title="Declaration"
public class TSWSettings: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### builtInExtensions

```swift title="Declaration"
@objc public static var builtInExtensions: [TSWInspectorExtensionDescriptor]
```

### reloadHandler

```swift title="Declaration"
@objc public static var reloadHandler: (() -> Void)?
```

## Methods

### initialize

```swift title="Declaration"
@objc(initializeInspector:) public func initialize(inspector: TSWInspector)
```

### registerExtension

```swift title="Declaration"
@objc(registerExtensionName:url:factory:) public func registerExtension(
    name: String,
    url: String,
    factory: @escaping () -> TSWExtension,
)
```

### setActiveExtension

```swift title="Declaration"
@objc(setActiveExtension:value:) @discardableResult public func setActiveExtension(
    _ name: String,
    _ value: Bool,
) -> TSWSettings
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

