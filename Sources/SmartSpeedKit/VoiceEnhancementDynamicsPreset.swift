import AudioToolbox
import AVFoundation

public extension VoiceEnhancementChain {
    enum DynamicsPreset: Sendable {
        /// Spoken-word leveling + soft limiting.
        case spokenWord

        func apply(to unit: AVAudioUnitEffect) {
            guard let tree = unit.auAudioUnit.parameterTree else { return }

            // Helper: set by address (AudioUnitParameterID -> AUParameterAddress)
            func set(_ id: AudioUnitParameterID, _ value: AUValue) {
                let address = AUParameterAddress(id)
                guard let param = tree.parameter(withAddress: address) else { return }
                param.value = value
            }

            // These parameter IDs are documented by Apple for the Dynamics Processor unit.
            // Ranges/behavior vary by unit; these values are a conservative spoken-word preset.
            set(kDynamicsProcessorParam_Threshold, -20) // dB
            set(kDynamicsProcessorParam_HeadRoom, 5) // dB (lower = stronger compression)
            set(kDynamicsProcessorParam_AttackTime, 0.003) // seconds
            set(kDynamicsProcessorParam_ReleaseTime, 0.08) // seconds
            set(kDynamicsProcessorParam_OverallGain, 5) // dB makeup

            // Leave expansion/gate defaults unless you explicitly want noise gating.
        }
    }
}
