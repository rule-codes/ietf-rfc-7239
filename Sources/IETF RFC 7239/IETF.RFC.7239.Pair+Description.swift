internal import Byte
internal import IETF_RFC_9110

extension IETF.RFC.`7239`.Pair: Swift.CustomStringConvertible {
    public var description: Swift.String {
        let value = value
        let bare = !value.isEmpty && value.utf8.allSatisfy(IETF.RFC.`9110`.Token.isTchar)
        guard !bare else { return "\(name)=\(value)" }
        var quoted: [Byte] = []
        do throws(IETF.RFC.`9110`.QuotedString.Error) {
            try IETF.RFC.`9110`.QuotedString.coder.serialize(value, into: &quoted)
        } catch {
            preconditionFailure("an element holds no control character")
        }
        return "\(name)=\(Swift.String(decoding: quoted.map(\.bitPattern), as: Swift.UTF8.self))"
    }
}
