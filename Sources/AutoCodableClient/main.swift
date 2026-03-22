import AutoCodable
import Foundation

@AutoCodable
struct Per {
    var age: Int?
    var age1: String = ""
    var name = ""
}

@AutoCodable
struct Per1 {
    let age: Int
}

@AutoCodableEnum
enum SpotTriggeredType: String {
    case profit = "PROFIT"
    case loss = "LOSS"
}

@AutoCodable
struct AuthParameters2 {

    @AutoCodableEnum
    enum SpotTriggeredType2: String {
        case profit = "PROFIT"
        case loss = "LOSS"
    }

    @Decode("lot_number")
    var lotNumber = ""
    @Decode("captcha_output")
    var captchaOutput = ""
    @Decode("pass_token")
    var passToken = ""
    @Decode("gen_time")
    @Encode("gen_time_gen_time")
    var genTime = ""
}

let json = """
    {"age": 1, "age1": 100, "name": "Alice"}
    """.data(using: .utf8)!

let decoder = JSONDecoder()
let per = try decoder.decode(Per.self, from: json)
print("Decoded: age=\(String(describing: per.age)), age1=\(per.age1), name=\(per.name)")

//(lldb) po variable
//VariableDeclSyntax
//├─attributes: AttributeListSyntax
//│ ╰─[0]: AttributeSyntax
//│   ├─atSign: atSign
//│   ├─attributeName: IdentifierTypeSyntax
//│   │ ╰─name: identifier("Decode")
//│   ├─leftParen: leftParen
//│   ├─arguments: LabeledExprListSyntax
//│   │ ╰─[0]: LabeledExprSyntax
//│   │   ╰─expression: StringLiteralExprSyntax
//│   │     ├─openingQuote: stringQuote
//│   │     ├─segments: StringLiteralSegmentListSyntax
//│   │     │ ╰─[0]: StringSegmentSyntax
//│   │     │   ╰─content: stringSegment("lot_number")
//│   │     ╰─closingQuote: stringQuote
//│   ╰─rightParen: rightParen
//├─modifiers: DeclModifierListSyntax
//├─bindingSpecifier: keyword(SwiftSyntax.Keyword.var)
//╰─bindings: PatternBindingListSyntax
//  ╰─[0]: PatternBindingSyntax
//    ├─pattern: IdentifierPatternSyntax
//    │ ╰─identifier: identifier("lotNumber")
//    ╰─initializer: InitializerClauseSyntax
//      ├─equal: equal
//      ╰─value: StringLiteralExprSyntax
//        ├─openingQuote: stringQuote
//        ├─segments: StringLiteralSegmentListSyntax
//        │ ╰─[0]: StringSegmentSyntax
//        │   ╰─content: stringSegment("")
//        ╰─closingQuote: stringQuote

//(lldb) po variable
//VariableDeclSyntax
//├─attributes: AttributeListSyntax
//│ ├─[0]: AttributeSyntax
//│ │ ├─atSign: atSign
//│ │ ├─attributeName: IdentifierTypeSyntax
//│ │ │ ╰─name: identifier("Decode")
//│ │ ├─leftParen: leftParen
//│ │ ├─arguments: LabeledExprListSyntax
//│ │ │ ╰─[0]: LabeledExprSyntax
//│ │ │   ╰─expression: StringLiteralExprSyntax
//│ │ │     ├─openingQuote: stringQuote
//│ │ │     ├─segments: StringLiteralSegmentListSyntax
//│ │ │     │ ╰─[0]: StringSegmentSyntax
//│ │ │     │   ╰─content: stringSegment("lot_number")
//│ │ │     ╰─closingQuote: stringQuote
//│ │ ╰─rightParen: rightParen
//│ ╰─[1]: AttributeSyntax
//│   ├─atSign: atSign
//│   ├─attributeName: IdentifierTypeSyntax
//│   │ ╰─name: identifier("Encode")
//│   ├─leftParen: leftParen
//│   ├─arguments: LabeledExprListSyntax
//│   │ ╰─[0]: LabeledExprSyntax
//│   │   ╰─expression: StringLiteralExprSyntax
//│   │     ├─openingQuote: stringQuote
//│   │     ├─segments: StringLiteralSegmentListSyntax
//│   │     │ ╰─[0]: StringSegmentSyntax
//│   │     │   ╰─content: stringSegment("lot_number_en")
//│   │     ╰─closingQuote: stringQuote
//│   ╰─rightParen: rightParen
//├─modifiers: DeclModifierListSyntax
//├─bindingSpecifier: keyword(SwiftSyntax.Keyword.var)
//╰─bindings: PatternBindingListSyntax
//  ╰─[0]: PatternBindingSyntax
//    ├─pattern: IdentifierPatternSyntax
//    │ ╰─identifier: identifier("lotNumber")
//    ╰─initializer: InitializerClauseSyntax
//      ├─equal: equal
//      ╰─value: StringLiteralExprSyntax
//        ├─openingQuote: stringQuote
//        ├─segments: StringLiteralSegmentListSyntax
//        │ ╰─[0]: StringSegmentSyntax
//        │   ╰─content: stringSegment("")
//        ╰─closingQuote: stringQuote

// @Decode("lot_number1", "lot_number2")
//(lldb) po variable
//VariableDeclSyntax
//├─attributes: AttributeListSyntax
//│ ╰─[0]: AttributeSyntax
//│   ├─atSign: atSign
//│   ├─attributeName: IdentifierTypeSyntax
//│   │ ╰─name: identifier("Decode")
//│   ├─leftParen: leftParen
//│   ├─arguments: LabeledExprListSyntax
//│   │ ├─[0]: LabeledExprSyntax
//│   │ │ ├─expression: StringLiteralExprSyntax
//│   │ │ │ ├─openingQuote: stringQuote
//│   │ │ │ ├─segments: StringLiteralSegmentListSyntax
//│   │ │ │ │ ╰─[0]: StringSegmentSyntax
//│   │ │ │ │   ╰─content: stringSegment("lot_number1")
//│   │ │ │ ╰─closingQuote: stringQuote
//│   │ │ ╰─trailingComma: comma
//│   │ ╰─[1]: LabeledExprSyntax
//│   │   ╰─expression: StringLiteralExprSyntax
//│   │     ├─openingQuote: stringQuote
//│   │     ├─segments: StringLiteralSegmentListSyntax
//│   │     │ ╰─[0]: StringSegmentSyntax
//│   │     │   ╰─content: stringSegment("lot_number2")
//│   │     ╰─closingQuote: stringQuote
//│   ╰─rightParen: rightParen
//├─modifiers: DeclModifierListSyntax
//├─bindingSpecifier: keyword(SwiftSyntax.Keyword.var)
//╰─bindings: PatternBindingListSyntax
//  ╰─[0]: PatternBindingSyntax
//    ├─pattern: IdentifierPatternSyntax
//    │ ╰─identifier: identifier("lotNumber")
//    ╰─initializer: InitializerClauseSyntax
//      ├─equal: equal
//      ╰─value: StringLiteralExprSyntax
//        ├─openingQuote: stringQuote
//        ├─segments: StringLiteralSegmentListSyntax
//        │ ╰─[0]: StringSegmentSyntax
//        │   ╰─content: stringSegment("")
//        ╰─closingQuote: stringQuote
