---
title: "CurveEditorOptions"
sidebar_label: "CurveEditorOptions"
description: "Options for the curve editor model."
---

```swift title="Declaration"
public struct CurveEditorOptions
```

Options for the curve editor model.

## Properties

### curves

```swift title="Declaration"
public var curves: CurveSet = CurveSet.identity
```

The initial curves.

### activeChannel

```swift title="Declaration"
public var activeChannel: String = "rgb"
/// The change callback.
```

The active channel name.

### onChange

```swift title="Declaration"
public var onChange: ((CurveSet) -> Void)? = nil
```

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

