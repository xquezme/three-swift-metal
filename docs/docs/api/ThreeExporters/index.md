---
title: "ThreeExporters"
sidebar_label: "ThreeExporters"
description: "Public API reference for the ThreeExporters module."
---

Public API reference for `ThreeExporters`. Scene and asset exporters following the Three.js add-on API.

## Types

- [`EXRCompression`](EXRCompression.md) — Compression methods supported by EXRExporter.
- [`EXRExportError`](EXRExportError.md) — Errors thrown by EXRExporter.
- [`EXRExporter`](EXRExporter.md) — An exporter for EXR.
- [`GLTFExporter`](GLTFExporter.md) — An exporter for glTF 2.0.
- [`KTX2Exporter`](KTX2Exporter.md) — An exporter for KTX2.
- [`OBJExporter`](OBJExporter.md) — An exporter for OBJ.
- [`PLYExportResult`](PLYExportResult.md) — The generated PLY output.
- [`PLYExporter`](PLYExporter.md) — An exporter for PLY.
- [`STLExportResult`](STLExportResult.md) — The generated STL output.
- [`STLExporter`](STLExporter.md) — An exporter for STL.
- [`USDZExportError`](USDZExportError.md) — Errors thrown by USDZExporter.
- [`USDZExporter`](USDZExporter.md) — An exporter for USDZ.
- [`USDZTextureUtils`](USDZTextureUtils.md) — Decompression hook used by USDZExporter for CompressedTexture inputs.

## Top-level Declarations

- `NO_COMPRESSION` (let) — No compression.
- `PIZ_COMPRESSION` (let) — PIZ compression.
- `RLE_COMPRESSION` (let) — Run-length encoding.
- `ZIPS_COMPRESSION` (let) — Per-scanline zlib compression.
- `ZIP_COMPRESSION` (let) — 16-scanline zlib compression.
