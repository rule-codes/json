#if Macros && canImport(Foundation)
    import Coder_Macros
    import JSON
    import JSON_Macros

    extension Fixture {
        @Coded
        struct Catalog: Equatable, Sendable {
            let areaNames: [String: String]
            let audienceSubCategoryNames: [String: String]
            let blockNames: [String: String]
            let events: [String: Event]
            let performances: [Performance]
            let seatCategoryNames: [String: String]
            let subTopicNames: [String: String]
            let subjectNames: [String: String]
            let topicNames: [String: String]
            let topicSubTopics: [String: [UInt64]]
            let venueNames: [String: String]

            @Coded
            struct Event: Equatable, Sendable {
                let description: String?
                let id: UInt64
                let logo: String?
                let name: String?
                let subTopicIds: [UInt64]
                let subjectCode: String?
                let subtitle: String?
                let topicIds: [UInt64]?
            }

            @Coded
            struct Performance: Equatable, Sendable {
                let eventId: UInt64
                let id: UInt64
                let logo: String?
                let name: String?
                let prices: [Price]
                let seatCategories: [Seat]
                let seatMapImage: String?
                let start: UInt64
                let venueCode: String
            }

            @Coded
            struct Price: Equatable, Sendable {
                let amount: UInt32
                let audienceSubCategoryId: UInt32
                let seatCategoryId: UInt32
            }

            @Coded
            struct Seat: Equatable, Sendable {
                let seatCategoryId: UInt64
                let areas: [Area]
            }

            @Coded
            struct Area: Equatable, Sendable {
                let areaId: UInt64
                let blockIds: [UInt64]
            }
        }
    }
#endif
