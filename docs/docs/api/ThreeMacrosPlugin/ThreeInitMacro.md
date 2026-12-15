---
title: "ThreeInitMacro"
sidebar_label: "ThreeInitMacro"
description: "Public struct ThreeInitMacro in ThreeMacrosPlugin."
---

```swift title="Declaration"
public struct ThreeInitMacro: PeerMacro
```

## Methods

### expansion

```swift title="Declaration"
public static func expansion(
    of node: AttributeSyntax,
    providingPeersOf declaration: some DeclSyntaxProtocol,
    in context: some MacroExpansionContext,
) throws -> [DeclSyntax]
```

Defined in `Sources/ThreeMacrosPlugin/ThreeMemberwiseInitMacro.swift` and module `ThreeMacrosPlugin`.

