# json

Use this package when you read or write JSON text in Swift and want typed errors and strict RFC 8259 parsing.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/json", branch: "main")`
- `.product(name: "JSON", package: "json")`
- `.product(name: "JSON Standard Library Integration", package: "json")`
- `.product(name: "JSON Macros", package: "json")`
- `.product(name: "JSON Foundation Integration", package: "json")`
- `.product(name: "JSON IETF RFC 3339", package: "json")`
- `.product(name: "JSON IETF RFC 3986", package: "json")`
- `.product(name: "JSON IETF RFC 6838", package: "json")`
- `.product(name: "JSON IETF RFC 2183", package: "json")`
- `.product(name: "JSON IETF RFC 4648", package: "json")`
- `.product(name: "JSON IETF RFC 5322", package: "json")`
- `.product(name: "JSON IETF RFC 5646", package: "json")`
- `.product(name: "JSON ISO 639", package: "json")`
- `.product(name: "JSON ISO 9945", package: "json")`
- `.product(name: "JSON Microsoft Windows 32", package: "json")`
- `.product(name: "JSON ISO 3166", package: "json")`
- `.product(name: "JSON ISO 8601", package: "json")`
- `.product(name: "JSON ISO 4217", package: "json")`
- `.product(name: "JSON Slug", package: "json")`
- `.product(name: "JSON CommonMark", package: "json")`
- `.product(name: "JSON Tagged", package: "json")`
- `.product(name: "JSON Time", package: "json")`
- `.product(name: "JSON Text", package: "json")`
- `.product(name: "JSON Version", package: "json")`
- `.product(name: "JSON Domain", package: "json")`
- `.product(name: "JSON Operation", package: "json")`
- `.product(name: "JSON Decimal", package: "json")`
- `.product(name: "JSON IETF RFC 4291", package: "json")`
- `.product(name: "JSON IETF RFC 6570", package: "json")`
- `.product(name: "JSON IETF RFC 791", package: "json")`
- `.product(name: "JSON IETF RFC 9562", package: "json")`

## Products

- `JSON` (library)
- `JSON Standard Library Integration` (library)
- `JSON Macros` (library)
- `JSON Foundation Integration` (library)
- `JSON IETF RFC 3339` (library)
- `JSON IETF RFC 3986` (library)
- `JSON IETF RFC 6838` (library)
- `JSON IETF RFC 2183` (library)
- `JSON IETF RFC 4648` (library)
- `JSON IETF RFC 5322` (library)
- `JSON IETF RFC 5646` (library)
- `JSON ISO 639` (library)
- `JSON ISO 9945` (library)
- `JSON Microsoft Windows 32` (library)
- `JSON ISO 3166` (library)
- `JSON ISO 8601` (library)
- `JSON ISO 4217` (library)
- `JSON Slug` (library)
- `JSON CommonMark` (library)
- `JSON Tagged` (library)
- `JSON Time` (library)
- `JSON Text` (library)
- `JSON Version` (library)
- `JSON Domain` (library)
- `JSON Operation` (library)
- `JSON Decimal` (library)
- `JSON IETF RFC 4291` (library)
- `JSON IETF RFC 6570` (library)
- `JSON IETF RFC 791` (library)
- `JSON IETF RFC 9562` (library)

## Traits

- `IETF_RFC_2183`
- `IETF_RFC_6838`
- `IETF_RFC_3339`
- `IETF_RFC_3986`
- `IETF_RFC_4648`
- `IETF_RFC_5322`
- `IETF_RFC_5646`
- `ISO_639`
- `ISO_3166`
- `ISO_4217`
- `ISO_8601`
- `ISO_9945`
- `Microsoft_Windows_32`
- `Foundation`
- `Macros`
- `Operation`
- `Slug`
- `CommonMark`
- `Tagged`
- `Time`
- `Text`
- `Version`
- `Domain`
- `Decimal`
- `IETF_RFC_4291`
- `IETF_RFC_6570`
- `IETF_RFC_791`
- `IETF_RFC_9562`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### JSON

