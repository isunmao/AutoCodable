import AutoCodable
import XCTest

@AutoCodable
private struct DecodeKeyFixture {
    @Decode("remote_name")
    var localName = ""
    var count = 0
}

@AutoCodable
private struct EncodeKeyFixture {
    @Encode("serialized_label")
    var field = "x"
}

@AutoCodable
private struct ConvertibleStringFixture {
    var text = ""
}

@AutoCodableEnum
private enum RawEnumFixture: String, CaseIterable, Codable {
    case first = "FIRST"
    case fallback = "FALLBACK"
}

@AutoCodable
private struct SymmetricFixture {
    var title = ""
    var count = 0
}

@AutoCodable
private struct NestedDecodeKeyFixture {
    @Decode("user.name1.name")
    var userName = ""
}

final class AutoCodableJSONTests: XCTestCase {
    func testDecodeUsesDecodeAnnotationKey() throws {
        let data = #"{"remote_name": "alice", "count": 3}"#.data(using: .utf8)!
        let v = try JSONDecoder().decode(DecodeKeyFixture.self, from: data)
        XCTAssertEqual(v.localName, "alice")
        XCTAssertEqual(v.count, 3)
    }

    func testDecodeNestedKeyPathFromDotNotation() throws {
        let data = #"{"user": {"name1": {"name": "xx"}, "age": 12}}"#.data(using: .utf8)!
        let v = try JSONDecoder().decode(NestedDecodeKeyFixture.self, from: data)
        XCTAssertEqual(v.userName, "xx")
    }

    func testDecodeNestedKeyPathFallsBackToEarlierKey() throws {
        let data = #"{"userName": "flat", "user": {"name": "nested"}}"#.data(using: .utf8)!
        let v = try JSONDecoder().decode(NestedDecodeKeyFixture.self, from: data)
        XCTAssertEqual(v.userName, "flat")
    }

    func testEncodeUsesEncodeAnnotationKey() throws {
        let fixture = EncodeKeyFixture(field: "value")
        let data = try JSONEncoder().encode(fixture)
        let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        XCTAssertEqual(obj?["serialized_label"] as? String, "value")
        XCTAssertNil(obj?["field"])
    }

    func testDecodeConvertsNumericJsonToStringViaConvertible() throws {
        let data = #"{"text": 42}"#.data(using: .utf8)!
        let v = try JSONDecoder().decode(ConvertibleStringFixture.self, from: data)
        XCTAssertEqual(v.text, "42")
    }

    func testAutoCodableEnum_unknownRawValueDecodesToLastCase() throws {
        let data = "\"UNKNOWN\"".data(using: .utf8)!
        let v = try JSONDecoder().decode(RawEnumFixture.self, from: data)
        XCTAssertEqual(v, .fallback)
    }

    func testRoundTripPreservesValuesWhenKeysMatchPropertyNames() throws {
        let original = SymmetricFixture(title: "bob", count: 7)
        let data = try JSONEncoder().encode(original)
        let copy = try JSONDecoder().decode(SymmetricFixture.self, from: data)
        XCTAssertEqual(copy.title, "bob")
        XCTAssertEqual(copy.count, 7)
    }
}
