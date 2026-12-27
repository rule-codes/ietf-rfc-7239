import IETF_RFC_7239
import Testing

private typealias Failure = IETF.RFC.`7239`.Error
private typealias Node = IETF.RFC.`7239`.Node
private typealias Obfuscated = IETF.RFC.`7239`.Obfuscated

@Suite
struct `IETF.RFC.7239.Node Tests` {
    @Test(arguments: [
        ("[::1", Failure.node("[::1")),
        ("[::1]x", .node("[::1]x")),
        ("[::g]", .node("[::g]")),
        ("[v1.a]", .node("[v1.a]")),
        ("a b", .node("a b")),
        ("", .node("")),
        ("_a b", .node("_a b")),
        ("unknown:", .port("")),
        ("unknown:_", .port("_")),
        ("unknown:000080", .port("000080")),
    ])
    func `a malformed node is refused with its cause`(_ text: String, _ failure: IETF.RFC.`7239`.Error) {
        #expect(throws: failure) { try Node(text) }
    }

    @Test(arguments: ["192.0.2.1", "[::1]", "[::1]:80", "unknown:65535", "_a:_b"])
    func `a node is written as it was read`(_ text: String) throws {
        #expect(try Node(text).description == text)
    }

    @Test
    func `an obfuscated identifier holds letters, digits, dot, underscore and hyphen`() throws {
        let allowed = Set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-".utf8)
        for byte in UInt8.min...0x7F {
            let text = "_" + String(decoding: [byte], as: UTF8.self)
            if allowed.contains(byte) {
                #expect(try Obfuscated(text).description == text)
            } else {
                #expect(throws: Failure.node(text)) { try Obfuscated(text) }
            }
        }
        #expect(throws: Failure.node("a_")) { try Obfuscated("a_") }
    }
}
