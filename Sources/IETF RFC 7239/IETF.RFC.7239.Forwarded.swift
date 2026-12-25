public import Cardinal
public import IETF_RFC_9110

extension IETF.RFC.`7239` {

    @frozen public struct Forwarded: Swift.Hashable, Swift.Sendable {

        public var elements: [Element]

        public init(elements: [Element] = []) {
            self.elements = elements
        }
    }
}

extension IETF.RFC.`7239`.Forwarded {

    public static var fieldName: IETF.RFC.`9110`.Field.Name { .init(unchecked: "Forwarded") }

    public static var limit: Cardinal { 64 }

    public init(
        lines: some Swift.Sequence<Swift.String>,
        limit: Cardinal = Self.limit
    ) throws(IETF.RFC.`7239`.Error) {
        var elements: [IETF.RFC.`7239`.Element] = []
        for line in lines {
            var reader = IETF.RFC.`7239`.Reader(line)
            while let element = try reader.next() {
                guard Cardinal(Swift.UInt(elements.count)) < limit else { throw .limit(line) }
                elements.append(element)
            }
        }
        self.init(elements: elements)
    }

    public init(
        headers: IETF.RFC.`9110`.Message.Headers,
        limit: Cardinal = Self.limit
    ) throws(IETF.RFC.`7239`.Error) {
        try self.init(lines: headers[Self.fieldName].map(\.text), limit: limit)
    }
}
