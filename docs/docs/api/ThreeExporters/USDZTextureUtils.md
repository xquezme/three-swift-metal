---
title: "USDZTextureUtils"
sidebar_label: "USDZTextureUtils"
description: "Decompression hook used by USDZExporter for CompressedTexture inputs."
---

```swift title="Declaration"
public protocol USDZTextureUtils: AnyObject
```

Decompression hook used by `USDZExporter` for `CompressedTexture` inputs.

The renderer module is not available to exporters, so hosts that export
compressed textures supply their own decoder through this protocol and
assign it with `USDZExporter.setTextureUtils(_:)`.

## Methods

### decompress

```swift title="Declaration"
func decompress(_ texture: CompressedTexture) throws -> Texture
```

Returns a readable texture for a compressed texture.

Defined in `Sources/ThreeExporters/Formats/USDZExporter.swift` and module `ThreeExporters`.

