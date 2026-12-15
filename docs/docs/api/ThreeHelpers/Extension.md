---
title: "Extension"
sidebar_label: "Extension"
description: "A tab that can serialize its state and reacts to layout changes."
---

```swift title="Declaration"
open class Extension: InspectorTabBase
```

A tab that can serialize its state and reacts to layout changes.

```js
class MyExtension extends Extension {
  constructor() { super( 'My Extension' ); }
  serialize() { return { enabled: true }; }
}
```

```swift
final class MyExtension: Extension {
    override func serialize() -> [String: Any]? { ["enabled": true] }
}
```

## Initializers

### init

```swift title="Declaration"
public override init(_ name: String, options: TabOptions = TabOptions())
```

Creates an extension tab.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The extension name used as the storage key.

### isExtension

```swift title="Declaration"
public var isExtension: Bool = true
```

The flag that identifies extension tabs.

## Methods

### initialize

```swift title="Declaration"
public override func initialize(inspector: Inspector)
```

Initializes the extension against an inspector.

### serialize

```swift title="Declaration"
open func serialize() -> [String: Any]?
```

Returns the serializable extension state.

### deserialize

```swift title="Declaration"
open func deserialize(_ data: [String: Any])
```

Restores the extension state.

### save

```swift title="Declaration"
public func save()
```

Saves the extension state to inspector storage.

### onOrientationChange

```swift title="Declaration"
open func onOrientationChange(_ event: Event? = nil)
```

Called when the inspector orientation or layout changes.

### onLayoutChange

```swift title="Declaration"
open func onLayoutChange(_ event: Event? = nil)
```

Called when the inspector layout changes.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases the extension resources.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

