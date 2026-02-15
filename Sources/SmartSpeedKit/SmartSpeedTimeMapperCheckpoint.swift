import Foundation

extension SmartSpeedTimeMapper {
    struct Checkpoint: Sendable {
        let originalTime: TimeInterval
        let elapsedTime: TimeInterval
        let rate: Float
        let duration: TimeInterval
    }
}
