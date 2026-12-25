#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import EU_ELI
    import Testing

    extension Allocations {
        // CEILING: A text is read as a URI, which holds the text and its parts, before any template refuses it.
        @Test
        func `EU.ELI.init(eu:) by hand`() {
            Self.record("EU.ELI.init(eu: some StringProtocol)", expected: 2) {
                do throws(EU.ELI.Error) { Benchmark.consume(try EU.ELI(eu: "a")) } catch {}
            }
        }
    }
#endif
