---
title: "Console"
sidebar_label: "Console"
description: "The Console tab with filters, badges, and message deduplication."
---

```swift title="Declaration"
public final class Console: InspectorTabBase
```

The Console tab with filters, badges, and message deduplication.

## Initializers

### init

```swift title="Declaration"
public init(options: TabOptions = TabOptions())
```

Creates the Console tab.

## Properties

### filters

```swift title="Declaration"
public var filters: [String: Bool] = ["info": true, "warn": true, "error": true]
```

The active message filters.

### filterText

```swift title="Declaration"
public var filterText: String = ""
/// The unread error count.
```

The lowercase filter text.

### unreadErrors

```swift title="Declaration"
public var unreadErrors: Int = 0
```

### unreadWarns

```swift title="Declaration"
public var unreadWarns: Int = 0
```

The unread warning count.

### tabBadgeContainer

```swift title="Declaration"
public let tabBadgeContainer: InspectorElement
```

The tab badge container.

### tabErrorBadge

```swift title="Declaration"
public let tabErrorBadge: InspectorElement
```

The tab error badge.

### tabWarnBadge

```swift title="Declaration"
public let tabWarnBadge: InspectorElement
```

The tab warning badge.

### logContainer

```swift title="Declaration"
public let logContainer: InspectorElement
```

The log container element.

### filterInput

```swift title="Declaration"
public let filterInput: InspectorElement
```

The filter input.

## Methods

### applyFilters

```swift title="Declaration"
public func applyFilters()
```

Applies the type and text filters.

### copyAll

```swift title="Declaration"
public func copyAll(_ button: InspectorElement)
```

Copies visible messages to the clipboard.

### getIcon

```swift title="Declaration"
public func getIcon(_ type: String, _ subType: String) -> String?
```

Returns the icon for a message type.

### setActive

```swift title="Declaration"
public override func setActive(_ isActive: Bool)
```

Sets the active state and clears unread messages when active.

### update

```swift title="Declaration"
public override func update(inspector: Inspector)
```

Updates unread counts when the console becomes active.

### clearUnread

```swift title="Declaration"
public func clearUnread()
```

Clears the unread error and warning counts.

### updateBadges

```swift title="Declaration"
public func updateBadges()
```

Updates the unread badges.

### addMessage

```swift title="Declaration"
public func addMessage(_ type: String, _ text: String)
```

Adds a message to the log.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

