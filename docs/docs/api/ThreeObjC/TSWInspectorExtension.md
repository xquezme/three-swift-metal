---
title: "TSWInspectorExtension"
sidebar_label: "TSWInspectorExtension"
description: "Public class TSWInspectorExtension in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspectorExtension: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithName:url:factory:) public init(name: String, url: String, factory: (() -> TSWExtension)?)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### url

```swift title="Declaration"
@objc public var url: String
```

### active

```swift title="Declaration"
@objc public var active: Bool
```

### loaded

```swift title="Declaration"
@objc public var loaded: Bool
```

### tab

```swift title="Declaration"
@objc public var tab: TSWExtension?
```

### ui

```swift title="Declaration"
@objc public var ui: TSWParameterEditor?
```

### factory

```swift title="Declaration"
@objc public var factory: (() -> TSWExtension)?
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

