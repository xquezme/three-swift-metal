---
title: "ZipError"
sidebar_label: "ZipError"
description: "Errors thrown while reading a ZIP archive."
---

```swift title="Declaration"
public enum ZipError: Error, Equatable, Sendable
```

Errors thrown while reading a ZIP archive.

## Enumeration Cases

### truncated

```swift title="Declaration"
case truncated
```

The archive ended before a required structure was complete.

### invalidEndOfCentralDirectory

```swift title="Declaration"
case invalidEndOfCentralDirectory
```

The end of central directory record is missing or inconsistent.

### invalidCentralDirectory

```swift title="Declaration"
case invalidCentralDirectory
```

The central directory is malformed or does not match the end record.

### invalidLocalHeader

```swift title="Declaration"
case invalidLocalHeader
```

A local file header is malformed or disagrees with the central directory.

### unsupportedCompressionMethod

```swift title="Declaration"
case unsupportedCompressionMethod(UInt16)
```

An entry uses a compression method other than stored or deflate.

### unsupportedZip64

```swift title="Declaration"
case unsupportedZip64
```

The archive uses ZIP64 extensions, which are not supported.

### unsupportedMultiDisk

```swift title="Declaration"
case unsupportedMultiDisk
```

The archive spans multiple disks.

### encryptedEntry

```swift title="Declaration"
case encryptedEntry
```

An entry is encrypted.

### invalidFileName

```swift title="Declaration"
case invalidFileName
```

An entry name is empty or is not valid UTF-8.

### invalidCompressedData

```swift title="Declaration"
case invalidCompressedData
```

Compressed entry data could not be decoded.

### checksumMismatch

```swift title="Declaration"
case checksumMismatch
```

Entry data does not match the CRC-32 recorded in the central directory.

### sizeMismatch

```swift title="Declaration"
case sizeMismatch
```

Entry data length does not match the size recorded in the central directory.

### entryNotFound

```swift title="Declaration"
case entryNotFound(String)
```

No entry with the requested path exists in the archive.

Defined in `Sources/ThreeCodecs/Compression/Zip.swift` and module `ThreeCodecs`.

