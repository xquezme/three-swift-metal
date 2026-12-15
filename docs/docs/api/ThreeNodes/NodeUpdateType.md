---
title: "NodeUpdateType"
sidebar_label: "NodeUpdateType"
description: "Update timing for a node's update callbacks."
---

```swift title="Declaration"
public enum NodeUpdateType: String, Sendable, CaseIterable
```

Update timing for a node's update callbacks.

## Enumeration Cases

### none

```swift title="Declaration"
case none
```

No automatic update.

### frame

```swift title="Declaration"
case frame
```

Updated once per frame.

### render

```swift title="Declaration"
case render
```

Updated once per render call.

### object

```swift title="Declaration"
case object
```

Updated once per rendered object.

Defined in `Sources/ThreeNodes/Core/NodeCore.swift` and module `ThreeNodes`.

