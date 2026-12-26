public import IETF_RFC_8259

extension JSON.Error {

    @frozen public struct Located: Swift.Error, Hashable {

        public let error: JSON.Error

        public let offset: Text.Position

        @inlinable
        public init(_ error: JSON.Error, at offset: Text.Position) {
            self.error = error
            self.offset = offset
        }
    }
}

extension JSON.Error.Located: CustomStringConvertible {

    public var description: Swift::String {
        let place = "at offset \(offset): "
        return place + error.description
    }
}
