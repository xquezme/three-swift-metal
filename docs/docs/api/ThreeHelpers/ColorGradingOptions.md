---
title: "ColorGradingOptions"
sidebar_label: "ColorGradingOptions"
description: "Options for the color grading extension model."
---

```swift title="Declaration"
public struct ColorGradingOptions: Sendable
```

Options for the color grading extension model.

## Properties

### nonce

```swift title="Declaration"
public var nonce: String? = nil
```

An optional content security policy nonce.

### allowDetach

```swift title="Declaration"
public var allowDetach: Bool = true
```

Whether the tab can detach.

### builtin

```swift title="Declaration"
public var builtin: Bool = false
```

Whether the tab appears in the profiler button.

### icon

```swift title="Declaration"
public var icon: String? = nil
```

An optional icon string.

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

