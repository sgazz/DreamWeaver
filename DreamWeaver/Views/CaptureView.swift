import SwiftUI
import SwiftData

struct CaptureView: View {
    let reconstructionService: DreamReconstructionService

    @Environment(\.modelContext) private var modelContext
    @State private var dreamText: String = ""
    @State private var selectedMode: ReconstructionMode = .realistic
    @State private var isReconstructing: Bool = false
    @State private var showResult: Bool = false
    @State private var reconstructionResult: String? = nil
    @State private var errorMessage: String? = nil
    @State private var audioRecorder = AudioRecorderManager()
    @State private var recordedAudioURL: URL? = nil
    @State private var showPermissionAlert: Bool = false

    private var canReconstruct: Bool {
        !dreamText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                header
                modeSelector
                voiceRecorderSection
                textInputArea
                if canReconstruct {
                    reconstructButton
                }
                Spacer(minLength: 40)
            }
            .padding(.horizontal)
            .padding(.top, 20)
        }
        .sheet(isPresented: $showResult) {
            if let result = reconstructionResult {
                ReconstructionModal(
                    fragments: dreamText,
                    reconstruction: result,
                    mode: selectedMode,
                    onSave: saveDream,
                    onDiscard: discardReconstruction
                )
            }
        }
        .alert("Error", isPresented: .constant(errorMessage != nil)) {
            Button("OK") { errorMessage = nil }
        } message: {
            if let msg = errorMessage {
                Text(msg)
            }
        }
        .alert("Microphone Access Required", isPresented: $showPermissionAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please enable microphone access in Settings to record your dream voice notes.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("DreamWeaver")
                .font(.system(size: 32, weight: .bold, design: .serif))
                .foregroundStyle(.white)
            Text("Neural Dream Archive")
                .font(.system(size: 14, weight: .light))
                .foregroundStyle(Color.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var modeSelector: some View {
        HStack(spacing: 12) {
            ForEach(ReconstructionMode.allCases) { mode in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedMode = mode
                        HapticFeedbackManager.light()
                    }
                } label: {
                    Text(mode.rawValue)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(selectedMode == mode ? .black : .white)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .background(
                            selectedMode == mode
                                ? AnyView(DreamGradient.neonCyan)
                                : AnyView(Color.glassWhite)
                        )
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(
                                    selectedMode == mode ? Color.neonCyan : Color.glassBorder,
                                    lineWidth: 1
                                )
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var voiceRecorderSection: some View {
        VStack(spacing: 12) {
            if audioRecorder.isRecording {
                waveformVisualizer
                Text(audioRecorder.formattedTime)
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .foregroundStyle(Color.neonCyan)
            }

            Button {
                toggleRecording()
            } label: {
                ZStack {
                    Circle()
                        .fill(audioRecorder.isRecording ? Color.red.opacity(0.8) : Color.neonCyan.opacity(0.8))
                        .frame(width: 72, height: 72)

                    if audioRecorder.isRecording {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(.white)
                            .frame(width: 24, height: 24)
                    } else {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.black)
                    }
                }
            }
            .buttonStyle(.plain)
            .overlay(
                Circle()
                    .stroke(audioRecorder.isRecording ? Color.red : Color.neonCyan, lineWidth: 2)
                    .frame(width: 84, height: 84)
                    .scaleEffect(audioRecorder.isRecording ? 1.15 : 1.0)
                    .opacity(audioRecorder.isRecording ? 0.5 : 1.0)
                    .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: audioRecorder.isRecording)
            )

            if recordedAudioURL != nil && !audioRecorder.isRecording {
                Text("Voice note captured")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.neonCyan)
            }
        }
    }

    private var waveformVisualizer: some View {
        HStack(spacing: 3) {
            ForEach(audioRecorder.audioLevels.indices, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.neonCyan)
                    .frame(width: 4)
                    .frame(height: max(4, CGFloat(audioRecorder.audioLevels[index]) * 50))
                    .animation(.easeInOut(duration: 0.05), value: audioRecorder.audioLevels[index])
            }
        }
        .frame(height: 50)
        .padding(.horizontal, 20)
    }

    private var textInputArea: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $dreamText)
                .font(.system(size: 16, weight: .light))
                .foregroundStyle(.white)
                .padding(12)
                .frame(minHeight: 180)
                .scrollContentBackground(.hidden)
                .glass()

            if dreamText.isEmpty {
                Text("or type your dream fragments...")
                    .font(.system(size: 16, weight: .light))
                    .foregroundStyle(Color.textSecondary)
                    .padding(.top, 20)
                    .padding(.leading, 20)
                    .allowsHitTesting(false)
            }
        }
    }

    private var reconstructButton: some View {
        Button {
            HapticFeedbackManager.medium()
            performReconstruction()
        } label: {
            HStack(spacing: 8) {
                if isReconstructing {
                    ProgressView()
                        .tint(.black)
                    Text("Reconstructing...")
                } else {
                    Image(systemName: "sparkles")
                    Text("Reconstruct Dream")
                }
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(.black)
        }
        .buttonStyle(GlowButtonStyle(color: .neonCyan))
        .disabled(isReconstructing)
        .opacity(isReconstructing ? 0.7 : 1)
        .shimmer()
    }

    private func toggleRecording() {
        if audioRecorder.isRecording {
            if let url = audioRecorder.stopRecording() {
                recordedAudioURL = url
                HapticFeedbackManager.success()
            }
        } else {
            Task {
                let granted = await audioRecorder.requestPermission()
                if granted {
                    do {
                        try audioRecorder.startRecording()
                        HapticFeedbackManager.heavy()
                    } catch {
                        errorMessage = "Failed to start recording."
                    }
                } else {
                    showPermissionAlert = true
                }
            }
        }
    }

    private func performReconstruction() {
        isReconstructing = true
        reconstructionResult = nil
        errorMessage = nil

        Task {
            do {
                let result = try await reconstructionService.reconstruct(
                    fragments: dreamText,
                    mode: selectedMode
                )
                await MainActor.run {
                    reconstructionResult = result
                    isReconstructing = false
                    showResult = true
                    HapticFeedbackManager.success()
                }
            } catch {
                await MainActor.run {
                    isReconstructing = false
                    errorMessage = "Failed to reconstruct dream. Please try again."
                    HapticFeedbackManager.error()
                }
            }
        }
    }

    private func saveDream() {
        guard let result = reconstructionResult else { return }
        let title = dreamText
            .components(separatedBy: .whitespacesAndNewlines)
            .prefix(6)
            .joined(separator: " ")

        let dream = Dream(
            title: title,
            content: dreamText,
            reconstruction: result,
            mode: selectedMode.rawValue,
            audioURL: recordedAudioURL?.absoluteString
        )
        modelContext.insert(dream)
        dreamText = ""
        reconstructionResult = nil
        recordedAudioURL = nil
        showResult = false
        HapticFeedbackManager.success()
    }

    private func discardReconstruction() {
        reconstructionResult = nil
        recordedAudioURL = nil
        showResult = false
    }
}

#Preview {
    CaptureView(reconstructionService: MockDreamReconstructionService())
}
