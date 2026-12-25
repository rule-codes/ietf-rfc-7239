internal import Byte
internal import Cursor
internal import IETF_RFC_9110

extension IETF.RFC.`7239` {

    struct Reader {

        private var rest: Swift.ArraySlice<Byte>

        init(_ line: Swift.String) {
            rest = line.utf8.map { Byte(bitPattern: $0) }[...]
        }
    }
}

extension IETF.RFC.`7239`.Reader {

    mutating func next() throws(IETF.RFC.`7239`.Error) -> IETF.RFC.`7239`.Element? {
        while let byte = rest.first?.bitPattern, byte == 0x2C || byte == 0x20 || byte == 0x09 {
            rest.removeFirst()
        }
        guard !rest.isEmpty else { return nil }
        var pairs: [IETF.RFC.`7239`.Pair] = []
        while true {
            if let byte = rest.first?.bitPattern, IETF.RFC.`9110`.Token.isTchar(byte) {
                pairs.append(try pair())
            }
            guard rest.first?.bitPattern == 0x3B else { break }
            rest.removeFirst()
        }
        while let byte = rest.first?.bitPattern, byte == 0x20 || byte == 0x09 {
            rest.removeFirst()
        }
        guard rest.isEmpty || rest.first?.bitPattern == 0x2C else { throw .unexpected }
        return try IETF.RFC.`7239`.Element(pairs)
    }

    private mutating func pair() throws(IETF.RFC.`7239`.Error) -> IETF.RFC.`7239`.Pair {
        let name = IETF.RFC.`9110`.Token(unchecked: token())
        guard rest.first?.bitPattern == 0x3D else { throw .unexpected }
        rest.removeFirst()
        if rest.first?.bitPattern == 0x22 {
            return try IETF.RFC.`7239`.Pair(name: name, value: quoted())
        }
        let value = token()
        guard !value.isEmpty else { throw .unexpected }
        return try IETF.RFC.`7239`.Pair(name: name, value: value)
    }

    private mutating func quoted() throws(IETF.RFC.`7239`.Error) -> Swift.String {
        do throws(IETF.RFC.`9110`.QuotedString.Error) {
            return try IETF.RFC.`9110`.QuotedString.coder.parse(&rest)
        } catch {
            throw .unterminated
        }
    }

    private mutating func token() -> Swift.String {
        let read = rest.prefix { IETF.RFC.`9110`.Token.isTchar($0.bitPattern) }
        rest.removeFirst(read.count)
        return Swift.String(decoding: read.map(\.bitPattern), as: Swift.UTF8.self)
    }
}
