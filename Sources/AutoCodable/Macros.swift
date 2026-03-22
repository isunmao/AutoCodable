// The Swift Programming Language
// https://docs.swift.org/swift-book

@attached(extension, conformances: Codable)
@attached(member, names: named(init(from:)), named(encode(to:)), arbitrary)
public macro AutoCodable() = #externalMacro(module: "AutoCodableMacros", type: "AutoCodable")

@attached(extension, conformances: CaseIterableDefaultsLast)
@attached(member, names: named(init(from:)), named(encode(to:)), arbitrary)
public macro AutoCodableEnum() =
    #externalMacro(module: "AutoCodableMacros", type: "AutoCodableEnum")

@attached(peer)
public macro Decode(_ key: String...) = #externalMacro(module: "AutoCodableMacros", type: "Decode")

@attached(peer)
public macro Encode(_ key: String) = #externalMacro(module: "AutoCodableMacros", type: "Encode")
