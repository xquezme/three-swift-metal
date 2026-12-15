---
title: "InspectorTabController"
sidebar_label: "InspectorTabController"
description: "A tab wrapper that receives inspector lifecycle calls."
---

```swift title="Declaration"
public protocol InspectorTabController: AnyObject
```

A tab wrapper that receives inspector lifecycle calls.

## Properties

### tab

```swift title="Declaration"
var tab: Tab
```

The tab model.

## Methods

### initialize

```swift title="Declaration"
func initialize(inspector: Inspector)
```

Initializes the controller once for an inspector.

### update

```swift title="Declaration"
func update(inspector: Inspector)
```

Updates the controller for the current frame.

### setActive

```swift title="Declaration"
func setActive(_ isActive: Bool)
```

Sets the active state.

### dispose

```swift title="Declaration"
func dispose()
```

Releases tab resources.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

