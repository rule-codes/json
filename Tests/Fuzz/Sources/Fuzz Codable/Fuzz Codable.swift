import Byte
import JSON
import JSON_Standard_Library_Integration

@c(LLVMFuzzerTestOneInput)
public func fuzz(_ data: UnsafePointer<UInt8>?, _ size: Int) -> CInt {
    var bytes: [Byte] = []
    bytes.reserveCapacity(size)
    for index in 0..<size {
        // SAFETY: libFuzzer gives `size` bytes at `data`, alive for this call.
        if let byte = unsafe data?[index] { bytes.append(Byte(bitPattern: byte)) }
    }

    let tree = value { () throws(JSON.Error) in try JSON.parse(bytes) }
    let isObject = value { () throws(DecodingError) in try JSON.decode(Nothing.self, from: bytes) } != nil
    precondition(isObject == (tree?.isObject == true), "a type without members reads other objects than the tree")

    check(Record.self, bytes, tree)
    check([Record].self, bytes, tree)
    check([String: Int].self, bytes, tree)
    check(Int.self, bytes, tree)
    check(UInt8.self, bytes, tree)
    check(Int128.self, bytes, tree)
    check(Double.self, bytes, tree)
    check(Float.self, bytes, tree)
    check(String.self, bytes, tree)
    check(Bool?.self, bytes, tree)
    return 0
}

private struct Nothing: Decodable {
    private enum Key: CodingKey {}

    init(from decoder: any Decoder) throws {
        _ = try decoder.container(keyedBy: Key.self)
    }
}

private func value<Value, Failure: Swift.Error>(_ read: () throws(Failure) -> Value) -> Value? {
    do throws(Failure) { return try read() } catch { return nil }
}

private func check<Value: Codable & JSON.Coded & Equatable>(_ type: Value.Type, _ bytes: [Byte], _ tree: JSON?) {
    let read = value { () throws(DecodingError) in try JSON.decode(type, from: bytes) }
    let fromTree = tree.flatMap { tree in value { () throws(DecodingError) in try tree.decode(type) } }
    precondition(read == fromTree, "\(type) reads a text otherwise than its tree")

    let coded = value { () throws(JSON.Error) in try Value.from(eventDecodingJsonBytes: bytes) }
    if let tree, !repeats(tree) {
        precondition(read == coded, "Codable reads \(type) otherwise than its coder")
    } else if let coded {
        precondition(read == coded, "Codable reads \(type) otherwise than its coder")
    }

    guard let read else { return }
    let written = value { () throws(EncodingError) in try JSON.encode(read) }
    guard let written else { preconditionFailure("\(type) does not write what it read") }
    precondition(value { () throws(DecodingError) in try JSON.decode(type, from: written) } == read, "\(type) reads its own text otherwise")
}

private func repeats(_ tree: JSON) -> Bool {
    if let object = tree.value.object, !object.repeatedNames.isEmpty { return true }
    return tree.array?.contains(where: repeats) == true || tree.object?.contains { repeats($0.value) } == true
}
