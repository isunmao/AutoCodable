import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

public struct Decode: PeerMacro {
    public static func expansion(
        of node: SwiftSyntax.AttributeSyntax,
        providingPeersOf declaration: some SwiftSyntax.DeclSyntaxProtocol,
        in context: some SwiftSyntaxMacros.MacroExpansionContext
    ) throws -> [SwiftSyntax.DeclSyntax] {
        []
    }
}

public struct Encode: PeerMacro {
    public static func expansion(
        of node: SwiftSyntax.AttributeSyntax,
        providingPeersOf declaration: some SwiftSyntax.DeclSyntaxProtocol,
        in context: some SwiftSyntaxMacros.MacroExpansionContext
    ) throws -> [SwiftSyntax.DeclSyntax] {
        []
    }
}

public struct AutoCodable: ExtensionMacro {
    public static func expansion(
        of node: AttributeSyntax, attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol, conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {

        let isSupport =
            declaration.is(ClassDeclSyntax.self) || declaration.is(StructDeclSyntax.self)
            || declaration.is(EnumDeclSyntax.self)
        guard isSupport else { throw ASTError("Only class/struct/enum is supported") }

        if let inheritedTypes = declaration.inheritanceClause?.inheritedTypes,
            inheritedTypes.contains(where: { $0.type.trimmedDescription == "Codable" })
        {
            return []
        }

        let codable: DeclSyntax = """
            extension \(type.trimmed): Codable {}
            """
        return [codable.cast(ExtensionDeclSyntax.self)]
    }
}

extension AutoCodable: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax, providingMembersOf declaration: some DeclGroupSyntax,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {

        let container = Container(declaration: declaration, context: context)
        let decoder = container.decoder()
        let encoder = container.encoder()
        let initializer = container.initializer()

        return [decoder, encoder, initializer]
    }
}
