public import IETF_RFC_3986
public import IETF_RFC_9110

extension IETF.RFC.`7239` {

    @frozen public struct Element: Swift.Hashable, Swift.Sendable {

        public let pairs: [Pair]

        public init(_ pairs: [Pair] = []) throws(IETF.RFC.`7239`.Error) {
            var seen: Swift.Set<Swift.String> = []
            for pair in pairs {
                if case .extension(let name, let value) = pair {
                    guard !["for", "by", "host", "proto"].contains(name.description.lowercased()) else {
                        throw .reserved(name.description)
                    }
                    guard value.utf8.allSatisfy({ $0 == 0x09 || ($0 >= 0x20 && $0 != 0x7F) }) else {
                        throw .value(value)
                    }
                }
                guard seen.insert(pair.name.lowercased()).inserted else { throw .repeated(pair.name) }
            }
            self.pairs = pairs
        }
    }
}

extension IETF.RFC.`7239`.Element {

    public var `for`: IETF.RFC.`7239`.Node? {
        for case .for(let node) in pairs { return node }
        return nil
    }

    public var by: IETF.RFC.`7239`.Node? {
        for case .by(let node) in pairs { return node }
        return nil
    }

    public var host: IETF.RFC.`9110`.Host? {
        for case .host(let host) in pairs { return host }
        return nil
    }

    public var proto: IETF.RFC.`3986`.URI.Scheme? {
        for case .proto(let scheme) in pairs { return scheme }
        return nil
    }
}
