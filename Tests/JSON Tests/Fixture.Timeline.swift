#if Macros && canImport(Foundation)
    import Coder
    import Coder_Macros
    import JSON
    import JSON_Macros

    extension Fixture {
        @Coded(keys: .snake)
        struct Timeline: Equatable, Sendable {
            let statuses: [Status]
            @Named("search_metadata")
            let search: Search

            @Coded(keys: .snake)
            struct Search: Equatable, Sendable {
                let completedIn: Double
                let maxId: UInt64
                let maxIdStr: String
                let nextResults: String
                let query: String
                let refreshUrl: String
                let count: UInt32
                let sinceId: UInt64
                let sinceIdStr: String
            }

            @Coded(keys: .snake)
            struct Status: Equatable, Sendable {
                let metadata: Metadata
                let createdAt: String
                let id: UInt64
                let idStr: String
                let text: String
                let source: String
                let truncated: Bool
                let inReplyToStatusId: UInt64?
                let inReplyToStatusIdStr: String?
                let inReplyToUserId: UInt32?
                let inReplyToUserIdStr: String?
                let inReplyToScreenName: String?
                let user: User
                let retweetedStatus: Retweet?
                let retweetCount: UInt32
                let favoriteCount: UInt32
                let entities: Entities
                let favorited: Bool
                let retweeted: Bool
                let possiblySensitive: Bool?
                let lang: String
            }

            @Coded(keys: .snake)
            struct Metadata: Equatable, Sendable {
                let resultType: String
                let isoLanguageCode: String
            }

            @Coded(keys: .snake)
            struct User: Equatable, Sendable {
                let id: UInt32
                let idStr: String
                let name: String
                let screenName: String
                let location: String
                let description: String
                let url: String?
                let entities: Profile
                let protected: Bool
                let followersCount: UInt32
                let friendsCount: UInt32
                let listedCount: UInt32
                let createdAt: String
                let favouritesCount: UInt32
                let utcOffset: Int32?
                let timeZone: String?
                let geoEnabled: Bool
                let verified: Bool
                let statusesCount: UInt32
                let lang: String
                let contributorsEnabled: Bool
                let isTranslator: Bool
                let isTranslationEnabled: Bool
                let profileBackgroundColor: String
                let profileBackgroundImageUrl: String
                let profileBackgroundImageUrlHttps: String
                let profileBackgroundTile: Bool
                let profileImageUrl: String
                let profileImageUrlHttps: String
                let profileBannerUrl: String?
                let profileLinkColor: String
                let profileSidebarBorderColor: String
                let profileSidebarFillColor: String
                let profileTextColor: String
                let profileUseBackgroundImage: Bool
                let defaultProfile: Bool
                let defaultProfileImage: Bool
                let following: Bool
                let followRequestSent: Bool
                let notifications: Bool
            }

            @Coded
            struct Profile: Equatable, Sendable {
                let url: Links?
                let description: Links
            }

            @Coded
            struct Links: Equatable, Sendable {
                let urls: [Link]
            }

            @Coded(keys: .snake)
            struct Link: Equatable, Sendable {
                let url: String
                let expandedUrl: String
                let displayUrl: String
                let indices: [UInt32]
            }

            @Coded(keys: .snake)
            struct Entities: Equatable, Sendable {
                let hashtags: [Hashtag]
                let symbols: [String]
                let urls: [Link]
                let userMentions: [Mention]
                let media: [Media]?
            }

            @Coded
            struct Hashtag: Equatable, Sendable {
                let text: String
                let indices: [UInt32]
            }

            @Coded(keys: .snake)
            struct Mention: Equatable, Sendable {
                let screenName: String
                let name: String
                let id: UInt32
                let idStr: String
                let indices: [UInt32]
            }

            @Coded(keys: .snake)
            struct Media: Equatable, Sendable {
                let id: UInt64
                let idStr: String
                let indices: [UInt32]
                let mediaUrl: String
                let mediaUrlHttps: String
                let url: String
                let displayUrl: String
                let expandedUrl: String
                let type: String
                let sizes: Sizes
                let sourceStatusId: UInt64?
                let sourceStatusIdStr: String?
            }

            @Coded
            struct Sizes: Equatable, Sendable {
                let medium: Size
                let small: Size
                let thumb: Size
                let large: Size
            }

            @Coded
            struct Size: Equatable, Sendable {
                let h: UInt64
                let w: UInt64
                let resize: String
            }
        }
    }
#endif
