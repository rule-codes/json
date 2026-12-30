import JSON
import JSON_Macros

@Coded
struct Record: Codable, Equatable {
    var a: Int?
    var b: Double?
    var c: String?
    var d: [UInt8]?
    var e: [String: Bool]?
    var f: Float?
    var K: Bool?
    var n: Nested?
}

@Coded
struct Nested: Codable, Equatable {
    var a: Int
    var u: UInt64?
    var w: Int128?
}
