import Functor_Base_Macro
import Testing

@FunctorBase
private indirect enum Versioned {
    case current
    case next(Versioned)
    @available(*, unavailable) case removed
}

@FunctorBase
private indirect enum Labeled {
    case end
    case link(`var`: Labeled, `Self`: Int, `self`: Int, `_`: Int)
}

@Test
func `an unavailable case has no position in the base layer`() {
    switch Versioned.Base<Int>.next(1).map({ $0 + 1 }) {
    case .next(let value): #expect(value == 2)
    case .current: Issue.record("Expected the next case")
    }
}

@Test
func `labels that are keywords reach the base layer`() {
    let layer = Labeled.Base<Int>.link(var: 1, Self: 2, self: 3, `_`: 4).map { $0 + 1 }
    guard case .link(var: 2, Self: 2, self: 3, `_`: 4) = layer else {
        Issue.record("Expected the labels and the mapped position")
        return
    }
}
