internal import IETF_RFC_9110

extension IETF.RFC.`7239`.Element: Swift.CustomStringConvertible {
    public var description: Swift.String {
        pairs.map(\.description).joined(separator: ";")
    }
}
