import AVFoundation

public extension VoiceEnhancementChain {
    enum EQPreset: Sendable {
        /// Tuned for podcasts/audiobooks.
        case spokenWord

        func apply(to eq: AVAudioUnitEQ) {
            // High-pass to remove rumble
            let hp = eq.bands[0]
            hp.filterType = .highPass
            hp.frequency = 90
            hp.bandwidth = 0.5
            hp.bypass = false

            // Reduce low-mid muddiness
            let mud = eq.bands[1]
            mud.filterType = .parametric
            mud.frequency = 250
            mud.gain = -4
            mud.bandwidth = 0.7
            mud.bypass = false

            // Presence boost for intelligibility
            let presence = eq.bands[2]
            presence.filterType = .parametric
            presence.frequency = 3500
            presence.gain = 5
            presence.bandwidth = 0.8
            presence.bypass = false
        }
    }
}
