//
//  ASTError.swift
//  AutoCodable
//
//  Created by sun on 2024/1/29.
//

import Foundation

struct ASTError: Error, CustomStringConvertible {
    var description: String { text }

    let text: String
    init(_ text: String) {
        self.text = text
    }
}
