---
title: "MetalViewEvent"
sidebar_label: "MetalViewEvent"
description: "An input event delivered by a platform Metal view."
---

```swift title="Declaration"
public enum MetalViewEvent: Sendable, Equatable
```

An input event delivered by a platform Metal view.

## Enumeration Cases

### pointer

```swift title="Declaration"
case pointer(MetalPointerEvent)
```

A pointer or touch event.

### key

```swift title="Declaration"
case key(MetalKeyEvent)
```

A keyboard event.

### scroll

```swift title="Declaration"
case scroll(MetalScrollEvent)
```

A scroll event.

### gesture

```swift title="Declaration"
case gesture(MetalGestureEvent)
```

A pinch or rotation gesture.

Defined in `Sources/ThreeRenderMetal/Platform/MetalPlatformEvents.swift` and module `ThreeRenderMetal`.

