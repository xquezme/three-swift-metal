---
title: "TabOptions"
sidebar_label: "TabOptions"
description: "Options for an inspector tab."
---

```swift title="Declaration"
public struct TabOptions: Sendable, Equatable
```

Options for an inspector tab.

## Properties

### allowDetach

```swift title="Declaration"
public var allowDetach: Bool
```

Whether the tab can detach into a separate window.

### builtin

```swift title="Declaration"
public var builtin: Bool
```

Whether the tab appears in the profiler toggle button.

### icon

```swift title="Declaration"
public var icon: String?
```

The SVG icon markup for the builtin button.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

