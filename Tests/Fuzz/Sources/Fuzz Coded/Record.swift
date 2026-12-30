import JSON
import JSON_Macros

@Coded
struct Record: Equatable {
    var a: Int?
    var b: Double?
    var c: String?
    var d: [UInt8]?
    var e: [String: Bool]?
    var f: [Int: Int64]?
    var K: Bool?
    var é: JSON?
    var n: Nested?
}

@Coded
struct Nested: Equatable {
    var a: Int
    var u: UInt64?
    var w: Int128?
}

@Coded
struct Open: Equatable {
    var a: JSON?
}

@Coded
struct Kept: Equatable {
    var a: JSON?
    @Rest var rest: [String: JSON]
}
