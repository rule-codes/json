#if Foundation
    import Byte
    public import Foundation
    public import JSON
    import JSON_Standard_Library_Integration

    extension JSON.Foundation {

        public static func decode<T: Swift.Decodable>(
            _ type: T.Type = T.self,
            from data: Data
        ) throws(Swift.DecodingError) -> T {
            let mark: [UInt8] = [0xEF, 0xBB, 0xBF]
            let text = data.starts(with: mark) ? data.dropFirst(mark.count) : data[...]
            return try JSON.decode(type, from: text.map(Byte.init(bitPattern:)), form: .represented)
        }
    }
#endif
