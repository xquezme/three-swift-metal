---
title: "Controls"
sidebar_label: "Controls"
description: "Abstract base class for controls."
---

```swift title="Declaration"
open class Controls: EventDispatcher
```

Abstract base class for controls.

```js
class MyControls extends THREE.Controls {
  update( delta ) {}
}
```

```swift
final class MyControls: Controls {
    override func update(_ delta: Float = 0) {}
}
```

## Nested Types

### MouseButtons

```swift title="Declaration"
public struct MouseButtons: Sendable, Equatable
```

The mouse-button action assignments.

```js
controls.mouseButtons.LEFT = MOUSE.ROTATE;
```

```swift
controls.mouseButtons.LEFT = 0
```

#### Initializers

##### init

```swift title="Declaration"
public init(LEFT: Int? = nil, MIDDLE: Int? = nil, RIGHT: Int? = nil)
```

#### Properties

##### LEFT

```swift title="Declaration"
public var LEFT: Int?
```

##### MIDDLE

```swift title="Declaration"
public var MIDDLE: Int?
```

##### RIGHT

```swift title="Declaration"
public var RIGHT: Int?
```

### TouchButtons

```swift title="Declaration"
public struct TouchButtons: Sendable, Equatable
```

The touch action assignments.

```js
controls.touches.ONE = TOUCH.ROTATE;
```

```swift
controls.touches.ONE = 0
```

#### Initializers

##### init

```swift title="Declaration"
public init(ONE: Int? = nil, TWO: Int? = nil)
```

#### Properties

##### ONE

```swift title="Declaration"
public var ONE: Int?
```

##### TWO

```swift title="Declaration"
public var TWO: Int?
```

## Initializers

### init

```swift title="Declaration"
public init(_ object: Object3D, _ domElement: AnyObject? = nil)
```

## Properties

### object

```swift title="Declaration"
public var object: Object3D
```

The object managed by the controls.

### domElement

```swift title="Declaration"
public var domElement: AnyObject?
```

The platform element used for event listeners.

### enabled

```swift title="Declaration"
public var enabled: Bool = true
```

Whether the controls respond to user input.

### state

```swift title="Declaration"
public var state: Int = -1
```

The internal state of the controls.

### keys

```swift title="Declaration"
public var keys: [String: Any] = [:]
```

Keyboard input definitions.

### mouseButtons

```swift title="Declaration"
public var mouseButtons: MouseButtons = MouseButtons()
```

Mouse button action assignments.

### touches

```swift title="Declaration"
public var touches: TouchButtons = TouchButtons()
```

Touch action assignments.

## Methods

### connect

```swift title="Declaration"
open func connect(_ element: AnyObject)
```

Connects the controls to the given element.

### disconnect

```swift title="Declaration"
open func disconnect()
```

Disconnects the controls from their element.

### dispose

```swift title="Declaration"
open func dispose()
```

Frees internal resources and removes event listeners.

### update

```swift title="Declaration"
open func update(_ delta: Float = 0)
```

Updates the controls for a simulation step.

Defined in `Sources/ThreeCore/Controls.swift` and module `ThreeCore`.

