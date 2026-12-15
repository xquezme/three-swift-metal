---
title: "InspectorExtension"
sidebar_label: "InspectorExtension"
description: "A registered extension entry."
---

```swift title="Declaration"
public final class InspectorExtension
```

A registered extension entry.

## Initializers

### init

```swift title="Declaration"
public init(name: String, url: String, factory: (() -> Extension)? = nil)
```

Creates an extension entry.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The extension name.

### url

```swift title="Declaration"
public var url: String
```

The extension source URL.

### active

```swift title="Declaration"
public var active: Bool
```

Whether the extension is active.

### loaded

```swift title="Declaration"
public var loaded: Bool
```

Whether the extension is loaded.

### tab

```swift title="Declaration"
public var tab: Extension?
```

The extension tab.

### ui

```swift title="Declaration"
public var ui: ParameterEditor?
```

The settings checkbox editor.

### factory

```swift title="Declaration"
public var factory: (() -> Extension)?
```

The extension factory.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

