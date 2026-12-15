---
title: "NodeAccess"
sidebar_label: "NodeAccess"
description: "Storage access qualifiers, reserved for compute and storage nodes."
---

```swift title="Declaration"
public enum NodeAccess: String, Sendable, CaseIterable
```

Storage access qualifiers, reserved for compute and storage nodes.

## Enumeration Cases

### readOnly

```swift title="Declaration"
case readOnly
```

Read-only access.

### writeOnly

```swift title="Declaration"
case writeOnly
```

Write-only access.

### readWrite

```swift title="Declaration"
case readWrite
```

Read-write access.

Defined in `Sources/ThreeNodes/Core/NodeCore.swift` and module `ThreeNodes`.

