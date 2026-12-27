import IETF_RFC_3986
import IETF_RFC_7239
import IETF_RFC_9110
import Testing

private typealias Element = IETF.RFC.`7239`.Element
private typealias Failure = IETF.RFC.`7239`.Error
private typealias Forwarded = IETF.RFC.`7239`.Forwarded
private typealias Pair = IETF.RFC.`7239`.Pair

@Suite
struct `IETF.RFC.7239.Element Tests` {
    private static func pair(_ value: String) throws -> Pair {
        try .extension(name: IETF.RFC.`9110`.Token("x"), value: value)
    }

    @Test
    func `an element gives nil for each parameter it does not hold`() throws {
        let element = try Element()
        #expect(element.for == nil)
        #expect(element.by == nil)
        #expect(element.host == nil)
        #expect(element.proto == nil)
        #expect(element.description.isEmpty)
    }

    @Test(arguments: ["a\tb", "a b", "~", "é", ""])
    func `an extension value a quoted string can carry is accepted and read back`(_ value: String) throws {
        let element = try Element([Self.pair(value)])
        #expect(try Forwarded(lines: [element.description]).elements == [element])
    }

    @Test(arguments: ["a\u{0}", "a\u{8}", "a\u{A}b", "a\u{1F}", "a\u{7F}"])
    func `a control character is refused in an extension value and in a host name`(_ value: String) throws {
        #expect(throws: Failure.value(value)) { try Element([Self.pair(value)]) }
        let host = IETF.RFC.`9110`.Host(host: .registeredName(value))
        #expect(throws: Failure.host(value)) { try Element([.host(host)]) }
    }

    @Test
    func `a pair no element accepts still has a description`() throws {
        #expect(try Self.pair("a\nb").description == "x=a\nb")
    }

    @Test
    func `a host is written with its port`() throws {
        let line = #"host="example.com:8080""#
        let element = try Element([.host(IETF.RFC.`9110`.Host("example.com:8080"))])
        #expect(element.description == line)
        #expect(try Forwarded(lines: [line]).elements == [element])
        #expect(try Element([.host(IETF.RFC.`9110`.Host("example.com"))]).description == "host=example.com")
    }

    @Test
    func `spaces and tabs around an element are skipped`() throws {
        let forwarded = try Forwarded(lines: ["\t for=unknown \t,\tfor=_a\t"])
        #expect(forwarded.description == "for=unknown, for=_a")
    }

    @Test
    func `empty pairs between semicolons are skipped`() throws {
        #expect(try Forwarded(lines: [";for=unknown;;proto=http;"]).description == "for=unknown;proto=http")
    }
}
