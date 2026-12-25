internal import Byte
internal import IETF_RFC_9110

extension IETF.RFC.`7239`.Forwarded: Swift.CustomStringConvertible {
    public var description: Swift.String {
        elements.map(\.description).joined(separator: ", ")
    }
}

extension IETF.RFC.`7239`.Forwarded {

    public var fieldValue: IETF.RFC.`9110`.Field.Value { .init(unchecked: description) }
}
