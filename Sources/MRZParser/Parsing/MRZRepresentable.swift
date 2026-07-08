public protocol MRZRepresentable {
    associatedtype T: Sendable & Equatable & Identifiable
    init(extractions: [[MRZExtraction<T>]]) throws
}
