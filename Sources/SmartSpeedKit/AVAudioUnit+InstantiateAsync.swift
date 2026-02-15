import AVFoundation
import Foundation

private extension AVAudioUnit {
    static func instantiateAsync(description: AudioComponentDescription) async throws -> AVAudioUnit {
        try await withCheckedThrowingContinuation { cont in
            Self.instantiate(with: description, options: []) { unit, error in
                if let error {
                    cont.resume(throwing: error)
                    return
                }
                guard let unit else {
                    cont.resume(throwing: NSError(domain: "SmartSpeedKit", code: -10))
                    return
                }
                cont.resume(returning: unit)
            }
        }
    }
}
