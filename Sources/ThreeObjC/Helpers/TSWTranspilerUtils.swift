import Foundation
import ThreeShaderTranspiler
import ThreeSwift

@objc(TSWTranspilerUtils)
@MainActor
public final class TSWTranspilerUtils: NSObject {
    @objc public static func isPrimitive(_ value: String) -> Bool { TranspilerUtils.isPrimitive(value) }
    @objc public static func isBuiltinType(_ value: String) -> Bool { TranspilerUtils.isBuiltinType(value) }
    @objc public static func toFloatType(_ type: String) -> String { TranspilerUtils.toFloatType(type) }
    @objc public static func isExpression() -> Bool { TranspilerUtils.isExpression(TranspilerStatementInfo()) }
}
