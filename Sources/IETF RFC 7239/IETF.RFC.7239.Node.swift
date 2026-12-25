extension IETF.RFC.`7239` {

    @frozen public struct Node: Swift.Hashable, Swift.Sendable {

        public let name: Name

        public let port: Port?

        public init(name: Name, port: Port? = nil) {
            self.name = name
            self.port = port
        }
    }
}

extension IETF.RFC.`7239`.Node {

    public init(_ text: Swift.String) throws(IETF.RFC.`7239`.Error) {
        let name: Swift.Substring
        let port: Swift.Substring?
        if text.utf8.first == 0x5B {
            guard let close = text.firstIndex(of: "]") else { throw .node(text) }
            name = text[...close]
            let rest = text[text.index(after: close)...]
            guard rest.isEmpty || rest.first == ":" else { throw .node(text) }
            port = rest.isEmpty ? nil : rest.dropFirst()
        } else if let colon = text.firstIndex(of: ":") {
            name = text[..<colon]
            port = text[text.index(after: colon)...]
        } else {
            name = text[...]
            port = nil
        }
        self.init(
            name: try Name(Swift.String(name)),
            port: try port.map { value throws(IETF.RFC.`7239`.Error) -> Port in try Port(Swift.String(value)) }
        )
    }
}

extension IETF.RFC.`7239`.Node: Swift.CustomStringConvertible {
    public var description: Swift.String {
        guard let port else { return name.description }
        return "\(name):\(port)"
    }
}
