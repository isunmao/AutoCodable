//
//  Convertible.swift
//  AutoCodable
//
//  Created by sun on 2025/4/17.
//

import Foundation

protocol Convertible {
    static func convert(from value: Any) -> Self?
}

extension Bool: Convertible {
    static func convert(from value: Any) -> Bool? {
        switch value {
        case let value as Int: value != .zero
        case let value as UInt: value != .zero
        case let value as Double: value != .zero
        case let value as String:
            switch value.lowercased() {
            case "true", "yes": true
            case "false", "no": false
            default: nil
            }
        default: nil
        }
    }
}

extension Decimal: Convertible {
    static func convert(from value: Any) -> Decimal? {
        switch value {
        case let value as Int: Decimal(value)
        case let value as UInt: Decimal(value)
        case let value as Double: Decimal(value)
        case let value as String: Decimal(string: value)
        default: nil
        }
    }
}

extension String: Convertible {
    static func convert(from value: Any) -> String? {
        switch value {
        case let value as Int: String(value)
        case let value as UInt: String(value)
        case let value as Double: String(value)
        case let value as Bool: value ? "true" : "false"
        default: nil
        }
    }
}

protocol FloatConvertible: LosslessStringConvertible, Convertible {}
extension Float: FloatConvertible {}
extension Double: FloatConvertible {}
extension FloatConvertible {
    static func convert(from value: Any) -> Self? {
        switch value {
        case let value as String: Self(value)
        case let value as Bool: (value ? 1 : 0) as? Self
        default: nil
        }
    }
}

protocol IntegerConvertible: LosslessStringConvertible, Convertible {}
extension Int: IntegerConvertible {}
extension Int8: IntegerConvertible {}
extension Int16: IntegerConvertible {}
extension Int32: IntegerConvertible {}
extension Int64: IntegerConvertible {}
extension UInt: IntegerConvertible {}
extension UInt8: IntegerConvertible {}
extension UInt16: IntegerConvertible {}
extension UInt32: IntegerConvertible {}
extension UInt64: IntegerConvertible {}
//@available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, visionOS 2.0, *)
//extension Int128: IntegerConvertible {}
//@available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, visionOS 2.0, *)
//extension UInt128: IntegerConvertible {}
extension IntegerConvertible {
    static func convert(from value: Any) -> Self? {
        switch value {
        case let value as String: Self(value)
        case let value as Bool: (value ? 1 : 0) as? Self
        default: nil
        }
    }
}

extension Optional: Convertible {
    static func convert(from value: Any) -> Wrapped?? {
        switch value {
        case let value as Wrapped: Optional(value)
        default: (Wrapped.self as? Convertible.Type)?.convert(from: value) as? Wrapped
        }
    }
}
