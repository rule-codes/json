import Byte
import IETF_RFC_8259
import JSON

@c(LLVMFuzzerTestOneInput)
public func fuzz(_ data: UnsafePointer<UInt8>?, _ size: Int) -> CInt {
    var bytes: [Byte] = []
    bytes.reserveCapacity(size)
    for index in 0..<size {
        // SAFETY: libFuzzer gives `size` bytes at `data`, alive for this call.
        if let byte = unsafe data?[index] { bytes.append(Byte(bitPattern: byte)) }
    }

    let tree = value { () throws(JSON.Error) in try JSON.parse(bytes) }
    let standard = value { () throws(IETF.RFC.`8259`.Error) in try IETF.RFC.`8259`.Decode.parse(bytes) }
    precondition(tree?.value == standard, "the tree is not that of the standard's own reader")

    precondition((check(Open.self, bytes, tree) != nil) == (tree?.isObject == true), "a type reads other objects than the tree")
    precondition((check(Kept.self, bytes, tree) != nil) == (tree?.isObject == true), "a type reads other objects than the tree")
    precondition((check([JSON].self, bytes, tree) != nil) == (tree?.isArray == true), "a list reads other arrays than the tree")
    precondition(check(JSON.self, bytes, tree) == tree, "a tree in a typed read is another tree")
    _ = check(Record.self, bytes, tree)
    _ = check([Record].self, bytes, tree)
    _ = check(Int.self, bytes, tree)
    _ = check(UInt8.self, bytes, tree)
    _ = check(Int128.self, bytes, tree)
    _ = check(Double.self, bytes, tree)
    _ = check(Float.self, bytes, tree)
    _ = check(String.self, bytes, tree)
    _ = check(Bool?.self, bytes, tree)
    return 0
}

private func value<Value, Failure: Swift.Error>(_ read: () throws(Failure) -> Value) -> Value? {
    do throws(Failure) { return try read() } catch { return nil }
}

private func check<Value: JSON.Coded & Equatable>(_ type: Value.Type, _ bytes: [Byte], _ tree: JSON?) -> Value? {
    let read = value { () throws(JSON.Error) in try Value.from(eventDecodingJsonBytes: bytes) }
    let fromTree = tree.flatMap { tree in value { () throws(JSON.Error) in try Value(json: tree) } }
    precondition(read == fromTree, "\(type) reads a text otherwise than its tree")
    guard let read else { return nil }

    let written = value { () throws(JSON.Error) in
        var text: [UInt8] = []
        try Value.coder.serialize(read, into: &text)
        return text.map(Byte.init(bitPattern:))
    }
    guard let written else { preconditionFailure("\(type) does not write what it read") }
    let again = value { () throws(JSON.Error) in try Value.from(eventDecodingJsonBytes: written) }
    precondition(again == read, "\(type) reads its own text otherwise")
    precondition(value { () throws(JSON.Error) in try Value(json: read.json) } == read, "\(type) reads its own tree otherwise")
    return read
}
