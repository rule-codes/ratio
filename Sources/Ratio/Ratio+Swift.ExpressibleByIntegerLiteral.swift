extension Ratio: Swift::ExpressibleByIntegerLiteral where From == To {
    @_disfavoredOverload
    public init(integerLiteral value: Int) { self.init(value) }
}
