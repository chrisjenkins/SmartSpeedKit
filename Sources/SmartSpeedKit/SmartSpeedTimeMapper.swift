import Foundation

/// Provides bidirectional mapping between original timeline time
/// and smart-speed playback elapsed time.
///
/// This is required for UI progress, resume positions, lock-screen,
/// and CarPlay scrubbing.
public struct SmartSpeedTimeMapper: Sendable {
    /// Cumulative mapping checkpoints.
    /// Each entry represents the start of a playback segment.
    private let checkpoints: [Checkpoint]

    // MARK: Init

    public init(segments: [PlaybackSegment], sampleRate: Double) {
        var cps: [Checkpoint] = []

        var elapsed: TimeInterval = 0

        for seg in segments {
            let duration = TimeInterval(seg.frameCount) / sampleRate

            cps.append(.init(
                originalTime: seg.startTime,
                elapsedTime: elapsed,
                rate: seg.rate,
                duration: duration
            ))

            // elapsed increases by compressed duration
            elapsed += duration / Double(seg.rate)
        }

        checkpoints = cps
    }

    // MARK: Original -> Elapsed

    /// Converts original timeline seconds to smart-speed elapsed time.
    public func elapsedTime(forOriginalTime time: TimeInterval) -> TimeInterval {
        guard let cp = checkpoint(containingOriginal: time) else { return 0 }

        let delta = time - cp.originalTime
        let compressed = delta / Double(cp.rate)

        return cp.elapsedTime + compressed
    }

    // MARK: Elapsed -> Original

    /// Converts smart-speed elapsed time back to original timeline seconds.
    public func originalTime(forElapsedTime time: TimeInterval) -> TimeInterval {
        guard let cp = checkpoint(containingElapsed: time) else { return 0 }

        let delta = time - cp.elapsedTime
        let expanded = delta * Double(cp.rate)

        return cp.originalTime + expanded
    }

    // MARK: Binary search helpers

    private func checkpoint(containingOriginal time: TimeInterval) -> Checkpoint? {
        guard !checkpoints.isEmpty else { return nil }

        var lo = 0
        var hi = checkpoints.count - 1

        while lo <= hi {
            let mid = (lo + hi) / 2
            let cp = checkpoints[mid]

            let nextOriginal = (mid + 1 < checkpoints.count)
                ? checkpoints[mid + 1].originalTime
                : .infinity

            if time >= cp.originalTime, time < nextOriginal {
                return cp
            }

            if time < cp.originalTime {
                hi = mid - 1
            } else {
                lo = mid + 1
            }
        }

        return checkpoints.last
    }

    private func checkpoint(containingElapsed time: TimeInterval) -> Checkpoint? {
        guard !checkpoints.isEmpty else { return nil }

        var lo = 0
        var hi = checkpoints.count - 1

        while lo <= hi {
            let mid = (lo + hi) / 2
            let cp = checkpoints[mid]

            let nextElapsed = (mid + 1 < checkpoints.count)
                ? checkpoints[mid + 1].elapsedTime
                : .infinity

            if time >= cp.elapsedTime, time < nextElapsed {
                return cp
            }

            if time < cp.elapsedTime {
                hi = mid - 1
            } else {
                lo = mid + 1
            }
        }

        return checkpoints.last
    }
}
