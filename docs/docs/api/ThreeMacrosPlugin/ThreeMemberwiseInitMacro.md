---
title: "ThreeMemberwiseInitMacro"
sidebar_label: "ThreeMemberwiseInitMacro"
description: "Public struct ThreeMemberwiseInitMacro in ThreeMacrosPlugin."
---

```swift title="Declaration"
public struct ThreeMemberwiseInitMacro: MemberMacro
```

## Methods

### expansion

```swift title="Declaration"
public static func expansion(
    of node: AttributeSyntax,
    providingMembersOf declaration: some DeclGroupSyntax,
    conformingTo protocols: [TypeSyntax],
    in context: some MacroExpansionContext,
) throws -> [DeclSyntax]
```

Defined in `Sources/ThreeMacrosPlugin/ThreeMemberwiseInitMacro.swift` and module `ThreeMacrosPlugin`.

