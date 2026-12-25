import Cardinal
import IETF_RFC_3986
import IETF_RFC_4291
import IETF_RFC_7239
import IETF_RFC_791
import IETF_RFC_9110
import Testing

private typealias Forwarded = IETF.RFC.`7239`.Forwarded
private typealias Node = IETF.RFC.`7239`.Node
private typealias Failure = IETF.RFC.`7239`.Error

@Suite
struct `IETF.RFC.7239.Forwarded Tests` {
    private static func read(_ line: String) throws -> Forwarded {
        try Forwarded(lines: [line])
    }

    @Test
    func `section 4, an obfuscated node in a quoted string`() throws {
        let forwarded = try Self.read(#"for="_gazonk""#)
        let obfuscated = try IETF.RFC.`7239`.Obfuscated("_gazonk")
        #expect(forwarded.elements.map(\.for) == [Node(name: .obfuscated(obfuscated))])
        #expect(forwarded.description == "for=_gazonk")
    }

    @Test
    func `section 4, names are matched without case and an IPv6 address has a port`() throws {
        let forwarded = try Self.read(#"For="[2001:db8:cafe::17]:4711""#)
        let address = try #require(try IETF.RFC.`3986`.URI.Host("[2001:db8:cafe::17]").ipv6Address)
        #expect(forwarded.elements.first?.for == Node(name: .ipv6(address), port: .number(4711)))
        #expect(forwarded.description == #"for="[2001:db8:cafe::17]:4711""#)
    }

    @Test
    func `section 4, several parameters keep their order`() throws {
        let line = "for=192.0.2.60;proto=http;by=203.0.113.43"
        let element = try #require(try Self.read(line).elements.first)
        #expect(element.pairs.map(\.name) == ["for", "proto", "by"])
        #expect(element.proto == (try IETF.RFC.`3986`.URI.Scheme("http")))
        #expect(element.by?.description == "203.0.113.43")
        #expect(try Self.read(line).description == line)
    }

    @Test
    func `section 4 and 7.4, several elements`() throws {
        #expect(try Self.read("for=192.0.2.43, for=198.51.100.17").elements.count == 2)
        let converted = #"for=192.0.2.43, for="[2001:db8:cafe::17]""#
        #expect(try Self.read(converted).description == converted)
    }

    @Test(arguments: [#""192.0.2.43:47011""#, #""[2001:db8:cafe::17]:47011""#])
    func `section 6, a node with a port is quoted`(_ value: String) throws {
        #expect(try Self.read("for=\(value)").description == "for=\(value)")
    }

    @Test
    func `section 6, unknown and obfuscated nodes and ports`() throws {
        let line = #"for=_hidden, for=_SEVKISEK, by=unknown, for="unknown:_p.1-x""#
        #expect(try Self.read(line).description == line)
    }

    @Test
    func `section 7.1, field lines are one list however they are split`() throws {
        let whole = try Self.read(#"for=192.0.2.43,for="[2001:db8:cafe::17]",for=unknown"#)
        let spaced = try Self.read(#"for=192.0.2.43, for="[2001:db8:cafe::17]", for=unknown"#)
        let split = try Forwarded(lines: ["for=192.0.2.43", #"for="[2001:db8:cafe::17]", for=unknown"#])
        #expect(whole == spaced)
        #expect(whole == split)
    }

    @Test
    func `section 7.5, the chain of two proxies`() throws {
        let headers = IETF.RFC.`9110`.Message.Headers([
            .init(name: Forwarded.fieldName, value: .init(unchecked: "for=192.0.2.43")),
            .init(
                name: Forwarded.fieldName,
                value: .init(unchecked: "for=198.51.100.17;by=203.0.113.60;proto=http;host=example.com")
            ),
        ])
        let forwarded = try Forwarded(headers: headers)
        #expect(forwarded.elements.count == 2)
        #expect(forwarded.elements.last?.host == (try IETF.RFC.`9110`.Host("example.com")))
        #expect(forwarded.fieldValue.text.hasPrefix("for=192.0.2.43, for=198.51.100.17;by=203.0.113.60"))
    }

    @Test
    func `extension parameters are kept in order and written quoted when they are no token`() throws {
        let line = #"secret="a b \"c\"";x=y"#
        let element = try #require(try Self.read(line).elements.first)
        #expect(element.pairs.map(\.value) == [#"a b "c""#, "y"])
        #expect(try Self.read(line).description == line)
    }

    @Test
    func `empty list members are ignored`() throws {
        #expect(try Self.read(" , for=unknown ,, ").elements.count == 1)
        #expect(try Self.read("").elements.isEmpty)
    }

    @Test(arguments: [
        ("for=unknown;For=unknown", Failure.repeated("for")),
        ("for = unknown", .unexpected),
        ("for=unknown by=unknown", .unexpected),
        ("for=", .unexpected),
        (#"for="unknown"#, .unterminated),
        ("for=2001:db8::1", .node("2001")),
        (#"for="2001:db8::1""#, .node("2001")),
        (#"for="192.0.2.1:http""#, .port("http")),
        ("for=example.com", .node("example.com")),
        ("for=_", .node("_")),
        (#"for="192.0.2.1:65536""#, .port("65536")),
        (#"host="a b""#, .host("a b")),
        ("proto=1http", .scheme("1http")),
    ])
    func `a malformed value is refused with its cause`(_ line: String, _ failure: IETF.RFC.`7239`.Error) {
        #expect(throws: failure) { try Self.read(line) }
    }

    @Test
    func `the number of elements is limited`() throws {
        let line = Array(repeating: "for=unknown", count: 65).joined(separator: ",")
        #expect(throws: Failure.limit(line)) { try Self.read(line) }
        #expect(try Forwarded(lines: [line], limit: 65).elements.count == 65)
    }

    @Test
    func `an element built by hand refuses a reserved extension name and a control character`() throws {
        let name = try IETF.RFC.`9110`.Token("For")
        #expect(throws: Failure.reserved("For")) { try IETF.RFC.`7239`.Element([.extension(name: name, value: "x")]) }
        let other = try IETF.RFC.`9110`.Token("x")
        #expect(throws: Failure.value("a\nb")) { try IETF.RFC.`7239`.Element([.extension(name: other, value: "a\nb")]) }
    }
}
