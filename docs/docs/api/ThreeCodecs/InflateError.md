---
title: "InflateError"
sidebar_label: "InflateError"
description: "Errors thrown while decompressing invalid or unsupported streams."
---

```swift title="Declaration"
public enum InflateError: Error, Equatable, Sendable
```

Errors thrown while decompressing invalid or unsupported streams.

## Enumeration Cases

### invalidHeader

```swift title="Declaration"
case invalidHeader
```

The zlib header is malformed or requests an unsupported feature.

### invalidBlockType

```swift title="Declaration"
case invalidBlockType
```

A DEFLATE block uses the reserved block type.

### invalidStoredLength

```swift title="Declaration"
case invalidStoredLength
```

A stored block's length and complement do not match.

### invalidHuffmanTree

```swift title="Declaration"
case invalidHuffmanTree
```

A Huffman tree or Huffman code in the stream is invalid.

### invalidDistance

```swift title="Declaration"
case invalidDistance
```

A back-reference points outside the decoded output or uses an invalid distance code.

### truncatedInput

```swift title="Declaration"
case truncatedInput
```

The input ended before the stream was complete.

### checksumMismatch

```swift title="Declaration"
case checksumMismatch
```

A zlib Adler-32, gzip CRC-32, gzip header CRC, or gzip ISIZE value does not match.

### invalidGzipHeader

```swift title="Declaration"
case invalidGzipHeader
```

The gzip header has a bad magic, compression method, or reserved flag bits.

Defined in `Sources/ThreeCodecs/Compression/Inflate.swift` and module `ThreeCodecs`.

