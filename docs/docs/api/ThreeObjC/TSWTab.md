---
title: "TSWTab"
sidebar_label: "TSWTab"
description: "Public class TSWTab in ThreeObjC."
---

```swift title="Declaration"
public class TSWTab: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithTitle:options:) public init(_ title: String, options: TSWTabOptions)
```

### init (2)

```swift title="Declaration"
@objc(initWithTitle:allowDetach:builtin:icon:) public init(
    _ title: String,
    allowDetach: Bool,
    builtin: Bool,
    icon: String?,
)
```

## Properties

### title

```swift title="Declaration"
@objc public var title: String
```

### id

```swift title="Declaration"
@objc public var id: String
```

### button

```swift title="Declaration"
@objc public var button: TSWInspectorElement
```

### content

```swift title="Declaration"
@objc public var content: TSWInspectorElement
```

### isVisible

```swift title="Declaration"
@objc public var isVisible: Bool
```

### isDetached

```swift title="Declaration"
@objc public var isDetached: Bool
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

### builtinButton

```swift title="Declaration"
@objc public var builtinButton: TSWInspectorElement?
```

### miniContent

```swift title="Declaration"
@objc public var miniContent: TSWInspectorElement?
```

### profiler

```swift title="Declaration"
@objc public var profiler: TSWProfiler?
```

### onVisibilityChange

```swift title="Declaration"
@objc public var onVisibilityChange: (() -> Void)?
```

### originalIndex

```swift title="Declaration"
@objc public var originalIndex: NSNumber?
```

### inspector

```swift title="Declaration"
@objc public var inspector: AnyObject?
```

### isActive

```swift title="Declaration"
@objc public var isActive: Bool
```

## Methods

### initialize

```swift title="Declaration"
@objc(initialize) public func initialize()
```

### update

```swift title="Declaration"
@objc(update) public func update()
```

### setActive

```swift title="Declaration"
@objc(setActive:) public func setActive(_ isActive: Bool)
```

### show

```swift title="Declaration"
@objc(show) public func show()
```

### hide

```swift title="Declaration"
@objc(hide) public func hide()
```

### showBuiltin

```swift title="Declaration"
@objc(showBuiltin) public func showBuiltin()
```

### hideBuiltin

```swift title="Declaration"
@objc(hideBuiltin) public func hideBuiltin()
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades4.swift` and module `ThreeObjC`.

