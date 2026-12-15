---
title: "WebGL"
sidebar_label: "WebGL"
description: "Native platform capability checks corresponding to the browser WebGL utility."
---

```swift title="Declaration"
public enum WebGL: Sendable
```

Native platform capability checks corresponding to the browser WebGL utility.

ThreeSwift renders with Metal; WebGL is not available in the native runtime.

```js
if ( WebGL.isWebGL2Available() === false ) {
    document.body.appendChild( WebGL.getWebGL2ErrorMessage() );
}
```

```swift
let available = WebGL.isWebGL2Available()
let message = WebGL.getWebGL2ErrorMessage()
```

## Methods

### isWebGL2Available

```swift title="Declaration"
public static func isWebGL2Available() -> Bool
```

Returns `false` because ThreeSwift uses Metal instead of WebGL.

### isColorSpaceAvailable

```swift title="Declaration"
public static func isColorSpaceAvailable(_ colorSpace: String) -> Bool
```

Returns whether the given browser drawing buffer color space is available.

### getWebGL2ErrorMessage

```swift title="Declaration"
public static func getWebGL2ErrorMessage() -> String
```

Returns a message explaining that WebGL 2 is not available on Apple platforms.

Defined in `Sources/ThreeRenderMetal/Core/Capabilities.swift` and module `ThreeRenderMetal`.

