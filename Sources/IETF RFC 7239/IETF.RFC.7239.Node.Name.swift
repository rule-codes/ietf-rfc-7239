public import IETF_RFC_3986
public import IETF_RFC_4291
public import IETF_RFC_791

extension IETF.RFC.`7239`.Node {

    @frozen public enum Name: Swift.Hashable, Swift.Sendable {

        case ipv4(IETF.RFC.`791`.IPv4.Address)

        case ipv6(IETF.RFC.`4291`.IPv6.Address)

        case unknown

        case obfuscated(IETF.RFC.`7239`.Obfuscated)
    }
}

extension IETF.RFC.`7239`.Node.Name {

    public init(_ text: Swift.String) throws(IETF.RFC.`7239`.Error) {
        if text.utf8.first == 0x5F {
            self = .obfuscated(try IETF.RFC.`7239`.Obfuscated(text))
            return
        }
        if text.lowercased() == "unknown" {
            self = .unknown
            return
        }
        let host: IETF.RFC.`3986`.URI.Host
        do throws(IETF.RFC.`3986`.URI.Host.Error) {
            host = try IETF.RFC.`3986`.URI.Host(text)
        } catch {
            throw .node(text)
        }
        switch host {
        case .ipv4(let address): self = .ipv4(address)
        case .ipv6(let address): self = .ipv6(address)
        case .ipvFuture, .registeredName: throw .node(text)
        }
    }
}

extension IETF.RFC.`7239`.Node.Name: Swift.CustomStringConvertible {
    public var description: Swift.String {
        switch self {
        case .ipv4(let address): Swift.String(IETF.RFC.`3986`.URI.Host.ipv4(address))
        case .ipv6(let address): Swift.String(IETF.RFC.`3986`.URI.Host.ipv6(address))
        case .unknown: "unknown"
        case .obfuscated(let name): name.description
        }
    }
}
