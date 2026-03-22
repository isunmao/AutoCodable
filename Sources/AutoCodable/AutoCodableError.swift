//
//  AutoCodableError.swift
//  AutoCodable
//
//  Created by sun on 2025/4/17.
//

import Foundation

public struct AutoCodableError: Error, CustomStringConvertible {
    public var description: String { text }

    public let text: String
    public init(_ text: String) {
        self.text = text
    }
}
