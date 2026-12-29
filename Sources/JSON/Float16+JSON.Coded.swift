#if !((os(macOS) || targetEnvironment(macCatalyst)) && arch(x86_64))
    extension Float16: JSON.Coded {

        @inlinable
        public static var coder: JSON.Number<Float16> { JSON.Number() }
    }
#endif
