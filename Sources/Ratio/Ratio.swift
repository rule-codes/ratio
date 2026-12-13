public import Cardinal
public import Carrier
public import Difference
internal import Division
public import Magnitude
public import Multiplication
public import Polarity
public import Property
public import Rational
public import Tagged

#if Ordinal
    public import Ordinal
#endif

public struct Ratio<From: ~Copyable & ~Escapable, To: ~Copyable & ~Escapable>: Hashable, Sendable {
    public let value: Rational
}

extension Ratio: Swift::CustomStringConvertible {
    public var description: String { "Ratio<\(From.self), \(To.self)>(\(value))" }
}

extension Ratio: Swift::ExpressibleByIntegerLiteral where From == To {
    @_disfavoredOverload
    public init(integerLiteral value: Int) { self.init(value) }
}

extension Ratio where From: ~Copyable & ~Escapable, To: ~Copyable & ~Escapable {
    public init(_ value: Rational) { self.value = value }

    public init<T: Swift::BinaryInteger>(_ factor: T) { self.init(Rational(factor)) }

    public init(
        numerator: UInt128,
        denominator: UInt128 = 1,
        polarity: Polarity = .positive
    ) throws(Error) {
        do throws(Rational.Error) {
            self.init(try Rational(numerator: numerator, denominator: denominator, polarity: polarity))
        } catch { throw Error(error) }
    }

    public init(polarity: Polarity, magnitude: Magnitude::Magnitude<Rational>) {
        self.init(polarity == .negative ? -magnitude.value : magnitude.value)
    }

    public static func positive(_ magnitude: Magnitude::Magnitude<Rational>) -> Self {
        Self(polarity: .positive, magnitude: magnitude)
    }

    public static func negative(_ magnitude: Magnitude::Magnitude<Rational>) -> Self {
        Self(polarity: .negative, magnitude: magnitude)
    }

    public static var zero: Self { Self(Rational.zero) }

    public var polarity: Polarity? { value.polarity }
    public var numerator: Integer { value.numerator }
    public var denominator: Integer { value.denominator }

    public func integer<T: Swift::FixedWidthInteger>(as type: T.Type) throws(Error) -> T {
        do throws(Rational.Error) {
            return try value.integer(as: type)
        } catch {
            throw error == .inexact ? .inexact : .unrepresentable
        }
    }

    public func inverted() throws(Error) -> Ratio<To, From> {
        do throws(Rational.Error) { return Ratio<To, From>(try value.inverted()) } catch { throw Error(error) }
    }

    public func composed<Next: ~Copyable & ~Escapable>(
        with other: Ratio<To, Next>
    ) throws(Error) -> Ratio<From, Next> {
        return Ratio<From, Next>(value.multiplied(by: other.value))
    }

    public func applying(to quantity: Rational) throws(Error) -> Rational {
        return value.multiplied(by: quantity)
    }

    public func applying(to quantity: Int128) throws(Error) -> Int128 {
        do throws(Rational.Error) { return try value.applying(to: quantity) } catch { throw Error(error) }
    }

    public func applying(to quantity: Tagged<From, Rational>) throws(Error) -> Tagged<To, Rational> {
        Tagged<To, Rational>(_unchecked: try applying(to: quantity.underlying))
    }

    public func applying(to quantity: Tagged<From, Int128>) throws(Error) -> Tagged<To, Int128> {
        Tagged<To, Int128>(_unchecked: try applying(to: quantity.underlying))
    }

    public func quotient(dividing quantity: Int128) throws(Error) -> (quotient: Int128, remainder: Int128) {
        guard polarity != nil else { throw .zeroFactor }
        guard polarity == .positive else { throw .negativeFactor }
        guard denominator == 1 else { throw .nonintegralFactor }
        do throws(Rational.Error) { return try value.quotient(dividing: quantity) } catch { throw Error(error) }
    }

    public func quotient(
        dividing quantity: Tagged<To, Int128>
    ) throws(Error) -> (quotient: Tagged<From, Int128>, remainder: Tagged<To, Int128>) {
        let result = try quotient(dividing: quantity.underlying)
        return (
            Tagged<From, Int128>(_unchecked: result.quotient),
            Tagged<To, Int128>(_unchecked: result.remainder)
        )
    }
}

extension Ratio where From == To, From: ~Copyable & ~Escapable {
    public static var identity: Self { Self(Rational.one) }
    public static var negate: Self { Self(-Rational.one) }
}

extension Ratio: Magnitude.Representable where From: ~Copyable & ~Escapable, To: ~Copyable & ~Escapable {
    public var magnitude: Magnitude::Magnitude<Rational> { value.magnitude }
}

#if !hasFeature(Embedded)
    extension Ratio: Swift::Codable where From: ~Copyable & ~Escapable, To: ~Copyable & ~Escapable {}
