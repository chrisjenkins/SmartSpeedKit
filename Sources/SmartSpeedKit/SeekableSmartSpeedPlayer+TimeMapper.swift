import Foundation

public extension SeekableSmartSpeedPlayer {
    /// Builds a time mapper for the currently loaded audio.
    func makeTimeMapper() -> SmartSpeedTimeMapper? {
        guard let file else { return nil }
        return SmartSpeedTimeMapper(
            segments: segments,
            sampleRate: file.processingFormat.sampleRate
        )
    }
}
