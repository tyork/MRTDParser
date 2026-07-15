import MRZParsingUtilities

/// Conforming types can construct themselves given a collection of extracted and labelled elements from an MRZ.
public protocol MRTDMRZConvertible {
    init(extractions: MRZExtractionCollection<MRTDElementLabel>) throws
}
