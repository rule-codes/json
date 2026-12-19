#if Time
    public import Coder
    public import JSON
    public import Time

    extension Time.Instant: JSON.Coded {

        @inlinable
        public static var coder: Map<Int64, Time.Instant, JSON.Error>.Coder<JSON.Number<Int64>> {
            Map.Coder(
                upstream: JSON.Number<Int64>(),
                forward: { seconds throws(JSON.Error) in Time.Instant(secondsSinceUnixEpoch: seconds) },
                backward: { instant throws(JSON.Error) in instant.seconds }
            )
        }
    }
#endif
