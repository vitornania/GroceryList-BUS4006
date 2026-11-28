import SwiftUI
import AVFoundation

struct BarcodeScannerView: View {
    @Environment(GroceryStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var manualCode = ""
    @State private var suggestedName = ""
    @State private var suggestedCategory: GroceryCategory = .other
    @State private var statusMessage = "Point at a barcode, or type a demo UPC below."
    @State private var cameraAuthorized = false

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()
                ScrollView {
                    VStack(spacing: 18) {
                        cameraBlock
                        manualBlock
                        if !suggestedName.isEmpty {
                            suggestionCard
                        }
                        demoCodes
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Scan barcode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .onAppear { requestCamera() }
        }
    }

    private var cameraBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Camera")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.secondaryText)
                .textCase(.uppercase)

            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.black.opacity(0.85))
                    .frame(height: 220)
                if cameraAuthorized {
                    CameraBarcodePreview { code in
                        applyCode(code)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .frame(height: 220)
                } else {
                    VStack(spacing: 10) {
                        Image(systemName: "barcode.viewfinder")
                            .font(.system(size: 44))
                            .foregroundStyle(AppTheme.accentGlow)
                        Text("Camera unavailable — use manual entry or a demo UPC.")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
            }
            Text(statusMessage)
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
        }
    }

    private var manualBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Manual UPC")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.secondaryText)
                .textCase(.uppercase)
            HStack {
                TextField("e.g. 0036800123456", text: $manualCode)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background { PremiumCardBackground(radius: 14, material: true) }
                Button("Look up") {
                    applyCode(manualCode)
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AppTheme.accent)
                .disabled(manualCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    private var suggestionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Suggestion")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.secondaryText)
                .textCase(.uppercase)
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(suggestedName)
                        .font(.headline)
                        .foregroundStyle(AppTheme.ink)
                    Text(suggestedCategory.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Spacer()
                Button {
                    store.addSuggestedProduct(name: suggestedName, category: suggestedCategory)
                    dismiss()
                } label: {
                    Label("Add", systemImage: "plus")
                        .font(.subheadline.weight(.bold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(AppTheme.accent, in: Capsule())
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }
            .padding(16)
            .background { PremiumCardBackground() }
        }
    }

    private var demoCodes: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Demo codes (offline)")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.secondaryText)
                .textCase(.uppercase)
            ForEach(Array(BarcodeCatalog.known.keys.sorted().prefix(5)), id: \.self) { code in
                if let hit = BarcodeCatalog.known[code] {
                    Button {
                        manualCode = code
                        applyCode(code)
                    } label: {
                        HStack {
                            Text(code)
                                .font(.caption.monospaced())
                            Spacer()
                            Text(hit.name)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(AppTheme.ink)
                        }
                        .padding(12)
                        .background { PremiumCardBackground(radius: 14, material: false) }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func applyCode(_ code: String) {
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if let hit = BarcodeCatalog.suggestion(for: trimmed) {
            suggestedName = hit.name
            suggestedCategory = hit.category
            statusMessage = "Matched offline catalog."
        } else {
            suggestedName = "Unknown item (\(trimmed.suffix(4)))"
            suggestedCategory = .other
            statusMessage = "No catalog match — add with a custom name or try a demo UPC."
        }
    }

    private func requestCamera() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            cameraAuthorized = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async { cameraAuthorized = granted }
            }
        default:
            cameraAuthorized = false
        }
    }
}

/// Lightweight AVFoundation barcode preview for device; on Simulator often empty.
struct CameraBarcodePreview: UIViewControllerRepresentable {
    var onCode: (String) -> Void

    func makeUIViewController(context: Context) -> ScannerViewController {
        let vc = ScannerViewController()
        vc.onCode = onCode
        return vc
    }

    func updateUIViewController(_ uiViewController: ScannerViewController, context: Context) {
        uiViewController.onCode = onCode
    }
}

final class ScannerViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    var onCode: ((String) -> Void)?
    private let session = AVCaptureSession()
    private var preview: AVCaptureVideoPreviewLayer?
    private var lastEmit: Date = .distantPast

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        guard
            let device = AVCaptureDevice.default(for: .video),
            let input = try? AVCaptureDeviceInput(device: device),
            session.canAddInput(input)
        else { return }
        session.addInput(input)
        let output = AVCaptureMetadataOutput()
        guard session.canAddOutput(output) else { return }
        session.addOutput(output)
        output.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
        output.metadataObjectTypes = [.ean8, .ean13, .upce, .code128, .qr]
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = view.bounds
        view.layer.addSublayer(layer)
        preview = layer
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.session.startRunning()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        preview?.frame = view.bounds
    }

    func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard Date().timeIntervalSince(lastEmit) > 1.2 else { return }
        guard let object = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              let value = object.stringValue else { return }
        lastEmit = Date()
        onCode?(value)
    }
}
