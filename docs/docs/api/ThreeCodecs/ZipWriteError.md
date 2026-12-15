---
title: "ZipWriteError"
sidebar_label: "ZipWriteError"
description: "Errors thrown while assembling a ZIP archive."
---

```swift title="Declaration"
public enum ZipWriteError: Error, Equatable, Sendable
```

Errors thrown while assembling a ZIP archive.

## Enumeration Cases

### invalidPath

```swift title="Declaration"
case invalidPath
```

An entry path is empty.

### duplicatePath

```swift title="Declaration"
case duplicatePath(String)
```

An entry with the same path was added more than once.

### invalidAlignment

```swift title="Declaration"
case invalidAlignment(Int)
```

An entry alignment is not a positive number.

### sizeOverflow

```swift title="Declaration"
case sizeOverflow
```

An entry or archive size does not fit in the 32-bit ZIP fields.

### tooManyEntries

```swift title="Declaration"
case tooManyEntries
```

The archive would contain more entries than the 16-bit count fields allow.

Defined in `Sources/ThreeCodecs/Compression/ZipWriter.swift` and module `ThreeCodecs`.

