---
title: "KTX2Error"
sidebar_label: "KTX2Error"
description: "Errors thrown while parsing a KTX2 container."
---

```swift title="Declaration"
public enum KTX2Error: Error, Equatable, Sendable
```

Errors thrown while parsing a KTX2 container.

## Enumeration Cases

### invalidIdentifier

```swift title="Declaration"
case invalidIdentifier
```

The 12-byte KTX2 identifier does not match the specification.

### truncatedHeader

```swift title="Declaration"
case truncatedHeader
```

The input ended before the identifier and 80-byte header were complete.

### invalidHeader

```swift title="Declaration"
case invalidHeader
```

The header contains a value that cannot describe a valid container.

### truncatedLevelIndex

```swift title="Declaration"
case truncatedLevelIndex
```

The input ended before the level index table was complete.

### levelOutOfBounds

```swift title="Declaration"
case levelOutOfBounds(Int)
```

A level index entry points outside the file or overlaps the container preamble.

### sectionOutOfBounds

```swift title="Declaration"
case sectionOutOfBounds
```

A data format descriptor, key/value, or supercompression section lies outside the file.

Defined in `Sources/ThreeCodecs/Packers/KTX2.swift` and module `ThreeCodecs`.

