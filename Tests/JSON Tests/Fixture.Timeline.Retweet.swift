#if Macros && canImport(Foundation)
    import Coder
    import JSON

    extension Fixture.Timeline {
        final class Retweet: JSON.Coded, Equatable, Sendable {
            let status: Status

            init(_ status: Status) {
                self.status = status
            }

            static var coder: Retweet.Coder { Retweet.Coder() }

            static func == (lhs: Retweet, rhs: Retweet) -> Bool {
                lhs.status == rhs.status
            }

            struct Coder: JSON.Coding {
                typealias Input = JSON.Span.Stream
                typealias Output = Retweet
                typealias Buffer = [UInt8]
                typealias Failure = JSON.Error

                func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> Retweet {
                    Retweet(try Status.coder.parse(&input))
                }

                func serialize(_ output: borrowing Retweet, into buffer: inout [UInt8]) throws(JSON.Error) {
                    try Status.coder.serialize(output.status, into: &buffer)
                }
            }
        }
    }
#endif
