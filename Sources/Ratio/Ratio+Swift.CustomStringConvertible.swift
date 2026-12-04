extension Ratio: Swift::CustomStringConvertible {
    public var description: String { "Ratio<\(From.self), \(To.self)>(\(value))" }
}
