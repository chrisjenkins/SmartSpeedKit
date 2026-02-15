import Foundation

public struct SmartSpeedAnalysis: Codable, Sendable, Equatable {
    public let duration: TimeInterval
    public let gaps: [CompressibleGap]

    public init(duration: TimeInterval, gaps: [CompressibleGap]) {
        self.duration = duration
        self.gaps = gaps
    }
}
