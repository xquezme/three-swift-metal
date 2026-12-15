---
title: "ThreeCodecs"
sidebar_label: "ThreeCodecs"
description: "Public API reference for the ThreeCodecs module."
---

Public API reference for `ThreeCodecs`. Pure-Swift inflate, zstd, meshopt, KTX2, Draco, and Basis decoders, MikkTSpace, and Potpack.

## Types

- [`Adler32`](Adler32.md) — Adler-32 checksum (RFC 1950, moduli 65521).
- [`CRC32`](CRC32.md) — CRC-32 checksum (ISO 3309 / ITU-T V.42, reflected polynomial 0xEDB88320).
- [`CompressionFormat`](CompressionFormat.md) — Compression container formats supported by Inflate.
- [`Deflate`](Deflate.md) — Pure-Swift encoder for DEFLATE streams and their zlib and gzip containers.
- [`Inflate`](Inflate.md) — Pure-Swift decoder for DEFLATE streams and their zlib and gzip containers.
- [`InflateError`](InflateError.md) — Errors thrown while decompressing invalid or unsupported streams.
- [`KTX2Error`](KTX2Error.md) — Errors thrown while parsing a KTX2 container.
- [`KTX2File`](KTX2File.md) — Parsed KTX2 texture container.
- [`KTX2Header`](KTX2Header.md) — Header fields of a KTX2 texture container.
- [`PotpackBox`](PotpackBox.md) — A rectangle packed into a near-square container.
- [`PotpackResult`](PotpackResult.md) — The dimensions and fill ratio of a packed container.
- [`ZipArchive`](ZipArchive.md) — Reader for ZIP archives containing stored and deflate-compressed entries.
- [`ZipEntry`](ZipEntry.md) — Metadata for one entry in a ZIP archive.
- [`ZipError`](ZipError.md) — Errors thrown while reading a ZIP archive.
- [`ZipWriteError`](ZipWriteError.md) — Errors thrown while assembling a ZIP archive.
- [`ZipWriter`](ZipWriter.md) — Writer for uncompressed ZIP archives.
- [`Zstd`](Zstd.md) — Pure-Swift RFC 8878 Zstandard frame decoder.
- [`ZstdError`](ZstdError.md) — Errors thrown while decompressing Zstandard frames.

## Top-level Declarations

- `potpack` (func) — Packs 2D rectangles into a near-square container.
