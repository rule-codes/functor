#if Finite
    public import Functor
    public import Functor_Representable_Macro

    extension Functor {
        public enum Laws {}
    }

    extension Functor.Laws {
        public static func representation<Container: Functor.Representable>(_ container: Container) -> Bool
        where Container.Value: Swift::Equatable {
            let copy = Container.tabulate(container.index)
            return Container.Index.allCases.allSatisfy { copy.index($0) == container.index($0) }
        }

        public static func tabulation<Container: Functor.Representable>(
            _ value: (Container.Index) -> Container.Value,
            into _: Container.Type
        ) -> Bool where Container.Value: Swift::Equatable {
            let table = Container.tabulate(value)
            return Container.Index.allCases.allSatisfy { table.index($0) == value($0) }
        }
    }
#endif
