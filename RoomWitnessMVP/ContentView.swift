import SwiftUI
import RoomPlan

struct ContentView: View {
    @State private var showScanner = false
    @State private var exportedURL: URL?
    @State private var errorMessage: String?

    private let supportsRoomPlan = RoomCaptureSession.isSupported

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                Spacer()

                Image(systemName: "cube.transparent")
                    .font(.system(size: 76, weight: .regular))
                    .foregroundStyle(.teal)

                Text("RoomWitness")
                    .font(.largeTitle.bold())

                Text("Scan one room and export a USDZ model.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                if supportsRoomPlan {
                    Button {
                        showScanner = true
                    } label: {
                        Label("Scan a room", systemImage: "camera.viewfinder")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.top, 8)
                } else {
                    VStack(spacing: 8) {
                        Label("RoomPlan is not supported on this device", systemImage: "exclamationmark.triangle.fill")
                            .font(.headline)
                            .foregroundStyle(.orange)
                        Text("A physical iPhone 12 Pro or later Pro model with a LiDAR scanner is required. The simulator cannot scan.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    .background(.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
                }

                if let exportedURL {
                    Divider()
                    VStack(spacing: 10) {
                        Label("Scan exported", systemImage: "checkmark.circle.fill")
                            .font(.headline)
                            .foregroundStyle(.green)
                        Text(exportedURL.lastPathComponent)
                            .font(.system(.footnote, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                            .truncationMode(.middle)
                        ShareLink(item: exportedURL) {
                            Label("Share USDZ", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    }
                }

                Spacer()

                Text("Approximate geometry. Not a survey.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(24)
            .navigationTitle("RoomWitness")
            .navigationBarTitleDisplayMode(.inline)
            .tint(.teal)
            .fullScreenCover(isPresented: $showScanner) {
                ScanScreen(
                    onExported: { url in
                        exportedURL = url
                    },
                    onError: { message in
                        errorMessage = message
                    }
                )
            }
            .alert("Something went wrong", isPresented: Binding(
                get: { errorMessage != nil },
                set: { newValue in
                    if !newValue { errorMessage = nil }
                }
            )) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage ?? "Unknown error")
            }
        }
    }
}

#Preview {
    ContentView()
}
