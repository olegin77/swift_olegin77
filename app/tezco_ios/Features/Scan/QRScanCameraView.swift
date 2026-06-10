//
//  QRScanCameraView.swift
//  tezco_ios
//
//  Custom full-screen QR code scanner. Presents camera with preview and calls onCode when QR is detected.
//

import SwiftUI
import AVFoundation

struct QRScanCameraView: View {
    var onCode: (String) -> Void
    var onDismiss: () -> Void

    private let scanFrameSize: CGFloat = 260

    var body: some View {
        ZStack {
            QRScanCameraRepresentable(onCode: onCode)
                .ignoresSafeArea()

            // Dimmed overlay + white viewfinder frame (same frame, centered together)
            ZStack {
                Color.black.opacity(0.5)
                    .mask(
                        ScanFrameMask(size: scanFrameSize, cornerRadius: 20)
                            .fill(style: FillStyle(eoFill: true))
                    )
                    .allowsHitTesting(false)
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(Color.white, lineWidth: 3)
                    .frame(width: scanFrameSize, height: scanFrameSize)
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
                Text("scan_placeholder".localized)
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

private struct QRScanCameraRepresentable: UIViewControllerRepresentable {
    var onCode: (String) -> Void

    func makeUIViewController(context: Context) -> QRScanCameraViewController {
        let vc = QRScanCameraViewController()
        vc.onCode = onCode
        return vc
    }

    func updateUIViewController(_ uiViewController: QRScanCameraViewController, context: Context) {}
}

final class QRScanCameraViewController: UIViewController {
    var onCode: ((String) -> Void)?

    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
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
        if let session = captureSession, session.isRunning {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession?.stopRunning()
            }
        }
    }

    private func setupSession() {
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

        let metadataOutput = AVCaptureMetadataOutput()
        guard session.canAddOutput(metadataOutput) else { return }
        session.addOutput(metadataOutput)
        metadataOutput.metadataObjectTypes = [.qr]
        metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)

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

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }
}

extension QRScanCameraViewController: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        guard let obj = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              obj.type == .qr,
              let string = obj.stringValue else { return }
        captureSession?.stopRunning()
        DispatchQueue.main.async { [weak self] in
            self?.onCode?(string)
        }
    }
}

// MARK: - Center cutout shape for viewfinder overlay

private struct ScanFrameMask: Shape {
    var size: CGFloat
    var cornerRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Rectangle().path(in: rect)
        let innerRect = CGRect(x: rect.midX - size / 2, y: rect.midY - size / 2, width: size, height: size)
        path.addPath(RoundedRectangle(cornerRadius: cornerRadius).path(in: innerRect))
        return path
    }
}
