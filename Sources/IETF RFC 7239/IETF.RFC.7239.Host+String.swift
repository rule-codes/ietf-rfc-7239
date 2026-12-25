internal import Byte
internal import IETF_RFC_3986

extension Swift.String {
    init(_ host: IETF.RFC.`3986`.URI.Host) {
        var bytes: [Byte] = []
        IETF.RFC.`3986`.URI.Host.serialize(host, into: &bytes)
        self.init(decoding: bytes.map(\.bitPattern), as: Swift.UTF8.self)
    }
}