- `JSON` (struct)
- `JSON.Array` (struct)
- `JSON.Array.Buffer` (typealias)
- `JSON.Array.Failure` (typealias)
- `JSON.Array.Input` (typealias)
- `JSON.Array.Output` (typealias)
- `JSON.Bool` (struct)
- `JSON.Bool.Buffer` (typealias)
- `JSON.Bool.Failure` (typealias)
- `JSON.Bool.Input` (typealias)
- `JSON.Bool.Output` (typealias)
- `JSON.Choice` (struct)
- `JSON.Choice.Buffer` (typealias)
- `JSON.Choice.Failure` (typealias)
- `JSON.Choice.Input` (typealias)
- `JSON.Choice.Output` (typealias)
- `JSON.Coded` (protocol)
- `JSON.Coder` (struct)
- `JSON.Coder.Buffer` (typealias)
- `JSON.Coder.Failure` (typealias)
- `JSON.Coder.Input` (typealias)
- `JSON.Coder.Output` (typealias)
- `JSON.Coding` (protocol)
- `JSON.Count` (struct)
- `JSON.Count.Buffer` (typealias)
- `JSON.Count.Failure` (typealias)
- `JSON.Count.Input` (typealias)
- `JSON.Count.Output` (typealias)
- `JSON.Decode` (enum)
- `JSON.Dictionary` (struct)
- `JSON.Dictionary.Buffer` (typealias)
- `JSON.Dictionary.Failure` (typealias)
- `JSON.Dictionary.Input` (typealias)
- `JSON.Dictionary.Output` (typealias)
- `JSON.Encode` (enum)
- `JSON.Error` (enum)
- `JSON.Error.Located` (struct)
- `JSON.Layout` (enum)
- `JSON.Located` (struct)
- `JSON.Member` (struct)
- `JSON.ND` (enum)
- `JSON.Number` (struct)
- `JSON.Number.Buffer` (typealias)
- `JSON.Number.Failure` (typealias)
- `JSON.Number.Input` (typealias)
- `JSON.Number.Output` (typealias)
- `JSON.Numeric` (protocol)
- `JSON.Object` (struct)
- `JSON.Object.Buffer` (typealias)
- `JSON.Object.Failure` (typealias)
- `JSON.Object.Input` (typealias)
- `JSON.Object.Output` (typealias)
- `JSON.Optional` (struct)
- `JSON.Optional.Buffer` (typealias)
- `JSON.Optional.Failure` (typealias)
- `JSON.Optional.Input` (typealias)
- `JSON.Optional.Output` (typealias)
- `JSON.Order` (enum)
- `JSON.Parse` (struct)
- `JSON.Path` (struct)
- `JSON.Path.Step` (enum)
- `JSON.Prepared` (struct)
- `JSON.Raw` (struct)
- `JSON.Raw.Buffer` (typealias)
- `JSON.Raw.Failure` (typealias)
- `JSON.Raw.Input` (typealias)
- `JSON.Raw.Output` (typealias)
- `JSON.Set` (struct)
- `JSON.Set.Buffer` (typealias)
- `JSON.Set.Failure` (typealias)
- `JSON.Set.Input` (typealias)
- `JSON.Set.Output` (typealias)
- `JSON.Shape` (enum)
- `JSON.Shape.Member` (struct)
- `JSON.Span` (enum)
- `JSON.Span.Stream` (struct)
- `JSON.Span.Stream.Token` (typealias)
- `JSON.String` (struct)
- `JSON.String.Buffer` (typealias)
- `JSON.String.Failure` (typealias)
- `JSON.String.Input` (typealias)
- `JSON.String.Output` (typealias)
- `JSON.Tree` (struct)
- `JSON.Tree.Buffer` (typealias)
- `JSON.Tree.Failure` (typealias)
- `JSON.Tree.Input` (typealias)
- `JSON.Tree.Output` (typealias)

### JSON_Foundation_Integration

- `JSON.Foundation` (enum)
- `JSON.Foundation.Coder` (struct)
- `JSON.Foundation.Coder.Buffer` (typealias)
- `JSON.Foundation.Coder.Failure` (typealias)
- `JSON.Foundation.Coder.Input` (typealias)
- `JSON.Foundation.Coder.Output` (typealias)
- `JSON.Foundation.decode(_:from:)` (static method)
- `JSON.Foundation.encode(_:)` (static method)
- `JSON.Foundation.Error` (enum)

### JSON_Macros

- `Coded(keys:nulls:)` (macro)

### JSON_Macros_Implementation

- `Macro` (enum)

### JSON_Operation

- `JSON.Service` (enum)
- `JSON.Service.Outcome` (enum)
- `JSON.Service.Returning` (protocol)
