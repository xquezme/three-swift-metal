---
title: "GeometryCompressionUtils"
sidebar_label: "GeometryCompressionUtils"
description: "Utilities for packing geometry attributes into compact integer encodings."
---

```swift title="Declaration"
public enum GeometryCompressionUtils
```

Utilities for packing geometry attributes into compact integer encodings.

```js
import * as GeometryCompressionUtils from 'three/addons/utils/GeometryCompressionUtils.js';
GeometryCompressionUtils.compressNormals( geometry, 'OCT1Byte' );
```

```swift
GeometryCompressionUtils.compressNormals(geometry, "OCT1Byte")
```

## Methods

### compressNormals

```swift title="Declaration"
public static func compressNormals(_ geometry: BufferGeometry, _ encodeMethod: String)
```

Compresses the normal attribute with the selected encoding method.

### compressPositions

```swift title="Declaration"
public static func compressPositions(_ geometry: BufferGeometry)
```

Compresses the position attribute with 16-bit quantized coordinates.

### compressUvs

```swift title="Declaration"
public static func compressUvs(_ geometry: BufferGeometry)
```

Compresses the uv attribute with normalized or quantized 16-bit values.

Defined in `Sources/ThreeHelpers/Geometry/GeometryCompressionUtils.swift` and module `ThreeHelpers`.

