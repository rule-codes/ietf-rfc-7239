extension IETF.RFC.`7239` {

    // UNFROZEN: errors gain cases as the reader grows.
    public enum Error: Swift.Error, Hashable, Sendable {

        case unexpected

        case unterminated

        case repeated(Swift.String)

        case reserved(Swift.String)

        case value(Swift.String)

        case node(Swift.String)

        case port(Swift.String)

        case host(Swift.String)

        case scheme(Swift.String)

        case limit(Swift.String)
    }
}
