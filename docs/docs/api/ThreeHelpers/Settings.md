---
title: "Settings"
sidebar_label: "Settings"
description: "The Settings tab with renderer options, overdraw, storage, and extensions."
---

```swift title="Declaration"
public final class Settings: Parameters
```

The Settings tab with renderer options, overdraw, storage, and extensions.

```js
const settings = new Settings();
settings.setActiveExtension( 'Color Grading', true );
```

```swift
let settings = Settings()
settings.setActiveExtension("Color Grading", true)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates the Settings tab.

## Properties

### builtInExtensions

```swift title="Declaration"
public static let builtInExtensions: [InspectorExtensionDescriptor] = [
    InspectorExtensionDescriptor(name: "Color Grading", url: "../extensions/color-grading/ColorGrading.js"),
    InspectorExtensionDescriptor(name: "TSL Graph", url: "../extensions/tsl-graph/TSLGraphEditor.js"),
]
```

The built-in extension descriptors.

### reloadHandler

```swift title="Declaration"
public static var reloadHandler: (() -> Void)?
```

A handler that runs when a setting requires an application reload.

### extensions

```swift title="Declaration"
public var extensions: [String: InspectorExtension] = [:]
```

The extension entries keyed by name.

## Methods

### initialize

```swift title="Declaration"
public override func initialize(inspector: Inspector)
```

Initializes the extensions and storage groups.

### registerExtension

```swift title="Declaration"
public func registerExtension(name: String, url: String, factory: @escaping () -> Extension)
```

Registers an extension factory that the Settings tab can load.

### setActiveExtension

```swift title="Declaration"
public func setActiveExtension(_ name: String, _ value: Bool) -> Self
```

Activates or deactivates an extension.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

