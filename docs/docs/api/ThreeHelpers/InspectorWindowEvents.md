---
title: "InspectorWindowEvents"
sidebar_label: "InspectorWindowEvents"
description: "Window resize notifications that inspector tabs observe."
---

```swift title="Declaration"
public enum InspectorWindowEvents
```

Window resize notifications that inspector tabs observe.

## Methods

### addListener

```swift title="Declaration"
public static func addListener(_ handler: @escaping (Event) -> Void) -> UUID
```

Registers a resize handler and returns its token.

### removeListener

```swift title="Declaration"
public static func removeListener(_ token: UUID)
```

Removes a resize handler by token.

### notifyResize

```swift title="Declaration"
public static func notifyResize()
```

Notifies every registered handler that the window resized.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

