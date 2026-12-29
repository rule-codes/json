#if Macros && canImport(Foundation)
    import Byte
    import Foundation

    enum Fixture {
        static func bytes(_ name: Swift.String) throws -> [Byte] {
            let folder = Foundation.URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            let file = folder.appendingPathComponent("Fixtures").appendingPathComponent("\(name).json")
            return try Foundation.Data(contentsOf: file).map(Byte.init(bitPattern:))
        }
    }
#endif
