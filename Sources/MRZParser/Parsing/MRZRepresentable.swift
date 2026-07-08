public protocol MRZRepresentable {
    associatedtype T: MRZElementLabel
    init(extractions: MRZExtractionCollection<T>) throws
}
