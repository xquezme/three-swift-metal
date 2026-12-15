---
title: "TSWConsole"
sidebar_label: "TSWConsole"
description: "Public class TSWConsole in ThreeObjC."
---

```swift title="Declaration"
public class TSWConsole: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWTabOptions)
```

## Properties

### filters

```swift title="Declaration"
@objc public var filters: [String: Bool]
```

### filterText

```swift title="Declaration"
@objc public var filterText: String
```

### unreadErrors

```swift title="Declaration"
@objc public var unreadErrors: Int
```

### unreadWarns

```swift title="Declaration"
@objc public var unreadWarns: Int
```

### tabBadgeContainer

```swift title="Declaration"
@objc public var tabBadgeContainer: TSWInspectorElement
```

### tabErrorBadge

```swift title="Declaration"
@objc public var tabErrorBadge: TSWInspectorElement
```

### tabWarnBadge

```swift title="Declaration"
@objc public var tabWarnBadge: TSWInspectorElement
```

### logContainer

```swift title="Declaration"
@objc public var logContainer: TSWInspectorElement
```

### filterInput

```swift title="Declaration"
@objc public var filterInput: TSWInspectorElement
```

## Methods

### applyFilters

```swift title="Declaration"
@objc(applyFilters) public func applyFilters()
```

### copyAll

```swift title="Declaration"
@objc(copyAll:) public func copyAll(_ button: TSWInspectorElement)
```

### getIcon

```swift title="Declaration"
@objc(getIcon:subType:) public func getIcon(_ type: String, _ subType: String) -> String?
```

### setActive

```swift title="Declaration"
@objc(setActive:) public func setActive(_ isActive: Bool)
```

### update

```swift title="Declaration"
@objc(updateInspector:) public func update(inspector: TSWInspector)
```

### clearUnread

```swift title="Declaration"
@objc(clearUnread) public func clearUnread()
```

### updateBadges

```swift title="Declaration"
@objc(updateBadges) public func updateBadges()
```

### addMessage

```swift title="Declaration"
@objc(addMessage:text:) public func addMessage(_ type: String, _ text: String)
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

