# ietf-rfc-9651

RFC 9651: Structured Field Values for HTTP.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-9651", branch: "main")`
- `.product(name: "IETF RFC 9651", package: "ietf-rfc-9651")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 9651` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_9651

- `IETF.RFC.9651` (enum)
- `IETF.RFC.9651.BareItem` (enum)
- `IETF.RFC.9651.Date` (struct)
- `IETF.RFC.9651.Decimal` (struct)
- `IETF.RFC.9651.Dictionary` (typealias)
- `IETF.RFC.9651.Edition` (enum)
- `IETF.RFC.9651.Error` (enum)
- `IETF.RFC.9651.InnerList` (struct)
- `IETF.RFC.9651.Integer` (struct)
- `IETF.RFC.9651.Item` (struct)
- `IETF.RFC.9651.Key` (struct)
- `IETF.RFC.9651.List` (struct)
- `IETF.RFC.9651.Member` (enum)
- `IETF.RFC.9651.OrderedMap` (struct)
- `IETF.RFC.9651.Parameters` (typealias)
- `IETF.RFC.9651.Scanner` (struct)
- `IETF.RFC.9651.String` (struct)
- `IETF.RFC.9651.Token` (struct)

## Notice

This package implements RFC 9651, which obsoletes RFC 8941. The date and the display string are new in RFC 9651: `BareItem.edition` names the edition a value came with, and parsing with ``edition: .`8941` `` refuses both, as a field defined by RFC 8941 requires.

`IETF.RFC.9651 Tests.Parsing.swift` and `IETF.RFC.9651 Tests.Serialisation.swift` in `Tests/IETF RFC 9651 Tests` hold the shared test suite of the IETF HTTP working group, every case with its content unchanged and one case per line, from [httpwg/structured-field-tests](https://github.com/httpwg/structured-field-tests) at commit `d2631437ac370a3a231be9f1d71aa8bfbf91a007`.

Those parts are under the BSD 3-clause licence:

```
Copyright (c) 2018- IETF Trust and the persons identified as authors of the code. All rights
reserved.

Redistribution and use in source and binary forms, with or without modification, are permitted
provided that the following conditions are met:

* Redistributions of source code must retain the above copyright notice, this list of conditions
  and the following disclaimer.

* Redistributions in binary form must reproduce the above copyright notice, this list of conditions
  and the following disclaimer in the documentation and/or other materials provided with the
  distribution.

* Neither the name of Internet Society, IETF or IETF Trust, nor the names of specific contributors,
  may be used to endorse or promote products derived from this software without specific prior
  written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY EXPRESS OR
IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND
FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR
CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER
IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT
OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```
