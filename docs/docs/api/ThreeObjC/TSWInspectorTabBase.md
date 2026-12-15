---
title: "TSWInspectorTabBase"
sidebar_label: "TSWInspectorTabBase"
description: "Public class TSWInspectorTabBase in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspectorTabBase: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithTitle:options:) public init(_ title: String, options: TSWTabOptions)
```

## Properties

### tab

```swift title="Declaration"
@objc public var tab: TSWTab
```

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

### isDetached

```swift title="Declaration"
@objc public var isDetached: Bool
```

### builtinButton

```swift title="Declaration"
@objc public var builtinButton: TSWInspectorElement?
```

### miniContent

```swift title="Declaration"
@objc public var miniContent: TSWInspectorElement?
```

### originalIndex

```swift title="Declaration"
@objc public var originalIndex: NSNumber?
```

### isActive

```swift title="Declaration"
@objc public var isActive: Bool
```

### profiler

```swift title="Declaration"
@objc public var profiler: TSWProfiler?
```

### inspector

```swift title="Declaration"
@objc public var inspector: AnyObject?
```

## Methods

### initialize

```swift title="Declaration"
@objc(initializeInspector:) public func initialize(inspector: TSWInspector)
```

### update

```swift title="Declaration"
@objc(updateInspector:) public func update(inspector: TSWInspector)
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

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

