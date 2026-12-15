---
title: "ThreeFlagMacro"
sidebar_label: "ThreeFlagMacro"
description: "Public struct ThreeFlagMacro in ThreeMacrosPlugin."
---

```swift title="Declaration"
public struct ThreeFlagMacro: MemberMacro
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

Defined in `Sources/ThreeMacrosPlugin/ThreeFlagMacro.swift` and module `ThreeMacrosPlugin`.

