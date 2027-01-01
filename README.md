# json

Use this package when you read or write JSON text in Swift and want typed errors and strict RFC 8259 parsing.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/json", branch: "main")`
- `.product(name: "JSON", package: "json")`
- `.product(name: "JSON Standard Library Integration", package: "json")`
- `.product(name: "JSON Macros", package: "json")`, which needs `traits: ["Macros"]` on the `.package` line
- `.product(name: "JSON Foundation Integration", package: "json")`
- `.product(name: "JSON IETF RFC 3339", package: "json")`, which needs `traits: ["IETF_RFC_3339"]` on the `.package` line
- `.product(name: "JSON IETF RFC 3986", package: "json")`, which needs `traits: ["IETF_RFC_3986"]` on the `.package` line
- `.product(name: "JSON IETF RFC 6838", package: "json")`, which needs `traits: ["IETF_RFC_6838"]` on the `.package` line
- `.product(name: "JSON IETF RFC 2183", package: "json")`, which needs `traits: ["IETF_RFC_2183"]` on the `.package` line
- `.product(name: "JSON IETF RFC 4648", package: "json")`, which needs `traits: ["IETF_RFC_4648"]` on the `.package` line
- `.product(name: "JSON IETF RFC 5322", package: "json")`, which needs `traits: ["IETF_RFC_5322"]` on the `.package` line
- `.product(name: "JSON IETF RFC 5646", package: "json")`, which needs `traits: ["IETF_RFC_5646"]` on the `.package` line
- `.product(name: "JSON ISO 639", package: "json")`, which needs `traits: ["ISO_639"]` on the `.package` line
- `.product(name: "JSON ISO 9945", package: "json")`, which needs `traits: ["ISO_9945"]` on the `.package` line
- `.product(name: "JSON Microsoft Windows 32", package: "json")`, which needs `traits: ["Microsoft_Windows_32"]` on the `.package` line
- `.product(name: "JSON ISO 3166", package: "json")`, which needs `traits: ["ISO_3166"]` on the `.package` line
- `.product(name: "JSON ISO 8601", package: "json")`, which needs `traits: ["ISO_8601"]` on the `.package` line
- `.product(name: "JSON ISO 4217", package: "json")`, which needs `traits: ["ISO_4217"]` on the `.package` line
- `.product(name: "JSON Slug", package: "json")`, which needs `traits: ["Slug"]` on the `.package` line
- `.product(name: "JSON CommonMark", package: "json")`, which needs `traits: ["CommonMark"]` on the `.package` line
- `.product(name: "JSON Tagged", package: "json")`, which needs `traits: ["Tagged"]` on the `.package` line
- `.product(name: "JSON Time", package: "json")`, which needs `traits: ["Time"]` on the `.package` line
- `.product(name: "JSON Text", package: "json")`, which needs `traits: ["Text"]` on the `.package` line
- `.product(name: "JSON Version", package: "json")`, which needs `traits: ["Version"]` on the `.package` line
- `.product(name: "JSON Domain", package: "json")`, which needs `traits: ["Domain"]` on the `.package` line
- `.product(name: "JSON Operation", package: "json")`, which needs `traits: ["Operation"]` on the `.package` line
- `.product(name: "JSON Decimal", package: "json")`, which needs `traits: ["Decimal"]` on the `.package` line
- `.product(name: "JSON IETF RFC 4291", package: "json")`, which needs `traits: ["IETF_RFC_4291"]` on the `.package` line
- `.product(name: "JSON IETF RFC 6570", package: "json")`, which needs `traits: ["IETF_RFC_6570"]` on the `.package` line
- `.product(name: "JSON IETF RFC 791", package: "json")`, which needs `traits: ["IETF_RFC_791"]` on the `.package` line
- `.product(name: "JSON IETF RFC 9562", package: "json")`, which needs `traits: ["IETF_RFC_9562"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Start

`@Coded` derives a type's reading, writing and schema. It is in the product `JSON Macros`, which needs `traits: ["Macros"]`; `@Named` is in the product `Coder Macros` of coder.

```swift
import Coder_Macros
import JSON
import JSON_Macros

@Coded
enum Shape {
    case circle(radius: Double)
    case label(String, at: Int)
    @Named("none") case nothing
}

