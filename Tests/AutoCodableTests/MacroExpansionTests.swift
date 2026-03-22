import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

#if canImport(AutoCodableMacros)
    import AutoCodableMacros

    private let macroSuite: [String: Macro.Type] = [
        "AutoCodable": AutoCodable.self,
        "AutoCodableEnum": AutoCodableEnum.self,
        "Decode": Decode.self,
        "Encode": Encode.self,
    ]
#endif

final class MacroExpansionTests: XCTestCase {
    func testAutoCodable_expandsStructWithDecodeAndMemberwiseInit() throws {
        #if canImport(AutoCodableMacros)
            assertMacroExpansion(
                """
                @AutoCodable
                struct AuthParameters {
                    @Decode("lot_number1")
                    var lotNumber = ""
                    var captchaOutput = ""
                    var passToken = ""
                    var genTime = ""
                }
                """,
                expandedSource: """
                    struct AuthParameters {
                        var lotNumber = ""
                        var captchaOutput = ""
                        var passToken = ""
                        var genTime = ""

                        init(from decoder: Decoder) throws {
                            let container = try decoder.container(keyedBy: AnyCodingKey.self)
                            self.lotNumber = try container.decodeIfPresent(String.self, keys: ["lot_number1"]) ?? ""
                            self.captchaOutput = try container.decodeIfPresent(String.self, keys: ["captchaOutput"]) ?? ""
                            self.passToken = try container.decodeIfPresent(String.self, keys: ["passToken"]) ?? ""
                            self.genTime = try container.decodeIfPresent(String.self, keys: ["genTime"]) ?? ""
                        }

                        func encode(to encoder: Encoder) throws {
                            var container = encoder.container(keyedBy: AnyCodingKey.self)
                            try container.encode(self.lotNumber, key: "lotNumber")
                            try container.encode(self.captchaOutput, key: "captchaOutput")
                            try container.encode(self.passToken, key: "passToken")
                            try container.encode(self.genTime, key: "genTime")
                        }

                        init(
                            lotNumber: String = "",
                            captchaOutput: String = "",
                            passToken: String = "",
                            genTime: String = ""
                        ) {
                            self.lotNumber = lotNumber
                            self.captchaOutput = captchaOutput
                            self.passToken = passToken
                            self.genTime = genTime
                        }
                    }

                    extension AuthParameters: Codable {
                    }
                    """,
                macros: macroSuite
            )
        #else
            throw XCTSkip("Macro tests run on the host toolchain only.")
        #endif
    }

    func testAutoCodable_expandsEncodeKeyOverride() throws {
        #if canImport(AutoCodableMacros)
            assertMacroExpansion(
                """
                @AutoCodable
                struct Row {
                    @Decode("in_key")
                    @Encode("out_key")
                    var value = ""
                }
                """,
                expandedSource: """
                    struct Row {
                        var value = ""

                        init(from decoder: Decoder) throws {
                            let container = try decoder.container(keyedBy: AnyCodingKey.self)
                            self.value = try container.decodeIfPresent(String.self, keys: ["in_key"]) ?? ""
                        }

                        func encode(to encoder: Encoder) throws {
                            var container = encoder.container(keyedBy: AnyCodingKey.self)
                            try container.encode(self.value, key: "out_key")
                        }

                        init(
                            value: String = ""
                        ) {
                            self.value = value
                        }
                    }

                    extension Row: Codable {
                    }
                    """,
                macros: macroSuite
            )
        #else
            throw XCTSkip("Macro tests run on the host toolchain only.")
        #endif
    }

    func testAutoCodable_optionalUsesDecodeIfPresentWithoutFallback() throws {
        #if canImport(AutoCodableMacros)
            assertMacroExpansion(
                """
                @AutoCodable
                struct Opt {
                    var count: Int?
                }
                """,
                expandedSource: """
                    struct Opt {
                        var count: Int?

                        init(from decoder: Decoder) throws {
                            let container = try decoder.container(keyedBy: AnyCodingKey.self)
                            self.count = try container.decodeIfPresent(Int.self, keys: ["count"])
                        }

                        func encode(to encoder: Encoder) throws {
                            var container = encoder.container(keyedBy: AnyCodingKey.self)
                            try container.encode(self.count, key: "count")
                        }

                        init(
                            count: Int? = nil
                        ) {
                            self.count = count
                        }
                    }

                    extension Opt: Codable {
                    }
                    """,
                macros: macroSuite
            )
        #else
            throw XCTSkip("Macro tests run on the host toolchain only.")
        #endif
    }

    func testAutoCodable_classUsesRequiredInitFromDecoder() throws {
        #if canImport(AutoCodableMacros)
            assertMacroExpansion(
                """
                @AutoCodable
                final class Box {
                    var id = 0
                }
                """,
                expandedSource: """
                    final class Box {
                        var id = 0

                        required init(from decoder: Decoder) throws {
                            let container = try decoder.container(keyedBy: AnyCodingKey.self)
                            self.id = try container.decodeIfPresent(Int.self, keys: ["id"]) ?? 0
                        }

                        func encode(to encoder: Encoder) throws {
                            var container = encoder.container(keyedBy: AnyCodingKey.self)
                            try container.encode(self.id, key: "id")
                        }

                        init(
                            id: Int = 0
                        ) {
                            self.id = id
                        }
                    }

                    extension Box: Codable {
                    }
                    """,
                macros: macroSuite
            )
        #else
            throw XCTSkip("Macro tests run on the host toolchain only.")
        #endif
    }

    func testAutoCodableEnum_expandsRawValueDecoderAndProtocolConformance() throws {
        #if canImport(AutoCodableMacros)
            assertMacroExpansion(
                """
                @AutoCodableEnum
                enum Spot: String, CaseIterable, Codable {
                    case profit = "PROFIT"
                    case loss = "LOSS"
                }
                """,
                expandedSource: """
                    enum Spot: String, CaseIterable, Codable {
                        case profit = "PROFIT"
                        case loss = "LOSS"

                        init(from decoder: Decoder) throws {
                            self = try Self (rawValue: decoder.singleValueContainer().decode(RawValue.self)) ?? Self.allCases.last!
                        }
                    }

                    extension Spot: CaseIterableDefaultsLast {
                    }
                    """,
                macros: macroSuite
            )
        #else
            throw XCTSkip("Macro tests run on the host toolchain only.")
        #endif
    }
}