#endif

extension Ratio where From: ~Copyable & ~Escapable, To: ~Copyable & ~Escapable {
    public var multiply: Property<Multiplication, Self> { Property(self) }

    public func applying<Input: Carrier.`Protocol`>(
        to count: Input
    ) throws(Error) -> Tagged<To, Cardinal>
    where Input.Domain == From, Input.Underlying == Cardinal {
        if count.underlying == .zero { return Tagged<To, Cardinal>(_unchecked: .zero) }
        guard polarity != .negative else { throw .negativeFactor }
        let scaled: UInt128
        do throws(Rational.Error) { scaled = try value.applying(to: UInt128(UInt(count))) } catch { throw Error(error) }
        guard let result = UInt(exactly: scaled) else { throw .overflow }
        return Tagged<To, Cardinal>(_unchecked: Cardinal(result))
    }

    public func applying<Input: Carrier.`Protocol`>(
        to offset: Input
    ) throws(Error) -> Tagged<To, Difference>
    where Input.Domain == From, Input.Underlying == Difference {
        let unsigned = UInt128(UInt(offset.underlying.magnitude.value))
        let input = offset.underlying.polarity == .negative ? -Int128(unsigned) : Int128(unsigned)
        let scaled = try applying(to: input)
        guard let magnitude = UInt(exactly: scaled.magnitude) else { throw .overflow }
        return Tagged<To, Difference>(
            _unchecked: Difference(
                polarity: scaled < 0 ? .negative : .positive,
                magnitude: Difference.Magnitude(Cardinal(magnitude))
            )
        )
    }

    public func quotientAndRemainder(
        dividing count: Tagged<To, Cardinal>
    ) throws(Error) -> (quotient: Tagged<From, Cardinal>, remainder: Tagged<To, Cardinal>) {
        guard polarity != nil else { throw .zeroFactor }
        guard polarity == .positive else { throw .negativeFactor }
        guard denominator == 1 else { throw .nonintegralFactor }
        let result: (quotient: UInt128, remainder: UInt128)
        do throws(Rational.Error) { result = try value.quotient(dividing: UInt128(UInt(count))) } catch { throw Error(error) }
        return (
            Tagged<From, Cardinal>(_unchecked: Cardinal(UInt(result.quotient))),
            Tagged<To, Cardinal>(_unchecked: Cardinal(UInt(result.remainder)))
        )
    }
}

public func * <A: ~Copyable & ~Escapable, B: ~Copyable & ~Escapable, C: ~Copyable & ~Escapable>(
    lhs: Ratio<A, B>,
    rhs: Ratio<B, C>
) -> Ratio<A, C> {
    do throws(Ratio<A, B>.Error) { return try lhs.composed(with: rhs) } catch { preconditionFailure("Ratio overflow in multiplication") }
}

public func * <A: ~Copyable & ~Escapable, B: ~Copyable & ~Escapable, Input: Carrier.`Protocol`>(
    lhs: Ratio<A, B>,
    rhs: Input
) -> Tagged<B, Cardinal> where Input.Domain == A, Input.Underlying == Cardinal {
    do throws(Ratio<A, B>.Error) { return try lhs.applying(to: rhs) } catch { preconditionFailure("Invalid Cardinal scaling by Ratio: \(error)") }
}

public func * <A: ~Copyable & ~Escapable, B: ~Copyable & ~Escapable, Input: Carrier.`Protocol`>(
    lhs: Input,
    rhs: Ratio<A, B>
) -> Tagged<B, Cardinal> where Input.Domain == A, Input.Underlying == Cardinal {
    rhs * lhs
}

#if Ordinal
    extension Ratio where From: ~Copyable & ~Escapable, To: ~Copyable & ~Escapable {

        public func applying<Input: Carrier.`Protocol`>(
            to index: Input
        ) throws(Error) -> Tagged<To, Ordinal>
        where Input.Domain == From, Input.Underlying == Ordinal {
            let count = Tagged<From, Cardinal>(_unchecked: Cardinal(index.underlying))
            let converted = try applying(to: count)
            return Tagged<To, Ordinal>(_unchecked: Ordinal(converted.underlying))
        }

        public func quotientAndRemainder(
            dividing index: Tagged<To, Ordinal>
        ) throws(Error) -> (
            quotient: Tagged<From, Ordinal>, remainder: Tagged<To, Difference>
        ) {
            let count = Tagged<To, Cardinal>(_unchecked: Cardinal(index.underlying))
            let result = try quotientAndRemainder(dividing: count)
            return (
                Tagged<From, Ordinal>(_unchecked: Ordinal(result.quotient.underlying)),
                Tagged<To, Difference>(
                    _unchecked: .positive(Difference.Magnitude(result.remainder.underlying))
                )
            )
        }
    }
#endif
