# ietf-rfc-7239

RFC 7239: the HTTP Forwarded request field, read and written.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-7239", branch: "main")`
- `.product(name: "IETF RFC 7239", package: "ietf-rfc-7239")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 7239` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_7239

- `IETF.RFC.7239` (enum)
- `IETF.RFC.7239.Element` (struct)
- `IETF.RFC.7239.Error` (enum)
- `IETF.RFC.7239.Forwarded` (struct)
- `IETF.RFC.7239.Node` (struct)
- `IETF.RFC.7239.Node.Name` (enum)
- `IETF.RFC.7239.Node.Port` (enum)
- `IETF.RFC.7239.Obfuscated` (struct)
- `IETF.RFC.7239.Pair` (enum)

## Left out

- The older `X-Forwarded-For`, `X-Forwarded-Host` and `X-Forwarded-Proto` fields: they are not part of the document. They belong to the server that decides which proxies it trusts.
- A judgement of which elements to believe: that is the caller's choice, since anyone who sends a request can write this field.
- A tolerance for space around `=` or `;`: the grammar of the document has none.
