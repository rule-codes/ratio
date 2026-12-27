import Cardinal
import Magnitude
import Ratio
import Rational
import Testing

private enum A {}
private enum B {}
private enum C {}

private func magnitude(_ value: UInt128) -> Magnitude::Magnitude<Rational> {
    do throws(Rational.Error) {
        return try Rational(numerator: value).magnitude
    } catch {
        preconditionFailure("Rational(numerator:) cannot fail for a UInt128: \(error)")
    }
}

private struct Count<Tag>: Carrier.`Protocol` {
    let underlying: Cardinal
    init(_ underlying: Cardinal) { self.underlying = underlying }
}

extension Count {
    typealias Domain = Tag
}

@Test func `ratio preserves the full unsigned magnitude range`() {
    let positive = Ratio<A, B>.positive(magnitude(.max))
    let negative = Ratio<A, B>.negative(magnitude(.max))
    #expect(positive.magnitude == magnitude(.max))
    #expect(positive.polarity == .positive)
    #expect(negative.magnitude == magnitude(.max))
    #expect(negative.polarity == .negative)
}

@Test func `zero is canonical regardless of requested polarity`() {
    let positive = Ratio<A, B>(polarity: .positive, magnitude: magnitude(0))
    let negative = Ratio<A, B>(polarity: .negative, magnitude: magnitude(0))
    #expect(positive == .zero)
    #expect(negative == .zero)
    #expect(positive.polarity == nil)
    #expect(negative.polarity == nil)
}

@Test func `composition matches its intermediate domain and signs`() throws {
    let ab = Ratio<A, B>.negative(magnitude(2))
    let bc = Ratio<B, C>.negative(magnitude(3))
    let ac: Ratio<A, C> = try ab.multiply.exact(by: bc)
    #expect(ac == .positive(magnitude(6)))
}

@Test func `composition grows beyond machine integer limits`() throws {
    let value = try Ratio<A, B>.positive(magnitude(.max)).multiply.exact(
        by: Ratio<B, C>.positive(magnitude(2))
    )
    #expect(value.value == Rational(UInt128.max) * 2)
}

@Test func `zero composition is canonical across full-width factors`() throws {
    let exact: Ratio<A, C> = try Ratio<A, B>.zero.multiply.exact(
        by: Ratio<B, C>.negative(magnitude(.max))
    )
    let ordinary: Ratio<A, C> = Ratio<A, B>.positive(magnitude(.max)) * Ratio<B, C>.zero
    #expect(exact == .zero)
    #expect(ordinary == .zero)
}

@Test func `cardinal quotient supports UInt max`() throws {
    let ratio = Ratio<A, B>.positive(magnitude(2))
    let count = Tagged<B, Cardinal>(_unchecked: .max)
    let result = try ratio.quotientAndRemainder(dividing: count)
    #expect(result.quotient.underlying.rawValue == UInt.max / 2)
    #expect(result.remainder.underlying.rawValue == UInt.max % 2)
}

@Test func `cardinal quotient and remainder reach the largest count`() throws {
    let maximum = Tagged<B, Cardinal>(_unchecked: .max)
    let whole = try Ratio<A, B>(1 as Int).quotientAndRemainder(dividing: maximum)
    #expect(whole.quotient.underlying == .max)
    #expect(whole.remainder.underlying == .zero)
    let below = try Ratio<A, B>(numerator: UInt128(UInt.max) + 1).quotientAndRemainder(dividing: maximum)
    #expect(below.quotient.underlying == .zero)
    #expect(below.remainder.underlying == .max)
}

@Test func `cardinal operators fail for a count that has no exact product`() throws {
    let count = Count<A>(Cardinal(7))
    #expect(throws: Ratio<A, B>.Error.negativeFactor) { try Ratio<A, B>(-1 as Int) * count }
    #expect(throws: Ratio<A, B>.Error.negativeFactor) { try count * Ratio<A, B>(-1 as Int) }
    let half = try Ratio<A, B>(numerator: 1, denominator: 2)
    #expect(throws: Ratio<A, B>.Error.inexact) { try half * count }
    #expect(throws: Ratio<A, B>.Error.inexact) { try count * half }
    let maximum = Count<A>(Cardinal.max)
    #expect(throws: Ratio<A, B>.Error.overflow) { try Ratio<A, B>(2 as Int) * maximum }
    #expect(throws: Ratio<A, B>.Error.overflow) { try maximum * Ratio<A, B>(2 as Int) }
}

