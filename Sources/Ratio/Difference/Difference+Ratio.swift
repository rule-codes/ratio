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
    ) throws(Ratio<A, B>.Error) -> Tagged<B, Difference>
    where Input.Domain == A, Input.Underlying == Difference {
        try lhs.applying(to: rhs)
    }

    @inlinable
    public func * <
        A: ~Copyable & ~Escapable,
        B: ~Copyable & ~Escapable,
        Input: Carrier.`Protocol`
    >(
        lhs: Input,
        rhs: Ratio<A, B>
    ) throws(Ratio<A, B>.Error) -> Tagged<B, Difference>
    where Input.Domain == A, Input.Underlying == Difference {
        try rhs * lhs
    }
#endif
