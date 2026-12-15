---
title: "WebGPU"
sidebar_label: "WebGPU"
description: "Native platform capability checks corresponding to the browser WebGPU utility."
---

```swift title="Declaration"
public enum WebGPU: Sendable
```

Native platform capability checks corresponding to the browser WebGPU utility.

```js
if ( WebGPU.isAvailable() === false ) {
    document.body.appendChild( WebGPU.getErrorMessage() );
}
```

```swift
let available = WebGPU.isAvailable()
```

## Methods

### isAvailable

```swift title="Declaration"
public static func isAvailable() -> Bool
```

Returns `false` because ThreeSwift renders through Metal.

### getErrorMessage

```swift title="Declaration"
public static func getErrorMessage() -> String
```

Returns a message explaining that WebGPU is not available on Apple platforms.

Defined in `Sources/ThreeRenderMetal/Core/Capabilities.swift` and module `ThreeRenderMetal`.

