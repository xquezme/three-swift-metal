---
title: "PlatformMetalView"
sidebar_label: "PlatformMetalView"
description: "A MetalKit view configured for ThreeSwift rendering, lifecycle-aware frame pacing, and input events."
---

```swift title="Declaration"
open class PlatformMetalView: MTKView
```

A MetalKit view configured for ThreeSwift rendering, lifecycle-aware frame pacing, and input events.

The view supports native touch, mouse, keyboard, scroll, pinch, and rotation events on
iOS and macOS and forwards them as `MetalViewEvent` values through `eventHandler`.

## Initializers

### init

```swift title="Declaration"
public override init(frame frameRect: CGRect, device: (any MTLDevice)?)
```

Creates a platform view with the supplied frame and Metal device.

### init (2)

```swift title="Declaration"
public required init(coder: NSCoder)
```

Creates a platform view from an archive.

## Properties

### eventHandler

```swift title="Declaration"
public var eventHandler: ((MetalViewEvent) -> Void)?
```

Receives normalized pointer, key, scroll, and gesture events from the view.

### onDrawableSizeChange

```swift title="Declaration"
public var onDrawableSizeChange: ((CGSize) -> Void)?
```

Called whenever the drawable size changes in pixels.

### onDisplayTraitsChange

```swift title="Declaration"
public var onDisplayTraitsChange: ((MetalDisplayTraits) -> Void)?
```

Called when display scaling, refresh rate, display count, or Reduce Motion traits change.

### displayTraits

```swift title="Declaration"
public private(set) var displayTraits = MetalDisplayTraits()
```

The latest display, refresh-rate, and accessibility traits for the view.

### acceptsFirstResponder

```swift title="Declaration"
public override var acceptsFirstResponder: Bool
```

### isOpaque

```swift title="Declaration"
public override var isOpaque: Bool
```

## Methods

### refreshDisplayTraits

```swift title="Declaration"
public func refreshDisplayTraits() -> MetalDisplayTraits
```

Refreshes Retina scale, ProMotion refresh rate, display count, and Reduce Motion traits.

Updates `preferredFramesPerSecond` from the traits and invokes `onDisplayTraitsChange`
when the traits differ from the previous snapshot.

### didMoveToWindow

```swift title="Declaration"
public override func didMoveToWindow()
```

### layoutSubviews

```swift title="Declaration"
public override func layoutSubviews()
```

### touchesBegan

```swift title="Declaration"
public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?)
```

### touchesMoved

```swift title="Declaration"
public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?)
```

### touchesEnded

```swift title="Declaration"
public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?)
```

### touchesCancelled

```swift title="Declaration"
public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?)
```

### pressesBegan

```swift title="Declaration"
public override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?)
```

### pressesEnded

```swift title="Declaration"
public override func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent?)
```

### pressesCancelled

```swift title="Declaration"
public override func pressesCancelled(_ presses: Set<UIPress>, with event: UIPressesEvent?)
```

### gestureRecognizer

```swift title="Declaration"
public func gestureRecognizer(
    _ gestureRecognizer: UIGestureRecognizer,
    shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer,
) -> Bool
```

### layout

```swift title="Declaration"
public override func layout()
```

### viewDidMoveToWindow

```swift title="Declaration"
public override func viewDidMoveToWindow()
```

### viewDidChangeBackingProperties

```swift title="Declaration"
public override func viewDidChangeBackingProperties()
```

### updateTrackingAreas

```swift title="Declaration"
public override func updateTrackingAreas()
```

### mouseDown

```swift title="Declaration"
public override func mouseDown(with event: NSEvent)
```

### mouseDragged

```swift title="Declaration"
public override func mouseDragged(with event: NSEvent)
```

### mouseUp

```swift title="Declaration"
public override func mouseUp(with event: NSEvent)
```

### rightMouseDown

```swift title="Declaration"
public override func rightMouseDown(with event: NSEvent)
```

### rightMouseDragged

```swift title="Declaration"
public override func rightMouseDragged(with event: NSEvent)
```

### rightMouseUp

```swift title="Declaration"
public override func rightMouseUp(with event: NSEvent)
```

### otherMouseDown

```swift title="Declaration"
public override func otherMouseDown(with event: NSEvent)
```

### otherMouseDragged

```swift title="Declaration"
public override func otherMouseDragged(with event: NSEvent)
```

### otherMouseUp

```swift title="Declaration"
public override func otherMouseUp(with event: NSEvent)
```

### mouseMoved

```swift title="Declaration"
public override func mouseMoved(with event: NSEvent)
```

### scrollWheel

```swift title="Declaration"
public override func scrollWheel(with event: NSEvent)
```

### magnify

```swift title="Declaration"
public override func magnify(with event: NSEvent)
```

### rotate

```swift title="Declaration"
public override func rotate(with event: NSEvent)
```

### keyDown

```swift title="Declaration"
public override func keyDown(with event: NSEvent)
```

### keyUp

```swift title="Declaration"
public override func keyUp(with event: NSEvent)
```

Defined in `Sources/ThreeRenderMetal/Platform/MetalPlatformView.swift` and module `ThreeRenderMetal`.

