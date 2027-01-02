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

The marks of `Coder Macros` say how one member of a struct is coded; the README of coder names them all:

```swift
@Coded
struct Order {
    @By(Coder.Description<UInt64>.self) @Also("id") var number: UInt64
    @Absent var limit: Int = 20
}
```

This reads `{"id":"18446744073709551615"}` and writes `{"number":"18446744073709551615","limit":20}`. Without `@Absent`, a member with an initial value stays required.
