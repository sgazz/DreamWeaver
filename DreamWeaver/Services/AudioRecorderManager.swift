import Foundation
import AVFoundation
import Observation

enum AudioRecorderError: Error {
    case permissionDenied
    case setupFailed
    case notRecording
    case alreadyRecording
}

@Observable
final class AudioRecorderManager {
    private var audioRecorder: AVAudioRecorder?
    private var timer: Timer?

    var isRecording = false
    var recordingTime: TimeInterval = 0
    var audioLevels: [Float] = Array(repeating: 0.0, count: 20)

    var formattedTime: String {
        let minutes = Int(recordingTime) / 60
        let seconds = Int(recordingTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    func requestPermission() async -> Bool {
        let status = AVAudioApplication.shared.recordPermission
        switch status {
        case .denied:
            return false
        case .granted:
            return true
        case .undetermined:
            return await AVAudioApplication.requestRecordPermission()
        @unknown default:
            return false
        }
    }

    func startRecording() throws {
        guard !isRecording else { throw AudioRecorderError.alreadyRecording }

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try session.setActive(true)

        let url = getDocumentsDirectory().appendingPathComponent("\(UUID().uuidString).m4a")

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        audioRecorder = try AVAudioRecorder(url: url, settings: settings)
        audioRecorder?.isMeteringEnabled = true
        audioRecorder?.record()

        isRecording = true
        recordingTime = 0
        audioLevels = Array(repeating: 0.0, count: 20)

        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.updateMeters()
        }
    }

    func stopRecording() -> URL? {
        guard isRecording else { return nil }

        timer?.invalidate()
        timer = nil
        audioRecorder?.stop()

        let url = audioRecorder?.url

        audioRecorder = nil
        isRecording = false
        recordingTime = 0
        audioLevels = Array(repeating: 0.0, count: 20)

        return url
    }

    private func updateMeters() {
        guard let recorder = audioRecorder else { return }
        recorder.updateMeters()

        let level = recorder.averagePower(forChannel: 0)
        let normalized = max(0.0, (level + 60) / 60)

        audioLevels.removeFirst()
        audioLevels.append(normalized)

        recordingTime += 0.05
    }

    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
