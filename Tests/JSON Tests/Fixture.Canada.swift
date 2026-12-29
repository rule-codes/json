#if Macros && canImport(Foundation)
    import Coder_Macros
    import JSON
    import JSON_Macros

    extension Fixture {
        @Coded
        struct Canada: Equatable, Sendable {
            let features: [Feature]

            @Coded
            struct Feature: Equatable, Sendable {
                let geometry: Geometry
            }

            @Coded
            struct Geometry: Equatable, Sendable {
                let coordinates: [[[Double]]]
            }
        }
    }
#endif
