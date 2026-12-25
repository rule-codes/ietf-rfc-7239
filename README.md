# ietf-rfc-7239

RFC 7239: the HTTP Forwarded request field, read and written.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-7239", branch: "main")`
- `.product(name: "IETF RFC 7239", package: "ietf-rfc-7239")`

## Products

- `IETF RFC 7239` (library)

## Reading

`IETF.RFC.7239.Forwarded` reads every `Forwarded` line of a message as one list, at most 64 elements unless told otherwise. It follows the grammar of the document: no space stands around `=` or `;`. A parameter occurs once in an element. A node is an IPv4 address, an IPv6 address in brackets, `unknown` or a name that begins with `_`, each with an optional port.

The older `X-Forwarded-For`, `X-Forwarded-Host` and `X-Forwarded-Proto` fields are not part of the document and are not read here; they belong to the server that decides which proxies it trusts.

Which elements to believe is the caller's choice: anyone who sends a request can write this field.

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27
