import SwiftUI
import AVFoundation
import Vision

struct CardScannerView: View {
    var onCardNumber: (String) -> Void
    var onDismiss: () -> Void

    private let frameWidth: CGFloat = 320
    private let frameHeight: CGFloat = 200

    var body: some View {
        ZStack {
            CardScannerRepresentable(onCardNumber: onCardNumber)
                .ignoresSafeArea()

            ZStack {
                Color.black.opacity(0.6)
                    .mask(
                        CardFrameMask(width: frameWidth, height: frameHeight, cornerRadius: 16)
                            .fill(style: FillStyle(eoFill: true))
                    )
                    .allowsHitTesting(false)
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Color.white, lineWidth: 2)
                    .frame(width: frameWidth, height: frameHeight)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()

            VStack {
                HStack {
                    Spacer()
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.5), radius: 2, x: 0, y: 1)
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 16)
                }
                Spacer()
                Text("buyCryptoCard.scan.hint".localized)
                    .font(.urbanist(size: 14, weight: .medium))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.5), radius: 2, x: 0, y: 1)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 48)
            }
        }
    }
}

// MARK: - Representable

private struct CardScannerRepresentable: UIViewControllerRepresentable {
    var onCardNumber: (String) -> Void

    func makeUIViewController(context: Context) -> CardScannerViewController {
        let vc = CardScannerViewController()
        vc.onCardNumber = onCardNumber
        return vc
    }

    func updateUIViewController(_ uiViewController: CardScannerViewController, context: Context) {}
}

// MARK: - View Controller

final class CardScannerViewController: UIViewController {
    var onCardNumber: ((String) -> Void)?

    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var isProcessing = false
    private var didFind = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        didFind = false
        isProcessing = false
        setupSession()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if let session = captureSession, !session.isRunning {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession?.startRunning()
            }
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.captureSession?.stopRunning()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    private func setupSession() {
        // If the session already exists (VC reused), just restart it
        if let session = captureSession {
            if !session.isRunning {
                DispatchQueue.global(qos: .userInitiated).async { session.startRunning() }
            }
            return
        }
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        if status == .notDetermined {
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    if granted { self?.setupCapture() }
                }
            }
            return
        }
        guard status == .authorized else { return }
        setupCapture()
    }

    private func setupCapture() {
        let session = AVCaptureSession()
        session.sessionPreset = .high

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else { return }
        session.addInput(input)

        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "card.scan.queue", qos: .userInitiated))
        videoOutput.alwaysDiscardsLateVideoFrames = true
        guard session.canAddOutput(videoOutput) else { return }
        session.addOutput(videoOutput)

        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.frame = view.bounds
        preview.videoGravity = .resizeAspectFill
        view.layer.addSublayer(preview)

        captureSession = session
        previewLayer = preview

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.captureSession?.startRunning()
        }
    }

    private func extractCardNumber(from text: String) -> String? {
        // Match 16-digit sequences with optional spaces or dashes between groups of 4
        let pattern = #"(\d{4}[\s\-]?\d{4}[\s\-]?\d{4}[\s\-]?\d{4})"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let nsText = text as NSString
        let range = NSRange(location: 0, length: nsText.length)
        guard let match = regex.firstMatch(in: text, range: range) else { return nil }
        let matched = nsText.substring(with: match.range(at: 1)).filter(\.isNumber)
        return matched.count == 16 ? matched : nil
    }
}

// MARK: - Video frame delegate

extension CardScannerViewController: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard !isProcessing, !didFind else { return }
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        isProcessing = true

        let request = VNRecognizeTextRequest { [weak self] req, _ in
            defer { self?.isProcessing = false }
            guard let self, !self.didFind else { return }
            guard let observations = req.results as? [VNRecognizedTextObservation] else { return }

            for obs in observations {
                guard let candidate = obs.topCandidates(1).first else { continue }
                if let cardNumber = self.extractCardNumber(from: candidate.string) {
                    self.didFind = true
                    DispatchQueue.global(qos: .userInitiated).async { self.captureSession?.stopRunning() }
                    DispatchQueue.main.async { self.onCardNumber?(cardNumber) }
                    return
                }
            }
        }
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false

        try? VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:]).perform([request])
    }
}

// MARK: - Card-shaped cutout mask

private struct CardFrameMask: Shape {
    var width: CGFloat
    var height: CGFloat
    var cornerRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Rectangle().path(in: rect)
        let inner = CGRect(
            x: rect.midX - width / 2,
            y: rect.midY - height / 2,
            width: width,
            height: height
        )
        path.addPath(RoundedRectangle(cornerRadius: cornerRadius).path(in: inner))
        return path
    }
}
