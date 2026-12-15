---
title: "XMLNodeKind"
sidebar_label: "XMLNodeKind"
description: "Node kind values for the native XML node fallback."
---

```swift title="Declaration"
public enum XMLNodeKind: Sendable, Equatable
```

Node kind values for the native XML node fallback.

## Enumeration Cases

### element

```swift title="Declaration"
case element
```

An element node.

### text

```swift title="Declaration"
case text
```

A text node.

### cdata

```swift title="Declaration"
case cdata
```

A CDATA node.

### comment

```swift title="Declaration"
case comment
```

A comment node.

### other

```swift title="Declaration"
case other
```

Any other XML node.

Defined in `Sources/ThreeLoaders/Utilities/FoundationXMLFallback.swift` and module `ThreeLoaders`.

