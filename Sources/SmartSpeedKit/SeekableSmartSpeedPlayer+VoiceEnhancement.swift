import AVFoundation
import Foundation

public extension SeekableSmartSpeedPlayer {
    /// Enables voice enhancement by inserting EQ + Dynamics Processor into the engine graph.
    ///
    /// Call this after `prepare()` (engine created) but before starting playback, or while stopped.
    /// If the engine is currently running, this method stops and restarts it.
    @discardableResult
    func enableVoiceEnhancement() async throws -> VoiceEnhancementChain {
        // Stop engine if needed to safely rewire graph.
        if engine.isRunning {
            engine.stop()
        }

        // Detach any prior chain nodes.
        if let existing = _voiceEnhancementChain {
            engine.detach(existing.eq)
            engine.detach(existing.dynamics)
        }

        let chain = try await VoiceEnhancementChain()
        _voiceEnhancementChain = chain

        engine.attach(chain.eq)
        engine.attach(chain.dynamics)

        // Reconnect graph:
        // player -> timePitch -> EQ -> dynamics -> mainMixer
        engine.disconnectNodeOutput(player)
        engine.disconnectNodeOutput(timePitch)
        engine.disconnectNodeOutput(chain.eq)
        engine.disconnectNodeOutput(chain.dynamics)

        engine.connect(player, to: timePitch, format: nil)
        engine.connect(timePitch, to: chain.eq, format: nil)
        engine.connect(chain.eq, to: chain.dynamics, format: nil)
        engine.connect(chain.dynamics, to: engine.mainMixerNode, format: nil)

        try engine.start()
        return chain
    }
}
