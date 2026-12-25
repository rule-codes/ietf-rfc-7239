internal import Byte
public import IETF_RFC_3986

extension IETF.RFC.`7239`.Node {

    @frozen public enum Port: Swift.Hashable, Swift.Sendable {

        case number(IETF.RFC.`3986`.URI.Port)

        case obfuscated(IETF.RFC.`7239`.Obfuscated)
    }
}

extension IETF.RFC.`7239`.Node.Port {

    public init(_ text: Swift.String) throws(IETF.RFC.`7239`.Error) {
        if text.utf8.first == 0x5F {
            do throws(IETF.RFC.`7239`.Error) {
                self = .obfuscated(try IETF.RFC.`7239`.Obfuscated(text))
                return
            } catch {
                throw .port(text)
            }
        }
        guard text.utf8.count <= 5 else { throw .port(text) }
        do throws(IETF.RFC.`3986`.URI.Port.Error) {
            self = .number(try IETF.RFC.`3986`.URI.Port(ascii: text.utf8.map { Byte(bitPattern: $0) }))
        } catch {
            throw .port(text)
        }
    }
}

extension IETF.RFC.`7239`.Node.Port: Swift.CustomStringConvertible {
    public var description: Swift.String {
        switch self {
        case .number(let port): port.description
        case .obfuscated(let port): port.description
        }
    }
}
