#if os(macOS)
    import SwiftSyntaxMacros
    import SwiftSyntaxMacrosTestSupport
    import XCTest
    @testable import ThreeMacrosPlugin

    final class ThreeFlagMacroTests: XCTestCase {
        private let macros: [String: Macro.Type] = [
            "ThreeFlag": ThreeFlagMacro.self
        ]

        func testExpandsTrueFlag() {
            assertMacroExpansion(
                """
                @ThreeFlag("isMesh")
                public final class Mesh {}
                """,
                expandedSource: """
                    public final class Mesh {

                        nonisolated public var isMesh: Bool {
                            true
                        }
                    }
                    """,
                macros: macros,
            )
        }
    }
#endif
