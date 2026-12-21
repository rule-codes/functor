#if Finite
    public import Functor
    public import Functor_Representable_Macro
    public import Traversable_Macro

    extension Functor {
        @Functor::Functor @Traversable @Representable
        public struct Coordinates<A> {
            public let x: A
            public let y: A
        }
    }
#endif
