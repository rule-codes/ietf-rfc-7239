public import IETF_RFC_3986
public import IETF_RFC_9110

extension IETF.RFC.`7239` {

    @frozen public enum Pair: Swift.Hashable, Swift.Sendable {

        case `for`(Node)

        case by(Node)

        case host(IETF.RFC.`9110`.Host)

        case proto(IETF.RFC.`3986`.URI.Scheme)

        case `extension`(name: IETF.RFC.`9110`.Token, value: Swift.String)
    }
}

extension IETF.RFC.`7239`.Pair {

    public init(name: IETF.RFC.`9110`.Token, value: Swift.String) throws(IETF.RFC.`7239`.Error) {
        switch name.description.lowercased() {
        case "for": self = .for(try IETF.RFC.`7239`.Node(value))
        case "by": self = .by(try IETF.RFC.`7239`.Node(value))

        case "host":
            do throws(IETF.RFC.`9110`.Host.Error) {
                self = .host(try IETF.RFC.`9110`.Host(value))
            } catch {
                throw .host(value)
            }

        case "proto":
            do throws(IETF.RFC.`3986`.URI.Scheme.Error) {
                self = .proto(try IETF.RFC.`3986`.URI.Scheme(value))
            } catch {
                throw .scheme(value)
            }

        default:
            self = .extension(name: name, value: value)
        }
    }

    public var name: Swift.String {
        switch self {
        case .for: "for"
        case .by: "by"
        case .host: "host"
        case .proto: "proto"
        case .extension(let name, _): name.description
        }
    }

    public var value: Swift.String {
        switch self {
        case .for(let node), .by(let node): node.description
        case .host(let host): Swift.String(host.host) + (host.port.map { ":\($0.value)" } ?? "")
        case .proto(let scheme): Swift.String(describing: scheme)
        case .extension(_, let value): value
        }
    }
}
