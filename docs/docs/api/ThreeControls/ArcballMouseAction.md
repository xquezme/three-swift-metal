---
title: "ArcballMouseAction"
sidebar_label: "ArcballMouseAction"
description: "A mouse-button or wheel action used by ArcballControls."
---

```swift title="Declaration"
public struct ArcballMouseAction: Sendable, Equatable
```

A mouse-button or wheel action used by `ArcballControls`.

`operation` is one of `"PAN"`, `"ROTATE"`, `"ZOOM"`, or `"FOV"`. `mouse` is
the button index as a string, or `"WHEEL"`. `key` is `"CTRL"`, `"SHIFT"`, or
`nil`.

## Properties

### operation

```swift title="Declaration"
public var operation: String
```

The operation performed by the action.

### mouse

```swift title="Declaration"
public var mouse: String
```

The mouse button or `"WHEEL"`.

### key

```swift title="Declaration"
public var key: String?
```

The keyboard modifier, or `nil`.

Defined in `Sources/ThreeControls/Arcball/ArcballControls.swift` and module `ThreeControls`.

