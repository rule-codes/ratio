#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Difference
    import Ratio
    import Rational
    import Tagged
    import Testing

    extension Allocations {
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let rational: Rational = Self.fraction(3, 4)
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let ratio: Ratio<Swift.Int, Swift.Int> = Ratio(Self.fraction(3, 4))
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let other: Ratio<Swift.Int, Swift.Int> = Ratio(Self.fraction(8, 3))
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let count: Swift.Int128 = 8
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let tagged: Tagged<Swift.Int, Rational> = Tagged(_unchecked: Self.fraction(5, 6))
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let taggedCount: Tagged<Swift.Int, Swift.Int128> = 8
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let numerator: Swift.UInt128 = 6
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let denominator: Swift.UInt128 = 8
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let three: Swift.Int = 3
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let whole: Ratio<Swift.Int, Swift.Int> = Ratio(Rational(3))

        static func fraction(_ numerator: Swift.UInt128, _ denominator: Swift.UInt128) -> Rational {
            do throws(Rational.Error) {
                return try Rational(numerator: numerator, denominator: denominator)
            } catch {
                preconditionFailure("\(numerator)/\(denominator) is a fraction")
            }
        }

        @Test
        func `*(_:_:) multiplies two rationals`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; the product reduces by greatest common divisors.
            Self.record("*(_:_:)", expected: 11) {
                Benchmark.consume(Self.ratio * Self.other)
            }
        }

        @Test
        func `Ratio.composed(with:) multiplies two rationals`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; the product reduces by greatest common divisors.
            Self.record("Ratio.composed(with:)", expected: 11) {
                do throws(Ratio<Swift.Int, Swift.Int>.Error) {
                    Benchmark.consume(try Self.ratio.composed(with: Self.other))
                } catch {}
            }
        }

        @Test
        func `Ratio.applying(to:) multiplies a rational`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; the product reduces by greatest common divisors.
            Self.record("Ratio.applying(to: Rational)", expected: 21) {
                do throws(Ratio<Swift.Int, Swift.Int>.Error) {
                    Benchmark.consume(try Self.ratio.applying(to: Self.rational))
                } catch {}
            }
        }

        @Test
        func `Ratio.applying(to:) multiplies a count and converts back`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; the count becomes a rational, is multiplied and converted back.
            Self.record("Ratio.applying(to: Int128)", expected: 13) {
                do throws(Ratio<Swift.Int, Swift.Int>.Error) {
                    Benchmark.consume(try Self.ratio.applying(to: Self.count))
                } catch {}
            }
        }

        @Test
        func `Ratio.applying(to:) multiplies a tagged rational`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; the product reduces by greatest common divisors.
            Self.record("Ratio.applying(to: Tagged<From, Rational>)", expected: 19) {
                do throws(Ratio<Swift.Int, Swift.Int>.Error) {
                    Benchmark.consume(try Self.ratio.applying(to: Self.tagged))
                } catch {}
            }
        }

        @Test
        func `Ratio.applying(to:) multiplies a tagged count and converts back`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; the count becomes a rational, is multiplied and converted back.
            Self.record("Ratio.applying(to: Tagged<From, Int128>)", expected: 13) {
                do throws(Ratio<Swift.Int, Swift.Int>.Error) {
                    Benchmark.consume(try Self.ratio.applying(to: Self.taggedCount))
                } catch {}
            }
        }

        @Test
        func `Ratio.description writes both type names and the fraction`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; its decimal text and the names of both types are strings.
            Self.record("Ratio.description", expected: 8) {
                Benchmark.consume(Self.ratio.description)
            }
        }

        @Test
        func `Ratio.identity keeps the rational one`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; one is one word on the heap.
            Self.record("Ratio.identity", expected: 1) {
                Benchmark.consume(Ratio<Swift.Int, Swift.Int>.identity)
            }
        }

        @Test
        func `Ratio.negate keeps the rational minus one`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; minus one is one word on the heap.
            Self.record("Ratio.negate", expected: 1) {
                Benchmark.consume(Ratio<Swift.Int, Swift.Int>.negate)
            }
        }

        @Test
        func `Ratio.zero keeps the rational zero`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; its denominator one is one word on the heap.
            Self.record("Ratio.zero", expected: 1) {
                Benchmark.consume(Ratio<Swift.Int, Swift.Int>.zero)
            }
        }

        @Test
        func `Ratio.init(_:) converts an integer`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; the integer and the denominator one are each one word on the heap.
            Self.record("Ratio.init(_: T)", expected: 2) {
                Benchmark.consume(Ratio<Swift.Int, Swift.Int>(Self.three))
            }
        }

        @Test
        func `Ratio.init(numerator:denominator:polarity:) reduces the fraction`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; the fraction reduces by its greatest common divisor.
            Self.record("Ratio.init(numerator:denominator:polarity:)", expected: 7) {
                do throws(Ratio<Swift.Int, Swift.Int>.Error) {
                    Benchmark.consume(try Ratio<Swift.Int, Swift.Int>(numerator: Self.numerator, denominator: Self.denominator))
                } catch {}
            }
        }

        @Test
        func `Ratio.magnitude keeps the absolute rational`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; the magnitude checks its rational against zero.
            Self.record("Ratio.magnitude", expected: 3) {
                Benchmark.consume(Self.ratio.magnitude)
            }
        }

        @Test
        func `Ratio.integer(as:) converts an integral rational`() {
            Self.record("Ratio.integer(as:)", expected: 0) {
                do throws(Ratio<Swift.Int, Swift.Int>.Error) {
                    Benchmark.consume(try Self.whole.integer(as: Swift.Int.self))
                } catch {}
            }
        }
        @Test
        func `Ratio.init(_:) keeps the rational it is given`() {
            Self.record("Ratio.init(_: Rational)", expected: 0) {
                Benchmark.consume(Ratio<Swift.Int, Swift.Int>(Self.rational))
            }
        }

        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let taggedCardinal: Tagged<Swift.Int, Cardinal> = Tagged(_unchecked: Cardinal(UInt(4)))
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let taggedDifference: Tagged<Swift.Int, Difference> = Tagged(-4)

        @Test
        func `Ratio.applying(to: Input) scales a tagged cardinal`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; the count is multiplied and converted back.
            Self.record("Ratio.applying(to: Input)", expected: 13) {
                do throws(Ratio<Swift.Int, Swift.Int>.Error) {
                    Benchmark.consume(try Self.ratio.applying(to: Self.taggedCardinal))
                } catch {}
            }
        }

        @Test
        func `Ratio.applying(to: Input) scales a tagged difference`() {
            // CEILING: a ratio is a rational, whose arbitrary-precision integers keep their words on the heap; the offset is multiplied and converted back.
            Self.record("Ratio.applying(to: Input)", expected: 13) {
                do throws(Ratio<Swift.Int, Swift.Int>.Error) {
                    Benchmark.consume(try Self.ratio.applying(to: Self.taggedDifference))
                } catch {}
            }
        }

        @Test
        func `Property.exact(by: Input) scales a tagged cardinal`() {
            // CEILING: the property forwards to the ratio, whose arbitrary-precision integers keep their words on the heap.
            Self.record("Property.exact(by: Input)", expected: 13) {
                do throws(Ratio<Swift.Int, Swift.Int>.Error) {
                    Benchmark.consume(try Self.ratio.multiply.exact(by: Self.taggedCardinal) as Tagged<Swift.Int, Cardinal>)
                } catch {}
            }
        }

        @Test
        func `Property.exact(by: Input) scales a tagged difference`() {
            // CEILING: the property forwards to the ratio, whose arbitrary-precision integers keep their words on the heap.
            Self.record("Property.exact(by: Input)", expected: 13) {
                do throws(Ratio<Swift.Int, Swift.Int>.Error) {
                    Benchmark.consume(try Self.ratio.multiply.exact(by: Self.taggedDifference) as Tagged<Swift.Int, Difference>)
                } catch {}
            }
        }

        @Test
        func `Property.exact(by: Ratio<B, C>) composes two ratios`() {
            // CEILING: the property forwards to the ratio, whose arbitrary-precision integers keep their words on the heap.
            Self.record("Property.exact(by: Ratio<B, C>)", expected: 11) {
                do throws(Ratio<Swift.Int, Swift.Int>.Error) {
                    Benchmark.consume(try Self.ratio.multiply.exact(by: Self.other))
                } catch {}
            }
        }
    }
#endif
