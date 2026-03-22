import AutoCodable
import XCTest

private struct MultiKeyDecodable: Decodable {
    let value: String

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        value = try container.decode(String.self, keys: ["primary", "secondary"])
    }
}

final class KeyedContainerExtensionTests: XCTestCase {
    func testDecodeTriesKeysInOrder_firstKeyWins() throws {
        let data = #"{"primary": "a", "secondary": "b"}"#.data(using: .utf8)!
        let v = try JSONDecoder().decode(MultiKeyDecodable.self, from: data)
        XCTAssertEqual(v.value, "a")
    }

    func testDecodeFallsBackToSecondKey() throws {
        let data = #"{"secondary": "from_second"}"#.data(using: .utf8)!
        let v = try JSONDecoder().decode(MultiKeyDecodable.self, from: data)
        XCTAssertEqual(v.value, "from_second")
    }

    func testDecodeMissingKeysThrowsAutoCodableError() {
        let data = "{}".data(using: .utf8)!
        XCTAssertThrowsError(try JSONDecoder().decode(MultiKeyDecodable.self, from: data)) {
            error in
            XCTAssertTrue(
                error is AutoCodableError, "expected AutoCodableError, got \(type(of: error))")
        }
    }
}
