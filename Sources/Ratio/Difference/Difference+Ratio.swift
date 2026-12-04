#if Difference
    public import Carrier
    public import Difference
    public import Tagged

    @inlinable
    public func * <
        A: ~Copyable & ~Escapable,
        B: ~Copyable & ~Escapable,
        Input: Carrier.`Protocol`
    >(
        lhs: Ratio<A, B>,
        rhs: Input
    ) -> Tagged<B, Difference>
    where Input.Domain == A, Input.Underlying == Difference {
        do { return try lhs.applying(to: rhs) } catch { preconditionFailure("Difference overflow in Ratio scaling") }
    }

    @inlinable
    public func * <
        A: ~Copyable & ~Escapable,
        B: ~Copyable & ~Escapable,
        Input: Carrier.`Protocol`
    >(
        lhs: Input,
        rhs: Ratio<A, B>
    ) -> Tagged<B, Difference>
    where Input.Domain == A, Input.Underlying == Difference {
        rhs * lhs
    }
#endif
