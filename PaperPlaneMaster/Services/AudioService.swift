import Foundation
import AVFoundation

final class AudioService {
    static let shared = AudioService()

    private var bgmPlayer: AVAudioPlayer?
    private var effectPlayers: [AVAudioPlayer] = []
    private let maxEffectPlayers = 5

    var isSoundEnabled = true
    var isMusicEnabled = true

    private init() {
        setupAudioSession()
    }

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Audio session setup failed: \(error)")
        }
    }

    func playBGM(named filename: String) {
        guard isMusicEnabled else { return }
        bgmPlayer?.stop()

        guard let url = Bundle.main.url(forResource: filename, withExtension: nil) else { return }
        do {
            bgmPlayer = try AVAudioPlayer(contentsOf: url)
            bgmPlayer?.numberOfLoops = -1
            bgmPlayer?.volume = 0.5
            bgmPlayer?.play()
        } catch {
            print("BGM playback failed: \(error)")
        }
    }

    func stopBGM() {
        bgmPlayer?.stop()
        bgmPlayer = nil
    }

    func playEffect(named filename: String, volume: Float = 1.0) {
        guard isSoundEnabled else { return }

        effectPlayers.removeAll { !$0.isPlaying }
        guard effectPlayers.count < maxEffectPlayers else { return }

        guard let url = Bundle.main.url(forResource: filename, withExtension: nil) else { return }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = volume
            player.play()
            effectPlayers.append(player)
        } catch {
            print("Sound effect playback failed: \(error)")
        }
    }

    func playLaunchSound() {
        playEffect(named: "launch.wav", volume: 0.8)
    }

    func playSuccessSound() {
        playEffect(named: "success.wav", volume: 1.0)
    }

    func playFailSound() {
        playEffect(named: "fail.wav", volume: 0.7)
    }

    func playCoinSound() {
        playEffect(named: "coin.wav", volume: 0.6)
    }

    func playButtonTap() {
        playEffect(named: "tap.wav", volume: 0.4)
    }
}
