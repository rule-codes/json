#if Macros && canImport(Foundation)
    import Byte
    import JSON
    import Testing

    @Suite(.bug("https://github.com/rule-codes/Issues/issues/456"))
    struct `Fixture Tests` {
        @Test
        func `benchmark the fixtures`() throws {
            let canada = try Self.measure("canada", Fixture.Canada.coder)
            #expect(canada.features[0].geometry.coordinates.count == 480)
            let catalog = try Self.measure("citm_catalog", Fixture.Catalog.coder)
            #expect(catalog.performances.count == 243)
            #expect(catalog.events.count == 184)
            let timeline = try Self.measure("twitter", Fixture.Timeline.coder)
            #expect(timeline.statuses.count == 100)
        }

        private static func measure<Coder: JSON.Coding>(
            _ name: Swift.String,
            _ coder: Coder
        ) throws -> Coder.Output where Coder.Output: Equatable {
            let bytes = try Fixture.bytes(name)
            let value = try coder.parse(bytes.span)
            var written: [UInt8] = []
            try coder.serialize(value, into: &written)
            let copy = written.map(Byte.init(bitPattern:))
            let again = try coder.parse(copy.span)
            #expect(again == value)
            let clock = ContinuousClock()
            var reading: [Duration] = []
            var writing: [Duration] = []
            for _ in 0..<5 {
                let start = clock.now
                _ = try coder.parse(bytes.span)
                let between = clock.now
                var buffer: [UInt8] = []
                try coder.serialize(value, into: &buffer)
                writing.append(between.duration(to: clock.now))
                reading.append(start.duration(to: between))
            }
            Self.report("read \(name)", reading)
            Self.report("write \(name)", writing)
            return value
        }

        private static func report(_ name: Swift.String, _ durations: [Duration]) {
            let median = durations.sorted()[durations.count / 2].components
            let nanoseconds = median.seconds * 1_000_000_000 + median.attoseconds / 1_000_000_000
            print("benchmark \(name): \(nanoseconds) ns per operation")
        }
    }
#endif
