import AVFoundation
import Foundation

public struct PlaybackSegment: Sendable, Equatable {
    public let startFrame: AVAudioFramePosition
    public let frameCount: AVAudioFrameCount
    public let rate: Float
    public let startTime: TimeInterval

    public init(
        startFrame: AVAudioFramePosition,
        frameCount: AVAudioFrameCount,
        rate: Float,
        startTime: TimeInterval
    ) {
        self.startFrame = startFrame
        self.frameCount = frameCount
        self.rate = rate
        self.startTime = startTime
    }
}
