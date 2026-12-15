---
title: "XMLDocument"
sidebar_label: "XMLDocument"
description: "Minimal XML document used when FoundationXML is unavailable."
---

```swift title="Declaration"
public final class XMLDocument: XMLNode
```

Minimal XML document used when FoundationXML is unavailable.

## Initializers

### init

```swift title="Declaration"
public init(xmlString: String, options: [Any] = []) throws
```

Parses an XML string.

## Methods

### rootElement

```swift title="Declaration"
public func rootElement() -> XMLElement?
```

Returns the first element child of the document.

Defined in `Sources/ThreeLoaders/Utilities/FoundationXMLFallback.swift` and module `ThreeLoaders`.