let shape = try Shape.coder.parse(#"{"circle":{"radius":3.14}}"#)
```

An enum is written by these rules:

| Case | JSON |
|---|---|
| without values: `case nothing` | its name: `"nothing"` |
| with labelled values: `case circle(radius: Double)` | `{"circle":{"radius":3.14}}` |
| with unlabelled values: `case label(String, at: Int)` | each by its place: `{"label":{"_0":"x","at":1}}` |
| of an enum with a raw value: `enum Size: String`, `enum Level: Int` | the raw value: `"large"`, `3` |

The form of a case depends on that case alone, so adding a case to an enum leaves the JSON of the others as it was. `@Named` gives a case another name, and `keys: .snake` writes the names of cases and values in snake case. A raw type of your own is seen when a case writes its raw value.

A name that is no case is a `JSON.Error.typeMismatch` that holds the name. The schema, `JSON.Shape`, is a `choice` of the names, the forms of its cases when one has values (a `union`, where there is more than one form), and for a raw value that is no text the shape of that value.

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
- `Macros`
- `Operation`
- `Slug`
- `CommonMark`
- `Tagged`
- `Time`
- `Text`
- `Version`
- `Domain`
- `Foundation`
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
- `JSON.Change` (enum)
- `JSON.Change.Coder` (struct)
- `JSON.Change.Coder.Buffer` (typealias)
- `JSON.Change.Coder.Failure` (typealias)
- `JSON.Change.Coder.Input` (typealias)
- `JSON.Change.Coder.Output` (typealias)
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
- `JSON.Contiguous` (struct)
- `JSON.Contiguous.Buffer` (typealias)
- `JSON.Contiguous.Failure` (typealias)
- `JSON.Contiguous.Input` (typealias)
- `JSON.Contiguous.Output` (typealias)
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
- `JSON.Inline` (struct)
- `JSON.Inline.Buffer` (typealias)
- `JSON.Inline.Failure` (typealias)
- `JSON.Inline.Input` (typealias)
- `JSON.Inline.Output` (typealias)
- `JSON.Keying` (protocol)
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
- `JSON.Range` (struct)
- `JSON.Range.Buffer` (typealias)
- `JSON.Range.Failure` (typealias)
- `JSON.Range.Input` (typealias)
- `JSON.Range.Output` (typealias)
- `JSON.Range.Upper` (struct)
- `JSON.Range.Upper.Buffer` (typealias)
- `JSON.Range.Upper.Failure` (typealias)
- `JSON.Range.Upper.Input` (typealias)
- `JSON.Range.Upper.Output` (typealias)
- `JSON.Raw` (struct)
- `JSON.Raw.Buffer` (typealias)
- `JSON.Raw.Failure` (typealias)
- `JSON.Raw.Input` (typealias)
- `JSON.Raw.Output` (typealias)
- `JSON.Rest` (struct)
- `JSON.Set` (struct)
- `JSON.Set.Buffer` (typealias)
- `JSON.Set.Failure` (typealias)
- `JSON.Set.Input` (typealias)
- `JSON.Set.Output` (typealias)
- `JSON.Shape` (enum)
- `JSON.Shape.Member` (struct)
- `JSON.Shape.Trail` (struct)
- `JSON.Span` (enum)
- `JSON.Span.Stream` (struct)
- `JSON.Span.Stream.Place` (enum)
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

### JSON_Decimal

- `JSON.Decimal` (struct)
- `JSON.Decimal.Coder` (struct)
- `JSON.Decimal.Coder.Buffer` (typealias)
- `JSON.Decimal.Coder.Failure` (typealias)
- `JSON.Decimal.Coder.Input` (typealias)
- `JSON.Decimal.Coder.Output` (typealias)

### JSON_Foundation_Integration

- `JSON.Foundation` (enum)
- `JSON.Foundation.Error` (enum)

### JSON_Macros

- `Coded(keys:nulls:)` (macro)
- `Rest()` (macro)

### JSON_Macros_Implementation

- `Macro` (enum)
- `Macro.Rest` (enum)

### JSON_Operation

- `JSON.Service` (enum)
- `JSON.Service.Outcome` (enum)
- `JSON.Service.Returning` (protocol)
