---
title: "InspectorMemoryInfo"
sidebar_label: "InspectorMemoryInfo"
description: "Memory counters reported by a renderer."
---

```swift title="Declaration"
public struct InspectorMemoryInfo: Sendable, Equatable
```

Memory counters reported by a renderer.

## Properties

### total

```swift title="Declaration"
public var total: Double
```

The total allocated bytes.

### attributes

```swift title="Declaration"
public var attributes: Int
```

The number of buffer attributes.

### attributesSize

```swift title="Declaration"
public var attributesSize: Double
```

The bytes used by buffer attributes.

### geometries

```swift title="Declaration"
public var geometries: Int
```

The number of geometries.

### indexAttributes

```swift title="Declaration"
public var indexAttributes: Int
```

The number of index attributes.

### indexAttributesSize

```swift title="Declaration"
public var indexAttributesSize: Double
```

The bytes used by index attributes.

### indirectStorageAttributes

```swift title="Declaration"
public var indirectStorageAttributes: Int
```

The number of indirect storage attributes.

### indirectStorageAttributesSize

```swift title="Declaration"
public var indirectStorageAttributesSize: Double
```

The bytes used by indirect storage attributes.

### programs

```swift title="Declaration"
public var programs: Int
```

The number of programs.

### programsSize

```swift title="Declaration"
public var programsSize: Double
```

The bytes used by programs.

### readbackBuffers

```swift title="Declaration"
public var readbackBuffers: Int
```

The number of readback buffers.

### readbackBuffersSize

```swift title="Declaration"
public var readbackBuffersSize: Double
```

The bytes used by readback buffers.

### renderTargets

```swift title="Declaration"
public var renderTargets: Int
```

The number of render targets.

### storageAttributes

```swift title="Declaration"
public var storageAttributes: Int
```

The number of storage attributes.

### storageAttributesSize

```swift title="Declaration"
public var storageAttributesSize: Double
```

The bytes used by storage attributes.

### textures

```swift title="Declaration"
public var textures: Int
```

The number of textures.

### texturesSize

```swift title="Declaration"
public var texturesSize: Double
```

The bytes used by textures.

### uniformBuffers

```swift title="Declaration"
public var uniformBuffers: Int
```

The number of uniform buffers.

### uniformBuffersSize

```swift title="Declaration"
public var uniformBuffersSize: Double
```

The bytes used by uniform buffers.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

