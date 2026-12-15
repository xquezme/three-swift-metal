import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct ThreeMacrosPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        ThreeFlagMacro.self,
        ThreeMemberwiseInitMacro.self,
        ThreeInitMacro.self,
        ThreeDefaultInitMacro.self,
    ]
}
