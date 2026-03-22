//
//  KeyedContainer+Extensions.swift
//  AutoCodable
//
//  Created by sun on 2024/2/1.
//

import Foundation

extension KeyedDecodingContainer where K == AnyCodingKey {
    public func decode<Value: Decodable>(_ type: Value.Type, keys: [String]) throws -> Value {
        if let value = try decodeIfPresent(type, keys: keys) { return value }
        throw AutoCodableError(
            "Keys \(keys) not found or type not match or collection contains null.")
    }

    public func decodeIfPresent<Value: Decodable>(_ type: Value.Type, keys: [String]) throws
        -> Value?
    {
        for key in keys {
            if let value = tryDecodeIfPresent(type, key: key) { return value }
        }
        return nil
    }

    private func tryDecodeIfPresent<Value: Decodable>(_ type: Value.Type, key: String) -> Value? {
        let segments = key.split(separator: ".").map(String.init)
        guard !segments.isEmpty, segments.allSatisfy({ !$0.isEmpty }) else { return nil }

        var container = self
        for segment in segments.dropLast() {
            guard let codingKey = AnyCodingKey(stringValue: segment) else { return nil }
            guard
                let nested = try? container.nestedContainer(
                    keyedBy: AnyCodingKey.self, forKey: codingKey)
            else { return nil }
            container = nested
        }
        guard let leafKey = AnyCodingKey(stringValue: segments[segments.count - 1]) else {
            return nil
        }
        if let value = try? container.decodeIfPresent(type, forKey: leafKey) { return value }

        guard let anyValue = try? container.decodeIfPresent(AnyCodable.self, forKey: leafKey) else {
            return nil
        }
        return (Value.self as? Convertible.Type)?.convert(from: anyValue.value) as? Value
    }
}

extension KeyedEncodingContainer where K == AnyCodingKey {
    public mutating func encode<Value: Encodable>(_ value: Value, key: String) throws {
        guard let key = AnyCodingKey(stringValue: key) else { return }
        try encode(value, forKey: key)
    }
}
