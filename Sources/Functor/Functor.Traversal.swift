import _Concurrency

extension Functor {
    public enum Traversal {}
}

extension Functor.Traversal {
    public static func optional<A, B>(_ values: [A], _ transform: (A) -> B?) -> [B]? {
        var result: [B] = []
        result.reserveCapacity(values.count)
        for value in values {
            guard let mapped = transform(value) else { return nil }
            result.append(mapped)
        }
        return result
    }
    public static func optional<A, B>(_ value: A?, _ transform: (A) -> B?) -> B?? {
        guard let value else { return .some(nil) }
        guard let mapped = transform(value) else { return nil }
        return .some(.some(mapped))
    }
    public static func result<A, B, Failure: Swift.Error>(_ values: [A], _ transform: (A) -> Result<B, Failure>) -> Result<[B], Failure> {
        var result: [B] = []
        result.reserveCapacity(values.count)
        for value in values {
            switch transform(value) {
            case .success(let mapped): result.append(mapped)
            case .failure(let error): return .failure(error)
            }
        }
        return .success(result)
    }
    public static func result<A, B, Failure: Swift.Error>(_ value: A?, _ transform: (A) -> Result<B, Failure>) -> Result<B?, Failure> {
        guard let value else { return .success(nil) }
        switch transform(value) {
        case .success(let mapped): return .success(mapped)
        case .failure(let error): return .failure(error)
        }
    }
    public static func sequential<A, B, Failure: Swift.Error>(
        _ values: [A],
        _ transform: (A) async throws(Failure) -> B
    ) async throws(Failure) -> [B] {
        var result: [B] = []
        result.reserveCapacity(values.count)
        for value in values { result.append(try await transform(value)) }
        return result
    }
    public static func sequential<A, B, Failure: Swift.Error>(
        _ value: A?,
        _ transform: (A) async throws(Failure) -> B
    ) async throws(Failure) -> B? {
        guard let value else { return nil }
        return try await transform(value)
    }
}

@available(*, deprecated, renamed: "Functor.Traversal")
public typealias Traversal = Functor.Traversal
