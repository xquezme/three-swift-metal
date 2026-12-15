#if os(macOS)
    import SwiftSyntaxMacros
    import SwiftSyntaxMacrosTestSupport
    import XCTest
    @testable import ThreeMacrosPlugin

    final class MemberwiseInitMacroTests: XCTestCase {
        private let macros: [String: Macro.Type] = [
            "ThreeMemberwiseInit": ThreeMemberwiseInitMacro.self,
            "ThreeDefaultInit": ThreeDefaultInitMacro.self,
        ]

        func testPublicStructUsesPropertyDefaults() {
            assertMacroExpansion(
                """
                @ThreeMemberwiseInit
                public struct Options {
                    public var opacity: Double = 1
                    public var label: String
                }
                """,
                expandedSource: """
                    public struct Options {
                        public var opacity: Double = 1
                        public var label: String

                        public init(
                            opacity: Double = 1,
                            label: String
                        ) {
                            self.opacity = opacity
                            self.label = label
                        }
                    }
                    """,
                macros: macros,
            )
        }

        func testOptionalsDefaultToNilWhenRequested() {
            assertMacroExpansion(
                """
                @ThreeMemberwiseInit(optionalsDefaultNil: true)
                public struct Options {
                    public var name: String?
                    public var count: Int
                }
                """,
                expandedSource: """
                    public struct Options {
                        public var name: String?
                        public var count: Int

                        public init(
                            name: String? = nil,
                            count: Int
                        ) {
                            self.name = name
                            self.count = count
                        }
                    }
                    """,
                macros: macros,
            )
        }

        func testPublicInitDiagnosesPrivateProperty() {
            assertMacroExpansion(
                """
                @ThreeMemberwiseInit
                public struct Options {
                    private var secret: Int
                    public var count: Int
                }
                """,
                expandedSource: """
                    public struct Options {
                        private var secret: Int
                        public var count: Int

                        public init(
                            count: Int
                        ) {
                            self.count = count
                        }
                    }
                    """,
                diagnostics: [
                    DiagnosticSpec(
                        message:
                            "@ThreeMemberwiseInit public init would expose private property 'secret'; add @ThreeInit(skip: true)",
                        line: 3,
                        column: 5,
                    )
                ],
                macros: macros,
            )
        }
        func testDefaultInitGeneratesRequiredInitializer() {
            assertMacroExpansion(
                """
                @ThreeDefaultInit("MeshBasicMaterial")
                public class MeshBasicMaterial: Material {}
                """,
                expandedSource: """
                    public class MeshBasicMaterial: Material {

                        public required init() {
                            super.init()
                            type = "MeshBasicMaterial"
                        }
                    }
                    """,
                macros: macros,
            )
        }
    }
#endif
