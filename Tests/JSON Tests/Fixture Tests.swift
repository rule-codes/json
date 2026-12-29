#if Macros && canImport(Foundation)
    import Byte
    import JSON
    import Testing

    @Suite(.serialized)
    struct `Fixture Tests` {
        @Test
        func `benchmark canada`() throws {
            let value = try Self.measure("canada", Fixture.Canada.coder)
            #expect(value.features[0].geometry.coordinates.count == 480)
        }

        @Test
        func `benchmark catalog`() throws {
            let value = try Self.measure("citm_catalog", Fixture.Catalog.coder)
            #expect(value.performances.count == 243)
            #expect(value.events.count == 184)
        }

        @Test
        func `benchmark timeline`() throws {
            let value = try Self.measure("twitter", Fixture.Timeline.coder)
            #expect(value.statuses.count == 100)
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
