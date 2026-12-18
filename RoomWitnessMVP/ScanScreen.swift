import SwiftUI
import UIKit
import RoomPlan
import Combine

struct RoomCaptureRepresentable: UIViewRepresentable {
    let captureView: RoomCaptureView

    func makeUIView(context: Context) -> RoomCaptureView {
        captureView
    }

    func updateUIView(_ uiView: RoomCaptureView, context: Context) {
    }
}

struct ScanScreen: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var scanner = RoomScanner()

    let onExported: (URL) -> Void
    let onError: (String) -> Void

    var body: some View {
        ZStack {
            RoomCaptureRepresentable(captureView: scanner.captureView)
                .ignoresSafeArea()

            if scanner.isProcessing {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Processing the scan…")
                        .font(.callout)
                }
                .padding(24)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack {
                Button("Cancel") {
                    scanner.cancel()
                    dismiss()
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

                Spacer()

                Button("Stop scan") {
                    scanner.stop()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(!scanner.isScanning || scanner.isProcessing)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(.ultraThinMaterial)
        }
        .onAppear {
            scanner.onExported = { url in
                onExported(url)
                dismiss()
            }
            scanner.onError = { message in
                onError(message)
                dismiss()
            }
            scanner.start()
        }
        .onDisappear {
            scanner.cancel()
        }
    }
}

final class RoomScanner: NSObject, ObservableObject, RoomCaptureViewDelegate {
    @Published private(set) var isScanning = false
    @Published private(set) var isProcessing = false

    let captureView: RoomCaptureView
    var onExported: ((URL) -> Void)?
    var onError: ((String) -> Void)?

    private var wasCancelled = false

    override init() {
        captureView = RoomCaptureView(frame: .zero)
        super.init()
        captureView.delegate = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func encode(with coder: NSCoder) {
    }

    func start() {
        guard RoomCaptureSession.isSupported else {
            onError?("This device does not support RoomPlan. Use an iPhone 12 Pro or later Pro model.")
            return
        }

        wasCancelled = false
        isScanning = true
        isProcessing = false
        captureView.captureSession.run(configuration: RoomCaptureSession.Configuration())
    }

    func stop() {
        guard isScanning else { return }
        isScanning = false
        isProcessing = true
        captureView.captureSession.stop(pause: false)
    }

    func cancel() {
        wasCancelled = true
        if isScanning {
            captureView.captureSession.stop(pause: false)
        }
        isScanning = false
        isProcessing = false
    }

    func captureView(shouldPresent roomDataForProcessing: CapturedRoomData, error: Error?) -> Bool {
        if wasCancelled {
            return false
        }
        if let error {
            isScanning = false
            isProcessing = false
            onError?(error.localizedDescription)
            return false
        }
        return true
    }

    func captureView(didPresent processedResult: CapturedRoom, error: Error?) {
        isScanning = false
        isProcessing = false

        if wasCancelled {
            return
        }
        if let error {
            onError?(error.localizedDescription)
            return
        }

        do {
            let url = try export(processedResult)
            onExported?(url)
        } catch {
            onError?("Could not export the USDZ file: \(error.localizedDescription)")
        }
    }

    private func export(_ room: CapturedRoom) throws -> URL {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd-HHmmss"
        let filename = "RoomWitness-\(formatter.string(from: Date())).usdz"

        guard let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            throw NSError(
                domain: "RoomWitness",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "The Documents folder is unavailable."]
            )
        }

        let url = documents.appendingPathComponent(filename)
        if FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.removeItem(at: url)
        }
        try room.export(to: url, exportOptions: .parametric)
        return url
    }
}
