---
title: "Usage"
sidebar_label: "Usage"
description: "The intended usage pattern of a GPU data store."
---

```swift title="Declaration"
public enum Usage: Int, Sendable, Hashable
```

The intended usage pattern of a GPU data store.

```js
attribute.setUsage( THREE.DynamicDrawUsage );
```

```swift
attribute.setUsage(DynamicDrawUsage)
```

## Enumeration Cases

### staticDraw

```swift title="Declaration"
case staticDraw = 35044
```

### dynamicDraw

```swift title="Declaration"
case dynamicDraw = 35048
```

### streamDraw

```swift title="Declaration"
case streamDraw = 35040
```

### staticRead

```swift title="Declaration"
case staticRead = 35045
```

### dynamicRead

```swift title="Declaration"
case dynamicRead = 35049
```

### streamRead

```swift title="Declaration"
case streamRead = 35041
```

### staticCopy

```swift title="Declaration"
case staticCopy = 35046
```

### dynamicCopy

```swift title="Declaration"
case dynamicCopy = 35050
```

### streamCopy

```swift title="Declaration"
case streamCopy = 35042
```

Defined in `Sources/ThreeCore/Core/Usage.swift` and module `ThreeCore`.