@Test func `cardinal quotient rejects zero and negative factors`() {
    let count = Tagged<B, Cardinal>(_unchecked: Cardinal.one)
    #expect(throws: Ratio<A, B>.Error.zeroFactor) {
        try Ratio<A, B>.zero.quotientAndRemainder(dividing: count)
    }
    #expect(throws: Ratio<A, B>.Error.negativeFactor) {
        try Ratio<A, B>.negative(magnitude(1)).quotientAndRemainder(dividing: count)
    }
}

@Test func `cardinal quotient rejects a fractional factor as nonintegral`() throws {
    let count = Tagged<B, Cardinal>(_unchecked: Cardinal.one)
    let half = try Ratio<A, B>(numerator: 1, denominator: 2)
    #expect(throws: Ratio<A, B>.Error.nonintegralFactor) {
        try half.quotientAndRemainder(dividing: count)
    }
}

@Test func `tagged cardinal scaling changes domain`() throws {
    let count = Tagged<A, Cardinal>(_unchecked: Cardinal(7))
    let result: Tagged<B, Cardinal> = try Ratio<A, B>.positive(magnitude(3)).multiply.exact(
        by: count
    )
    #expect(result.underlying == Cardinal(21))
}

@Test func `custom cardinal carriers scale in both operator directions`() throws {
    let count = Count<A>(Cardinal(7))
    let ratio = Ratio<A, B>.positive(magnitude(3))
    let exact: Tagged<B, Cardinal> = try ratio.multiply.exact(by: count)
    let forward: Tagged<B, Cardinal> = try ratio * count
    let reverse: Tagged<B, Cardinal> = try count * ratio
    #expect(exact.underlying == Cardinal(21))
    #expect(forward == exact)
    #expect(reverse == exact)
}

@Test func `negative ratio accepts zero Cardinal and rejects nonzero Cardinal`() throws {
    let ratio = Ratio<A, B>.negative(magnitude(.max))
    let zero = Count<A>(Cardinal.zero)
    let one = Count<A>(Cardinal.one)
    #expect(try ratio.multiply.exact(by: zero).underlying == Cardinal.zero)
    #expect(try (ratio * zero).underlying == Cardinal.zero)
    #expect(try (zero * ratio).underlying == Cardinal.zero)
    #expect(throws: Ratio<A, B>.Error.negativeFactor) {
        try ratio.multiply.exact(by: one)
    }
}

@Test func `cardinal scaling supports full width and detects overflow`() throws {
    let maximum = Count<A>(Cardinal.max)
    let identity = Ratio<A, B>.positive(magnitude(1))
    #expect(try identity.multiply.exact(by: maximum).underlying == .max)
    #expect(throws: Ratio<A, B>.Error.overflow) {
        try Ratio<A, B>.positive(magnitude(2)).multiply.exact(by: maximum)
    }
}

@Test func `integer conversion is exact`() throws {
    #expect(try Ratio<A, B>(Int.min).integer(as: Int.self) == Int.min)
    #expect(throws: Ratio<A, B>.Error.unrepresentable) {
        try Ratio<A, B>.positive(magnitude(.max)).integer(as: Int.self)
    }
    #expect(throws: Ratio<A, B>.Error.unrepresentable) {
        try Ratio<A, B>(-1 as Int).integer(as: UInt.self)
    }
    #expect(throws: Ratio<A, B>.Error.inexact) {
        try Ratio<A, B>(numerator: 1, denominator: 2).integer(as: Int.self)
    }
}

@Test func `a ratio of a domain to itself can be written as an integer`() {
    let ratio: Ratio<A, A> = 3
    #expect(ratio == Ratio<A, A>(3))
}

@Test func `a ratio describes its domains and value`() {
    #expect(Ratio<A, B>(Rational(3)).description == "Ratio<A, B>(\(Rational(3)))")
}

@Test func `applying a ratio to a rational multiplies it`() throws {
    let half = try Ratio<A, B>(numerator: 1, denominator: 2)
    #expect(try half.applying(to: Rational(6)) == Rational(3))
}

@Test func `applying a ratio to a tagged integer changes its domain`() throws {
    let result = try Ratio<A, B>(Rational(3)).applying(to: Tagged<A, Int128>(_unchecked: 4))
    #expect(result.underlying == 12)
}
