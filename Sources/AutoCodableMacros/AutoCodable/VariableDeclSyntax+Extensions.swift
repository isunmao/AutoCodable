//
//  VariableDeclSyntax+Extensions.swift
//  AutoCodable
//
//  Created by sun on 2024/1/26.
//

import SwiftSyntax

extension VariableDeclSyntax {
    /// Check if this variable has the syntax of a stored property.
    var isStored: Bool {
        guard let binding = bindings.first,
            bindings.count == 1,
            !isLazy, !isConstant
        else {
            return false
        }

        switch binding.accessorBlock?.accessors {
        case .none:
            return true
        case .accessors(let node):
            // traverse accessors
            for accessor in node {
                switch accessor.accessorSpecifier.tokenKind {
                case .keyword(.willSet), .keyword(.didSet):
                    // stored properties can have observers
                    break
                default:
                    // everything else makes it a computed property
                    return false
                }
            }
            return true
        case .getter:
            return false
        }
    }

    var isConstant: Bool {
        bindingSpecifier.tokenKind == .keyword(.let) && bindings.first?.initializer != nil
    }

    var isStatic: Bool {
        modifiers.contains { $0.name.tokenKind == .keyword(.static) }
    }

    var isPrivate: Bool {
        modifiers.contains { $0.name.tokenKind == .keyword(.private) }
    }

    var isLazy: Bool {
        modifiers.contains { $0.name.tokenKind == .keyword(.lazy) }
    }
}

extension VariableDeclSyntax {
    var label: String? {
        bindings.first?.as(PatternBindingSyntax.self)?.pattern.as(IdentifierPatternSyntax.self)?
            .identifier.text
    }

    var typeName: String? {
        guard let binding = bindings.first?.as(PatternBindingSyntax.self) else { return nil }
        guard let type = binding.typeAnnotation?.as(TypeAnnotationSyntax.self)?.type else {
            guard let value = binding.initializer?.as(InitializerClauseSyntax.self)?.value else {
                return nil
            }
            let type: String? =
                if value.is(IntegerLiteralExprSyntax.self) {
                    "Int"
                } else if value.is(StringLiteralExprSyntax.self) {
                    "String"
                } else if value.is(FloatLiteralExprSyntax.self) {
                    "Double"
                } else if value.is(BooleanLiteralExprSyntax.self) {
                    "Bool"
                } else if value.is(FunctionCallExprSyntax.self) {
                    removeParentheses(value.description)
                } else { nil }
            return type
        }
        if let wrappedType = type.as(OptionalTypeSyntax.self)?.wrappedType {
            return wrappedType.trimmedDescription
        }
        return type.trimmedDescription
    }

    var isOptional: Bool {
        guard let binding = bindings.first?.as(PatternBindingSyntax.self) else { return false }
        return binding.typeAnnotation?.as(TypeAnnotationSyntax.self)?.type.is(
            OptionalTypeSyntax.self) == true
    }

    var initializer: String? {
        guard let binding = bindings.first?.as(PatternBindingSyntax.self) else { return nil }
        return binding.initializer?.as(InitializerClauseSyntax.self)?.value.trimmedDescription
    }

    private func removeParentheses(_ value: String) -> String {
        var value = value
        value.removeLast(2)
        return value
    }
}
