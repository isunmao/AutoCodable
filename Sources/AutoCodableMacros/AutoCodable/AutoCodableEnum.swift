//
//  AutoCodableEnum.swift
//
//
//  Created by sun on 2024/6/18.
//

import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

public struct AutoCodableEnum: ExtensionMacro {
    public static func expansion(
        of node: AttributeSyntax, attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol, conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        guard declaration.is(EnumDeclSyntax.self) else { return [] }
        let codable: DeclSyntax = """
            extension \(type.trimmed): CaseIterableDefaultsLast {}
            """
        return [codable.cast(ExtensionDeclSyntax.self)]
    }
}

extension AutoCodableEnum: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax, providingMembersOf declaration: some DeclGroupSyntax,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard declaration.is(EnumDeclSyntax.self) else { return [] }
        let decoder: DeclSyntax = """
            init(from decoder: Decoder) throws {
                self = try Self(rawValue: decoder.singleValueContainer().decode(RawValue.self)) ?? Self.allCases.last!
            }
            """
        return [decoder]
    }
}
