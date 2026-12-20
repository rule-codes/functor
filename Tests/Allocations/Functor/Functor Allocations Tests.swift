#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Functor
    import Testing

    extension Allocations {
        @Test
        func `sequential traversals`() {
            Self.record("Functor.Traversal.sequential(_: [A], _: (A) async throws(Failure) -> B)", expected: 1) {
                let values: [Int] = [1, 2, 3]
                let mapped: [Int] = await Functor.Traversal.sequential(values) { (value: Int) async -> Int in value + 1 }
                Benchmark.consume(mapped)
            }
            Self.record("Functor.Traversal.sequential(_: A?, _: (A) async throws(Failure) -> B)", expected: 0) {
                let value: Int? = 1
                let mapped: Int? = await Functor.Traversal.sequential(value) { (value: Int) async -> Int in value + 1 }
                Benchmark.consume(mapped)
            }
        }
    }
#endif
