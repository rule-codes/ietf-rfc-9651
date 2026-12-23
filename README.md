# ietf-rfc-9651

RFC 9651: Structured Field Values for HTTP.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-9651", branch: "main")`
- `.product(name: "IETF RFC 9651", package: "ietf-rfc-9651")`

## Products

- `IETF RFC 9651` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Notice

This package implements RFC 9651, which obsoletes RFC 8941. The date and the display string are new in RFC 9651: `BareItem.edition` names the edition a value came with, and parsing with ``edition: .`8941` `` refuses both, as a field defined by RFC 8941 requires.

The files in `Tests/IETF RFC 9651 Tests/Fixtures` are the shared test suite of the IETF HTTP working group, unchanged, from [httpwg/structured-field-tests](https://github.com/httpwg/structured-field-tests) at commit `d2631437ac370a3a231be9f1d71aa8bfbf91a007`. They are under the BSD 3-clause licence in `LICENSE.md` beside them. Copyright © 2018- IETF Trust and the persons identified as authors of the code.
