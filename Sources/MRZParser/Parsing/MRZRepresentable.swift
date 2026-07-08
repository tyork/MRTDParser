public protocol MRZRepresentable<T> {
    associatedtype T: MRZElementLabel
    init(extractions: MRZExtractionCollection<T>) throws
}
