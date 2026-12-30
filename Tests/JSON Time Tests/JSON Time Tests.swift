#if Time
    import JSON
    import JSON_Time
    import Testing
    import Time

    @Suite
    struct `Time.Instant Tests` {
        @Test
        func `An instant is written and read as whole seconds since 1970`() throws {
            let instant = Time.Instant(secondsSinceUnixEpoch: 1_766_102_400)
            #expect(try Time.Instant.serialize(instant).serialize() == "1766102400")
            #expect(try Time.Instant.deserialize(JSON.number(1_766_102_400)) == instant)
        }
    }
#endif
