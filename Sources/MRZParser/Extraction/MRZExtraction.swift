public struct MRZExtraction<T: MRZElementLabel> {
    public let text: String
    public let label: T?
    public let range: ClosedRange<Int>

    public init(text: String, label: T?, range: ClosedRange<Int>) {
        self.text = text
        self.label = label
        self.range = range
    }
}
