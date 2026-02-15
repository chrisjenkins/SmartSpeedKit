import AVFoundation
import Foundation

public final class SeekableSmartSpeedPlayer {
    let engine = AVAudioEngine()
    let player = AVAudioPlayerNode()
    let timePitch = AVAudioUnitTimePitch()

    // Optional DSP chain for spoken-word enhancement
    fileprivate var _voiceEnhancementChain: VoiceEnhancementChain?

    fileprivate var file: AVAudioFile?
    fileprivate var segments: [PlaybackSegment] = []
    private var scheduledSegmentIndex: Int = 0

    public var speechRate: Float = 1.0
    public var gapRate: Float = 2.4

    private let queue = DispatchQueue(label: "SmartSpeedKit.player")

    public init() {}

    // MARK: Setup

    public func prepare() throws {
        engine.attach(player)
        engine.attach(timePitch)

        engine.connect(player, to: timePitch, format: nil)
        engine.connect(timePitch, to: engine.mainMixerNode, format: nil)

        try engine.start()
    }

    public func load(file: AVAudioFile, analysis: SmartSpeedAnalysis) {
        self.file = file
        segments = SegmentBuilder.buildSegments(
            file: file,
            analysis: analysis,
            speechRate: speechRate,
            gapRate: gapRate
        )
        scheduledSegmentIndex = 0
    }

    // MARK: Playback

    public func play() {
        queue.async {
            guard self.file != nil else { return }

            if !self.player.isPlaying {
                if self.player.lastRenderTime == nil {
                    self.scheduleFromCurrentIndex()
                }
                self.player.play()
            }
        }
    }

    public func pause() {
        queue.async { self.player.pause() }
    }

    public func stop() {
        queue.async {
            self.player.stop()
            self.scheduledSegmentIndex = 0
        }
    }

    public func seek(to time: TimeInterval) {
        queue.async {
            guard self.file != nil else { return }

            self.player.stop()
            self.scheduledSegmentIndex = self.indexForTime(time)
            self.scheduleFromCurrentIndex()
            self.player.play()
        }
    }

    // MARK: Scheduling

    private func scheduleFromCurrentIndex() {
        guard let file else { return }
        guard scheduledSegmentIndex < segments.count else { return }

        player.stop()

        var idx = scheduledSegmentIndex
        timePitch.rate = segments[idx].rate

        while idx < segments.count {
            let seg = segments[idx]
            let nextIndex = idx + 1

            player.scheduleSegment(
                file,
                startingFrame: seg.startFrame,
                frameCount: seg.frameCount,
                at: nil
            ) { [weak self] in
                guard let self else { return }
                self.queue.async {
                    self.scheduledSegmentIndex = min(nextIndex, self.segments.count)

                    if nextIndex < self.segments.count {
                        self.timePitch.rate = self.segments[nextIndex].rate
                    }
                }
            }

            idx += 1
        }
    }

    // MARK: Binary search seek helper

    private func indexForTime(_ time: TimeInterval) -> Int {
        if segments.isEmpty { return 0 }
        if time <= segments[0].startTime { return 0 }
        if time >= segments.last!.startTime { return segments.count - 1 }

        var lo = 0
        var hi = segments.count - 1

        while lo <= hi {
            let mid = (lo + hi) / 2
            let midTime = segments[mid].startTime
            let nextTime = (mid + 1 < segments.count) ? segments[mid + 1].startTime : .infinity

            if time >= midTime && time < nextTime { return mid }

            if time < midTime {
                hi = mid - 1
            } else {
                lo = mid + 1
            }
        }

        return max(0, min(segments.count - 1, lo))
    }
}
