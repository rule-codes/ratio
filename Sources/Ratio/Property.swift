public import Cardinal
public import Carrier
public import Difference
public import Multiplication
public import Property
public import Tagged

extension Property {
    public func exact<
        A: ~Copyable & ~Escapable,
        B: ~Copyable & ~Escapable,
        C: ~Copyable & ~Escapable
    >(by other: Ratio<B, C>) throws(Ratio<A, B>.Error) -> Ratio<A, C>
    where Tag == Multiplication, Base == Ratio<A, B> {
        try base.composed(with: other)
    }

    public func exact<
        A: ~Copyable & ~Escapable,
        B: ~Copyable & ~Escapable,
        Input: Carrier.`Protocol`
    >(by count: Input) throws(Ratio<A, B>.Error) -> Tagged<B, Cardinal>
    where Tag == Multiplication, Base == Ratio<A, B>, Input.Domain == A, Input.Underlying == Cardinal {
        try base.applying(to: count)
    }

    public func exact<
        A: ~Copyable & ~Escapable,
        B: ~Copyable & ~Escapable,
        Input: Carrier.`Protocol`
    >(by offset: Input) throws(Ratio<A, B>.Error) -> Tagged<B, Difference>
    where Tag == Multiplication, Base == Ratio<A, B>, Input.Domain == A, Input.Underlying == Difference {
        try base.applying(to: offset)
    }
}
