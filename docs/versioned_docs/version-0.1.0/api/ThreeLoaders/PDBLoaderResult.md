---
title: "PDBLoaderResult"
sidebar_label: "PDBLoaderResult"
description: "Parsed atoms, bonds, and geometries for a PDB file."
---

```swift title="Declaration"
public struct PDBLoaderResult
```

Parsed atoms, bonds, and geometries for a PDB file.

## Initializers

### init

```swift title="Declaration"
public init(geometryAtoms: BufferGeometry, geometryBonds: BufferGeometry, atoms: [[Any]])
```

## Properties

### geometryAtoms

```swift title="Declaration"
public var geometryAtoms: BufferGeometry
```

Atom point positions and colors.

### geometryBonds

```swift title="Declaration"
public var geometryBonds: BufferGeometry
```

Bond line positions.

### atoms

```swift title="Declaration"
public var atoms: [[Any]]
```

Raw atom records as `[x, y, z, [r, g, b], elementName]`.

Defined in `Sources/ThreeLoaders/PDBLoader.swift` and module `ThreeLoaders`.

