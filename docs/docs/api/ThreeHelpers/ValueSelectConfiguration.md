---
title: "ValueSelectConfiguration"
sidebar_label: "ValueSelectConfiguration"
description: "Options for a select control."
---

```swift title="Declaration"
public struct ValueSelectConfiguration: Equatable, Sendable
```

Options for a select control.

## Initializers

### init

```swift title="Declaration"
public init(options: ValueSelectOptions = .list([]), value: String = "")
```

Creates select configuration.

### init (2)

```swift title="Declaration"
public init(options: [String], value: String = "")
```

Creates select configuration from a list of labels.

### init (3)

```swift title="Declaration"
public init(options: [String: String], value: String = "")
```

Creates select configuration from a label to value map.

## Properties

### options

```swift title="Declaration"
public var options: ValueSelectOptions
```

The available options.

### value

```swift title="Declaration"
public var value: String
```

The initial selected value.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

