---
title: "ThreeDefaultInitMacro"
sidebar_label: "ThreeDefaultInitMacro"
description: "Public struct ThreeDefaultInitMacro in ThreeMacrosPlugin."
---

```swift title="Declaration"
public struct ThreeDefaultInitMacro: MemberMacro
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

Defined in `Sources/ThreeMacrosPlugin/ThreeDefaultInitMacro.swift` and module `ThreeMacrosPlugin`.

