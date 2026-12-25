extension IETF.RFC.`7239` {

    @frozen public struct Obfuscated: Swift.Hashable, Swift.Sendable {

        public let rawValue: Swift.String

        public init(_ rawValue: Swift.String) throws(IETF.RFC.`7239`.Error) {
            let rest = rawValue.utf8.dropFirst()
            guard rawValue.utf8.first == 0x5F, !rest.isEmpty, rest.allSatisfy(Self.allows) else {
                throw .node(rawValue)
            }
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`7239`.Obfuscated {

    private static func allows(_ byte: Swift.UInt8) -> Swift.Bool {
        switch byte {
        case 0x30...0x39, 0x41...0x5A, 0x61...0x7A, 0x2E, 0x5F, 0x2D: true
        default: false
        }
    }
}

extension IETF.RFC.`7239`.Obfuscated: Swift.CustomStringConvertible {
    public var description: Swift.String { rawValue }
}
