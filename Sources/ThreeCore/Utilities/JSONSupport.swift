import CoreGraphics
import Foundation

/// Shared JSON value helpers for internal parsers.
package enum JSONSupport {
    package static func dictionary(_ value: Any?) -> [String: Any]? {
        value as? [String: Any]
    }

    package static func array(_ value: Any?) -> [Any]? {
        guard let value else { return nil }
        if let values = value as? [Any] { return values }
        if let values = value as? [CGFloat] { return values.map { $0 } }
        if let values = value as? [Double] { return values.map { $0 } }
        if let values = value as? [Int] { return values.map { $0 } }
        return nil
    }

    package static func string(_ value: Any?) -> String? {
        value as? String
    }

    package static func bool(_ value: Any?) -> Bool? {
        switch value {
        case let value as Bool:
            return value
        case let value as Int:
            return value != 0
        case let value as NSNumber:
            return value.boolValue
        default:
            return nil
        }
    }

    package static func float(_ value: Any?) -> CGFloat? {
        switch value {
        case let value as CGFloat:
            return value
        case let value as Double:
            return CGFloat(value)
        case let value as Float:
            return CGFloat(value)
        case let value as Int:
            return CGFloat(value)
        case let value as NSNumber:
            return CGFloat(value.doubleValue)
        default:
            return nil
        }
    }

    package static func double(_ value: Any?) -> Double? {
        switch value {
        case let value as Double:
            return value
        case let value as CGFloat:
            return Double(value)
        case let value as Int:
            return Double(value)
        case let value as NSNumber:
            return value.doubleValue
        default:
            return nil
        }
    }

    package static func int(_ value: Any?) -> Int? {
        switch value {
        case let value as Int:
            return value
        case let value as NSNumber:
            return value.intValue
        case let value as CGFloat:
            return Int(value)
        case let value as Float:
            return Int(value)
        case let value as Double:
            return Int(value)
        default:
            return nil
        }
    }

    package static func floats(_ value: Any?) -> [CGFloat]? {
        guard let array = array(value) else { return nil }
        var result: [CGFloat] = []
        result.reserveCapacity(array.count)
        for item in array {
            guard let number = float(item) else { return nil }
            result.append(number)
        }
        return result
    }

    package static func ints(_ value: Any?) -> [Int]? {
        guard let array = array(value) else { return nil }
        var result: [Int] = []
        result.reserveCapacity(array.count)
        for item in array {
            guard let number = int(item) else { return nil }
            result.append(number)
        }
        return result
    }
}
