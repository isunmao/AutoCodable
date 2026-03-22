//
//  Container.swift
//  AutoCodable
//
//  Created by sun on 2024/1/26.
//

import SwiftSyntax
import SwiftSyntaxMacros

struct Container {
    private let declaration: DeclGroupSyntax
    private let context: MacroExpansionContext
    private var allStoredProperties: [MembersModel] = []

    init(declaration: DeclGroupSyntax, context: some MacroExpansionContext) {
        self.declaration = declaration
        self.context = context
        self.allStoredProperties = getAllStoredProperties()
    }
}

extension Container {
    func decoder() -> DeclSyntax {
        let bodies = allStoredProperties.map { decodingAssignment(for: $0) }.joined(separator: "\n")
        if bodies.isEmpty { return "" }

        let decoder: DeclSyntax = """
            \(raw: declaration.is(ClassDeclSyntax.self) ? "required " : "")init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: AnyCodingKey.self)
                \(raw: bodies)
            }
            """
        return decoder
    }

    func encoder() -> DeclSyntax {
        let bodies = allStoredProperties.map { encodingStatement(for: $0) }.joined(separator: "\n")
        if bodies.isEmpty { return "" }

        let encoder: DeclSyntax = """
            func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: AnyCodingKey.self)
                \(raw: bodies)
            }
            """
        return encoder
    }

    func initializer() -> DeclSyntax {
        if allStoredProperties.isEmpty { return "" }
        let params = allStoredProperties.map { memberwiseParameterLine(for: $0) }.joined(
            separator: ",\n")
        let assignments = allStoredProperties.map { memberwiseAssignmentLine(for: $0) }.joined(
            separator: "\n")
        let initializer: DeclSyntax = """
            init(
                \(raw: params)
            ) {
                \(raw: assignments)
            }
            """
        return initializer
    }
}

extension Container {
    fileprivate func decodingAssignment(for member: MembersModel) -> String {
        let keys = member.decodeKeys.description
        var rhs = "try container.decodeIfPresent(\(member.type).self, keys: \(keys))"
        if let initializer = member.initializerExpr {
            return "self.\(member.label) = \(rhs) ?? \(initializer)"
        }
        if member.isOptional {
            return "self.\(member.label) = \(rhs)"
        }
        rhs = "try container.decode(\(member.type).self, keys: \(keys))"
        return "self.\(member.label) = \(rhs)"
    }

    fileprivate func encodingStatement(for member: MembersModel) -> String {
        "try container.encode(self.\(member.label), key: \"\(member.encodeKey)\")"
    }

    fileprivate func memberwiseParameterLine(for member: MembersModel) -> String {
        if member.isOptional {
            return "\(member.label): \(member.type)? = nil"
        }
        if let initializer = member.initializerExpr {
            return "\(member.label): \(member.type) = \(initializer)"
        }
        return "\(member.label): \(member.type)"
    }

    fileprivate func memberwiseAssignmentLine(for member: MembersModel) -> String {
        "self.\(member.label) = \(member.label)"
    }

    fileprivate func stringArguments(from list: LabeledExprListSyntax) -> [String] {
        list.compactMap { item in
            let expression = item.expression.as(StringLiteralExprSyntax.self)
            let segment = expression?.segments.first?.as(StringSegmentSyntax.self)
            if let content = segment?.content.text, !content.isEmpty {
                return content
            }
            return nil
        }
    }

    fileprivate func attribute(from attribute: AttributeSyntax) -> MembersModel.Attribute? {
        guard let arguments = attribute.arguments?.as(LabeledExprListSyntax.self) else {
            return nil
        }
        let args = stringArguments(from: arguments)
        let name = attribute.attributeName.trimmedDescription
        guard let type = MembersModel.AnnotationType(rawValue: name) else { return nil }
        return MembersModel.Attribute(name: type, arguments: args)
    }

    fileprivate func getAllStoredProperties() -> [MembersModel] {
        declaration.memberBlock.members.compactMap { member in
            guard let variable = member.decl.as(VariableDeclSyntax.self),
                !variable.isStatic, variable.isStored
            else { return nil }
            guard let type = variable.typeName,
                let pattern = variable.bindings.first,
                let label = variable.label
            else { return nil }

            let initializer = pattern.initializer?.value.trimmedDescription
            let annotations: [MembersModel.Attribute] = variable.attributes.compactMap { element in
                guard let attr = element.as(AttributeSyntax.self) else { return nil }
                return attribute(from: attr)
            }
            return MembersModel(
                label: label,
                type: type,
                isOptional: variable.isOptional,
                annotations: annotations,
                initializerExpr: initializer
            )
        }
    }
}

private struct MembersModel {
    enum AnnotationType: String {
        case decode = "Decode"
        case encode = "Encode"
    }

    struct Attribute {
        var name: AnnotationType = .decode
        var arguments: [String] = []
    }

    var label = ""
    var type = ""
    var isOptional = false
    var annotations: [Attribute] = []

    var initializerExpr: String?
}

extension MembersModel {
    var decodeKeys: [String] {
        guard let decode = annotations.first(where: { $0.name == .decode }) else { return [label] }
        return decode.arguments
    }

    var encodeKey: String {
        guard let encode = annotations.first(where: { $0.name == .encode }) else { return label }
        return encode.arguments[0]
    }
}
