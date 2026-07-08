public struct MRZExtraction<T: Sendable & Identifiable> {
    public let text: String
    public let label: T?

    public init(text: String, label: T?) {
        self.text = text
        self.label = label
    }
}

