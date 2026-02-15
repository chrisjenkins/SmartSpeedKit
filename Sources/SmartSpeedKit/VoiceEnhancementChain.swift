import AudioToolbox
import AVFoundation

/// A voice-enhancement DSP chain using only Apple's publicly documented APIs.
///
/// Playback graph (typical):
///   timePitch -> EQ -> DynamicsProcessor(AU) -> output
///
/// Notes:
/// - The dynamics stage is Apple's built-in `kAudioUnitSubType_DynamicsProcessor`,
///   instantiated via `AVAudioUnit.instantiate`.
/// - Parameter tuning uses the documented `kDynamicsProcessorParam_*` constants.
public final class VoiceEnhancementChain {
    public let eq: AVAudioUnitEQ
    public let dynamics: AVAudioUnitEffect

    /// Instantiate the chain (async because Audio Units are instantiated asynchronously).
    public init(
        eqPreset: EQPreset = .spokenWord,
        dynamicsPreset: DynamicsPreset = .spokenWord
    ) async throws {
        eq = AVAudioUnitEQ(numberOfBands: 3)
        eqPreset.apply(to: eq)

        let desc = AudioComponentDescription(
            componentType: kAudioUnitType_Effect,
            componentSubType: kAudioUnitSubType_DynamicsProcessor,
            componentManufacturer: kAudioUnitManufacturer_Apple,
            componentFlags: 0,
            componentFlagsMask: 0
        )

        dynamics = try await AVAudioUnitEffect.instantiateAsync(description: desc) as! AVAudioUnitEffect
        dynamicsPreset.apply(to: dynamics)
    }
}
