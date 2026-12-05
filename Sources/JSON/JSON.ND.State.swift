#if Stream
    public import Async_Stream

    extension JSON.ND {

        @inlinable
        public static func stream<S: AsyncSequence & Sendable>(
            _ bytes: S
        ) -> Async.Stream<Result<JSON, JSON.Error>>
        where S.Element == UInt8 {
            Async.Stream {
                let state = State(bytes.makeAsyncIterator())
                return Async.Stream<Result<JSON, JSON.Error>>.Iterator {
                    await state.next()
                }
            }
        }
    }

    extension JSON.ND {

        @usableFromInline
        // swift-linter:disable:next unchecked sendable without reason
        // REASON: each State belongs to the one iterator `JSON.ND.stream(_:)` makes for it, and an async iterator is
        // advanced by one task at a time, so `iterator`, `buffer` and `done` are never touched concurrently.
        // swift-linter:disable:next unconditional unchecked sendable
        // REASON: `I` never crosses: only `next()` touches it, on the task that advances the stream.
        internal final class State<I: AsyncIteratorProtocol>: @unchecked Sendable
        where I.Element == UInt8 {
            @usableFromInline
            var iterator: I

            @usableFromInline
            var buffer: [Byte] = []

            @usableFromInline
            var done = false

            @usableFromInline
            init(_ iterator: I) {
                self.iterator = iterator
            }
        }
    }

    extension JSON.ND.State {

        @usableFromInline
        func next() async -> Result<JSON, JSON.Error>? {
            guard !done else { return nil }

            while true {
                do throws(I.Failure) {
                    guard let byte = try await iterator.next(isolation: nil) else {

                        done = true
                        if buffer.isEmpty { return nil }
                        defer { buffer.removeAll() }
                        do throws(JSON.Error) {
                            return .success(try JSON.parse(buffer))
                        } catch {
                            return .failure(error)
                        }
                    }

                    if byte == 0x0A {
                        if buffer.isEmpty { continue }
                        defer { buffer.removeAll(keepingCapacity: true) }
                        do throws(JSON.Error) {
                            return .success(try JSON.parse(buffer))
                        } catch {
                            return .failure(error)
                        }
                    }

                    if byte == 0x0D { continue }

                    buffer.append(Byte(byte))
                } catch {

                    done = true
                    if buffer.isEmpty { return nil }
                    defer { buffer.removeAll() }
                    do throws(JSON.Error) {
                        return .success(try JSON.parse(buffer))
                    } catch {
                        return .failure(error)
                    }
                }
            }
        }
    }

    extension JSON {

        @inlinable
        public static func parse<S: AsyncSequence & Sendable>(
            collecting bytes: S
        ) async throws(JSON.Error) -> JSON
        where S.Element == UInt8 {
            var buffer: [Byte] = []
            do {
                for try await byte in bytes {
                    buffer.append(Byte(byte))
                }
            } catch {
                throw .unknown
            }
            return try JSON.parse(buffer)
        }
    }

    extension JSON.Serializable {

        @inlinable
        public init<S: AsyncSequence & Sendable>(
            collecting bytes: S
        ) async throws(JSON.Error)
        where S.Element == UInt8 {
            let json = try await JSON.parse(collecting: bytes)
            self = try Self.deserialize(json)
        }
    }

    extension JSON.Parse {

        @inlinable
        public func stream<S: AsyncSequence & Sendable>(
            ndjson bytes: S
        ) -> Async.Stream<Result<JSON, JSON.Error>>
        where S.Element == UInt8 {

            Async.Stream {
                let state = JSON.ND.State(bytes.makeAsyncIterator())
                return Async.Stream<Result<JSON, JSON.Error>>.Iterator {
                    await state.next()
                }
            }
        }

        @inlinable
        public func collecting<S: AsyncSequence & Sendable>(
            _ bytes: S
        ) async throws(JSON.Error) -> JSON
        where S.Element == UInt8 {
            var buffer: [Byte] = []
            do {
                for try await byte in bytes {
                    buffer.append(Byte(byte))
                }
            } catch {
                throw .unknown
            }
            return try self(buffer)
        }
    }
#endif
