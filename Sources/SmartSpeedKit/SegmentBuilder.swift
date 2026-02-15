import AVFoundation
import Foundation

public enum SegmentBuilder {
    public static func buildSegments(
        file: AVAudioFile,
        analysis: SmartSpeedAnalysis,
        speechRate: Float,
        gapRate: Float
    ) -> [PlaybackSegment] {
        let sr = file.processingFormat.sampleRate
        let totalFrames = file.length

        func frame(_ t: TimeInterval) -> AVAudioFramePosition {
            AVAudioFramePosition((t * sr).rounded())
        }

        var segments: [PlaybackSegment] = []
        var cursorTime: TimeInterval = 0

        for gap in analysis.gaps {
            if gap.start > cursorTime {
                let sT = cursorTime
                let eT = gap.start
                let sF = frame(sT)
                let eF = frame(eT)
                let count = AVAudioFrameCount(max(0, eF - sF))

                if count > 0 {
                    segments.append(.init(
                        startFrame: sF,
                        frameCount: count,
                        rate: speechRate,
                        startTime: sT
                    ))
                }
            }

            let gST = gap.start
            let gET = gap.end
            let gSF = frame(gST)
            let gEF = frame(gET)
            let gCount = AVAudioFrameCount(max(0, gEF - gSF))

            if gCount > 0 {
                segments.append(.init(
                    startFrame: gSF,
                    frameCount: gCount,
                    rate: gapRate,
                    startTime: gST
                ))
            }

            cursorTime = gap.end
        }

        let endTime = min(analysis.duration, TimeInterval(totalFrames) / sr)

        if cursorTime < endTime {
            let sT = cursorTime
            let eT = endTime
            let sF = frame(sT)
            let eF = frame(eT)
            let count = AVAudioFrameCount(max(0, eF - sF))

            if count > 0 {
                segments.append(.init(
                    startFrame: sF,
                    frameCount: count,
                    rate: speechRate,
                    startTime: sT
                ))
            }
        }

        return segments
    }
}
