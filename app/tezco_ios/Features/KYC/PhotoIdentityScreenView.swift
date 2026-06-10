import SwiftUI
import PhotosUI
import AVFoundation
import Photos

struct PhotoIdentityScreenView: View {
    let onComplete: (() -> Void)?
    var onBackToLogin: (() -> Void)? = nil
    @ObservedObject private var localization = Localization.shared
    @State private var selfieImage: UIImage?
    @State private var passportFrontImage: UIImage?
    @State private var passportBackImage: UIImage?
    @State private var isLoading: Bool = false
    @State private var isUploadingPhoto: Bool = false
    @State private var notification: NotificationAlertData? = nil
    @State private var showImagePicker: Bool = false
    @State private var showCamera: Bool = false
    @State private var showSelfieSourceSelection: Bool = false
    @State private var showPassportFrontSourceSelection: Bool = false
    @State private var showPassportBackSourceSelection: Bool = false
    @State private var selectedPhotoType: PhotoType? = nil
    @State private var imagePickerSourceType: UIImagePickerController.SourceType = .photoLibrary
    
    @State private var selfieFilename: String?
    @State private var passportFrontFilename: String?
    @State private var passportBackFilename: String?
    
    // Track upload status for each photo
    @State private var uploadingPhotoType: PhotoType? = nil
    @State private var uploadedPhotoTypes: Set<PhotoType> = []
    @State private var failedPhotoTypes: Set<PhotoType> = []
    
    enum PhotoType: Hashable {
        case selfie
        case passportFront
        case passportBack
    }
    
    private let apiClient = APIClient.shared
    
    init(onComplete: (() -> Void)? = nil, onBackToLogin: (() -> Void)? = nil) {
        self.onComplete = onComplete
        self.onBackToLogin = onBackToLogin
    }
    
    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Title
                    Text("upload_photos_title".localized)
                        .font(.urbanist(size: 24, weight: .bold))
                        .foregroundColor(AppColors.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                        .padding(.top, 20)

                    // Description
                    Text("upload_photos_description".localized)
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(AppColors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                    
                    // Photo Upload Cards
                    VStack(spacing: 16) {
                        PhotoUploadCard(
                            title: "photo_with_passport".localized,
                            description: "photo_with_passport_desc".localized,
                            image: $selfieImage,
                            isUploading: uploadingPhotoType == .selfie,
                            isUploaded: uploadedPhotoTypes.contains(.selfie),
                            isFailed: failedPhotoTypes.contains(.selfie),
                            onTap: {
                                selectedPhotoType = .selfie
                                failedPhotoTypes.remove(.selfie)
                                showSelfieSourceSelection = true
                            }
                        )
                        .confirmationDialog("select_photo_source".localized, isPresented: $showSelfieSourceSelection, titleVisibility: .visible) {
                            Button("take_photo".localized) {
                                PermissionsHelper.shared.checkCameraPermission { granted in
                                    if granted {
                                        imagePickerSourceType = .camera
                                        showCamera = true
                                    } else {
                                        notification = NotificationAlertData(type: .error, message: "camera_permission_denied".localized)
                                    }
                                }
                            }
                            Button("choose_from_gallery".localized) {
                                PermissionsHelper.shared.checkPhotoLibraryPermission { granted in
                                    if granted {
                                        imagePickerSourceType = .photoLibrary
                                        showImagePicker = true
                                    } else {
                                        notification = NotificationAlertData(type: .error, message: "photo_library_permission_denied".localized)
                                    }
                                }
                            }
                            Button("cancel".localized, role: .cancel) { }
                        }
                        
                        PhotoUploadCard(
                            title: "passport_front".localized,
                            description: "passport_front_desc".localized,
                            image: $passportFrontImage,
                            isUploading: uploadingPhotoType == .passportFront,
                            isUploaded: uploadedPhotoTypes.contains(.passportFront),
                            isFailed: failedPhotoTypes.contains(.passportFront),
                            onTap: {
                                selectedPhotoType = .passportFront
                                failedPhotoTypes.remove(.passportFront)
                                showPassportFrontSourceSelection = true
                            }
                        )
                        .confirmationDialog("select_photo_source".localized, isPresented: $showPassportFrontSourceSelection, titleVisibility: .visible) {
                            Button("take_photo".localized) {
                                PermissionsHelper.shared.checkCameraPermission { granted in
                                    if granted {
                                        imagePickerSourceType = .camera
                                        showCamera = true
                                    } else {
                                        notification = NotificationAlertData(type: .error, message: "camera_permission_denied".localized)
                                    }
                                }
                            }
                            Button("choose_from_gallery".localized) {
                                PermissionsHelper.shared.checkPhotoLibraryPermission { granted in
                                    if granted {
                                        imagePickerSourceType = .photoLibrary
                                        showImagePicker = true
                                    } else {
                                        notification = NotificationAlertData(type: .error, message: "photo_library_permission_denied".localized)
                                    }
                                }
                            }
                            Button("cancel".localized, role: .cancel) { }
                        }

                        PhotoUploadCard(
                            title: "passport_back".localized,
                            description: "passport_back_desc".localized,
                            image: $passportBackImage,
                            isUploading: uploadingPhotoType == .passportBack,
                            isUploaded: uploadedPhotoTypes.contains(.passportBack),
                            isFailed: failedPhotoTypes.contains(.passportBack),
                            onTap: {
                                selectedPhotoType = .passportBack
                                failedPhotoTypes.remove(.passportBack)
                                showPassportBackSourceSelection = true
                            }
                        )
                        .confirmationDialog("select_photo_source".localized, isPresented: $showPassportBackSourceSelection, titleVisibility: .visible) {
                            Button("take_photo".localized) {
                                PermissionsHelper.shared.checkCameraPermission { granted in
                                    if granted {
                                        imagePickerSourceType = .camera
                                        showCamera = true
                                    } else {
                                        notification = NotificationAlertData(type: .error, message: "camera_permission_denied".localized)
                                    }
                                }
                            }
                            Button("choose_from_gallery".localized) {
                                PermissionsHelper.shared.checkPhotoLibraryPermission { granted in
                                    if granted {
                                        imagePickerSourceType = .photoLibrary
                                        showImagePicker = true
                                    } else {
                                        notification = NotificationAlertData(type: .error, message: "photo_library_permission_denied".localized)
                                    }
                                }
                            }
                            Button("cancel".localized, role: .cancel) { }
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // Submit Button
                    GradientButton(
                        buttonText: "submit".localized,
                        onPress: createAccount,
                        disabled: !isFormValid,
                        loading: isLoading
                    )
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)

                    if let onBackToLogin = onBackToLogin {
                        Button(action: onBackToLogin) {
                            Text("back_to_login".localized)
                                .font(.urbanist(size: 15, weight: .medium))
                                .foregroundColor(AppColors.textSecondary)
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("upload_photos".localized)
                    .font(.urbanist(size: 18, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
            }
        }
        .enableSwipeBack()
        .onAppear {
            let storage = StorageService.shared
            selfieFilename = storage.selfieFilename
            passportFrontFilename = storage.passportFrontFilename
            passportBackFilename = storage.passportBackFilename
        }
        .sheet(isPresented: $showCamera) {
            ImagePicker(
                selectedImage: Binding(
                    get: {
                        switch selectedPhotoType {
                        case .selfie: return selfieImage
                        case .passportFront: return passportFrontImage
                        case .passportBack: return passportBackImage
                        default: return nil
                        }
                    },
                    set: { newImage in
                        if let image = newImage {
                            switch selectedPhotoType {
                            case .selfie:
                                selfieImage = image
                                uploadPhoto(image: image, type: .selfie)
                            case .passportFront:
                                passportFrontImage = image
                                uploadPhoto(image: image, type: .passportFront)
                            case .passportBack:
                                passportBackImage = image
                                uploadPhoto(image: image, type: .passportBack)
                            default: break
                            }
                        }
                    }
                ),
                sourceType: .camera,
                useFrontCamera: false
            )
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(
                selectedImage: Binding(
                    get: {
                        switch selectedPhotoType {
                        case .selfie: return selfieImage
                        case .passportFront: return passportFrontImage
                        case .passportBack: return passportBackImage
                        default: return nil
                        }
                    },
                    set: { newImage in
                        if let image = newImage {
                            switch selectedPhotoType {
                            case .selfie:
                                selfieImage = image
                                uploadPhoto(image: image, type: .selfie)
                            case .passportFront:
                                passportFrontImage = image
                                uploadPhoto(image: image, type: .passportFront)
                            case .passportBack:
                                passportBackImage = image
                                uploadPhoto(image: image, type: .passportBack)
                            default: break
                            }
                        }
                    }
                ),
                sourceType: imagePickerSourceType,
                useFrontCamera: false
            )
        }
        .notificationAlert($notification)
    }
    
    private var isFormValid: Bool {
        return selfieFilename != nil && passportFrontFilename != nil && passportBackFilename != nil
    }
    
    private func uploadPhoto(image: UIImage, type: PhotoType) {
        // Set uploading state
        uploadingPhotoType = type
        isUploadingPhoto = true
        
        Task {
            do {
                // Process and compress image first
                guard let processedImage = await ImageProcessor.shared.processImageForUpload(image) else {
                    await MainActor.run {
                        isUploadingPhoto = false
                        uploadingPhotoType = nil
                        // Mark as failed
                        failedPhotoTypes.insert(type)
                        uploadedPhotoTypes.remove(type)
                        notification = NotificationAlertData(
                            type: .error,
                            message: "image_process_failed".localized
                        )
                    }
                    return
                }
                
                let fileName: String
                switch type {
                case .selfie:
                    fileName = "selfie_\(UUID().uuidString).png"
                case .passportFront:
                    fileName = "passport_front_\(UUID().uuidString).png"
                case .passportBack:
                    fileName = "passport_back_\(UUID().uuidString).png"
                }
                
                // Debug: Log upload details
                let fileSizeMB = Double(processedImage.count) / (1024 * 1024)
                print("📤 [PhotoUpload] Starting upload:")
                print("   Type: \(type)")
                print("   File name: \(fileName)")
                print("   File size: \(String(format: "%.2f", fileSizeMB)) MB (\(processedImage.count) bytes)")
                print("   Image size: \(image.size.width)x\(image.size.height)")
                print("   MIME type: image/png")
                
                let response = try await apiClient.uploadFileToStorage(
                    fileData: processedImage,
                    fileName: fileName,
                    mimeType: "image/png"
                )
                
                print("✅ [PhotoUpload] Upload successful:")
                print("   Response filename: \(response.data?.filename ?? "nil")")
                print("   Expires in: \(response.data?.expiresIn ?? 0) seconds")
                
                await MainActor.run {
                    isUploadingPhoto = false
                    uploadingPhotoType = nil
                    
                    if let filename = response.data?.filename {
                        switch type {
                        case .selfie:
                            selfieFilename = filename
                            StorageService.shared.selfieFilename = filename
                        case .passportFront:
                            passportFrontFilename = filename
                            StorageService.shared.passportFrontFilename = filename
                        case .passportBack:
                            passportBackFilename = filename
                            StorageService.shared.passportBackFilename = filename
                        }
                        // Mark as uploaded and clear failed state
                        uploadedPhotoTypes.insert(type)
                        failedPhotoTypes.remove(type)
                        print("✅ [PhotoUpload] Filename saved for type: \(type)")
                        
                        // Show success notification
                        let photoTypeName: String
                        switch type {
                        case .selfie:
                            photoTypeName = "photo_with_passport".localized
                        case .passportFront:
                            photoTypeName = "passport_front".localized
                        case .passportBack:
                            photoTypeName = "passport_back".localized
                        }
                        let successMessage = String(format: "photo_uploaded_successfully".localized, photoTypeName)
                        notification = NotificationAlertData(
                            type: .success,
                            message: successMessage
                        )
                    } else {
                        print("⚠️ [PhotoUpload] WARNING: Response data is nil")
                    }
                }
            } catch {
                print("🔴 [PhotoUpload] Upload failed:")
                print("   Error: \(error)")
                if let apiError = error as? APIError {
                    print("   API Error: \(apiError)")
                }
                if let urlError = error as? URLError {
                    print("   URL Error: \(urlError.localizedDescription)")
                    print("   Code: \(urlError.code.rawValue)")
                }
                
                await MainActor.run {
                    isUploadingPhoto = false
                    uploadingPhotoType = nil
                    // Mark as failed
                    failedPhotoTypes.insert(type)
                    // Remove from uploaded if it was there
                    uploadedPhotoTypes.remove(type)
                    notification = NotificationAlertData(
                        type: .error,
                        message: error.localizedDescription
                    )
                }
            }
        }
    }
    
    private func createAccount() {
        guard let selfieFilename = selfieFilename,
              let passportFrontFilename = passportFrontFilename,
              let passportBackFilename = passportBackFilename else {
            notification = NotificationAlertData(
                type: .error,
                message: "upload_photos_error".localized
            )
            return
        }
        
        isLoading = true
        
        Task {
            do {
                let storage = StorageService.shared
                var personalData = storage.getPersonalData()
                let propertySettings = storage.getPropertySettings()
                var phone = storage.get(StorageKeys.userPhoneNumber) ?? ""
                
                // Format phone number with + prefix if needed
                if !phone.hasPrefix("+") {
                    phone = "+\(phone)"
                }
                
                // Convert date format from DD.MM.YYYY to ISO 8601 (matching required backend format)
                let dateFields = ["date_of_birth", "passport_validity_date", "government_issued_id_date"]
                for dateField in dateFields {
                    if let dateValue = personalData[dateField], !dateValue.isEmpty {
                        if let isoDate = DateFormatterHelper.convertToISO8601(dateValue) {
                            personalData[dateField] = isoDate
                        }
                    }
                }
                
                // Build personal_data (clean body)
                var personalDataDict: [String: Any] = [:]
                for (key, value) in personalData {
                    if !value.isEmpty {
                        personalDataDict[key] = value
                    }
                }
                // Ensure phone is always present inside personal_data
                personalDataDict["phone"] = phone
                
                // Build KYC attributes (clean body)
                var attributes: [String: AnyCodable] = [:]
                attributes["personal_data"] = AnyCodable(personalDataDict)
                
                // Add photos
                attributes["photos"] = AnyCodable([
                    "selfie": selfieFilename,
                    "passport_front": passportFrontFilename,
                    "passport_back": passportBackFilename
                ])
                
                // Debug: Log payload details
                print("[PhotoIdentityScreen] DEBUG - Payload details:")
                print("  role: rpu")
                print("  phone: \(phone)")
                print("  attributesKeys: \(attributes.keys.sorted())")
                print("  photos: selfie=\(selfieFilename), passport_front=\(passportFrontFilename), passport_back=\(passportBackFilename)")
                
                let kycData = KycData(attributes: attributes)
                let accountService = AccountService.shared
                let response = try await accountService.createAccount(
                    role: "rpu",
                    phone: phone,
                    kyc: kycData
                )
                
                await MainActor.run {
                    isLoading = false
                    if let accountId = response.data?.id {
                        storage.accountId = accountId
                    }
                    // Update KYC status
                    AppState.shared.kycProvided = true
                    storage.kycProvided = true
                    
                    // Show success notification
                    notification = NotificationAlertData(
                        type: .success,
                        message: "account_created_successfully".localized
                    )
                    
                    // Navigate to PIN code screen after a short delay to show notification
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        onComplete?()
                    }
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    notification = NotificationAlertData(
                        type: .error,
                        message: error.localizedDescription
                    )
                }
            }
        }
    }
    
}

// MARK: - Camera View With Overlay

struct CameraViewWithOverlay: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) var dismiss
    var useFrontCamera: Bool = false
    
    func makeUIViewController(context: Context) -> CameraViewController {
        let controller = CameraViewController()
        controller.delegate = context.coordinator
        // Set camera position BEFORE setupCamera is called
        controller.useFrontCamera = useFrontCamera
        return controller
    }
    
    func updateUIViewController(_ uiViewController: CameraViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, CameraViewControllerDelegate {
        let parent: CameraViewWithOverlay
        
        init(_ parent: CameraViewWithOverlay) {
            self.parent = parent
        }
        
        func cameraViewController(_ controller: CameraViewController, didCaptureImage image: UIImage) {
            parent.selectedImage = image
            parent.dismiss()
        }
        
        func cameraViewControllerDidCancel(_ controller: CameraViewController) {
            parent.dismiss()
        }
    }
}

// MARK: - Camera View Controller

protocol CameraViewControllerDelegate: AnyObject {
    func cameraViewController(_ controller: CameraViewController, didCaptureImage image: UIImage)
    func cameraViewControllerDidCancel(_ controller: CameraViewController)
}

class CameraViewController: UIViewController {
    weak var delegate: CameraViewControllerDelegate?
    var useFrontCamera: Bool = false
    
    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var photoOutput: AVCapturePhotoOutput?
    private var cameraButton: UIButton?
    private var cancelButton: UIButton?
    private var overlayView: UIView?
    private var personShapeImageView: UIImageView?
    private var cardShapeImageView: UIImageView?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupCamera()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Fallback: start session if not yet running (e.g. async setup not finished before appear)
        if let captureSession = captureSession, !captureSession.isRunning {
            DispatchQueue.global(qos: .userInitiated).async {
                captureSession.startRunning()
            }
        }
        // Ensure overlay frames match current bounds (e.g. after layout)
        updateOverlayFrames()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let captureSession = captureSession, captureSession.isRunning {
            DispatchQueue.global(qos: .userInitiated).async {
                captureSession.stopRunning()
            }
        }
    }
    
    private func setupCamera() {
        // Check camera permission first
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        guard status == .authorized else {
            print("🔴 [Camera] Camera permission not granted. Status: \(status.rawValue)")
            // Request permission if not determined
            if status == .notDetermined {
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    if granted {
                        DispatchQueue.main.async {
                            self.setupCameraSession()
                        }
                    } else {
                        print("🔴 [Camera] User denied camera permission")
                        DispatchQueue.main.async {
                            self.delegate?.cameraViewControllerDidCancel(self)
                        }
                    }
                }
            } else {
                // Permission denied or restricted
                DispatchQueue.main.async {
                    self.delegate?.cameraViewControllerDidCancel(self)
                }
            }
            return
        }
        
        setupCameraSession()
    }
    
    private func setupCameraSession() {
        // Remove existing session if any
        if let existingSession = captureSession {
            if existingSession.isRunning {
                existingSession.stopRunning()
            }
            // Remove existing inputs
            existingSession.inputs.forEach { existingSession.removeInput($0) }
            // Remove existing outputs
            existingSession.outputs.forEach { existingSession.removeOutput($0) }
        }
        
        let session = AVCaptureSession()
        session.sessionPreset = .photo
        
        // Configure session on background queue
        DispatchQueue.global(qos: .userInitiated).async {
            session.beginConfiguration()
            
            guard let videoDevice = AVCaptureDevice.default(
                .builtInWideAngleCamera,
                for: .video,
                position: self.useFrontCamera ? .front : .back
            ) else {
                print("🔴 [Camera] No camera device available")
                DispatchQueue.main.async {
                    self.delegate?.cameraViewControllerDidCancel(self)
                }
                return
            }
            
            do {
                let input = try AVCaptureDeviceInput(device: videoDevice)
                if session.canAddInput(input) {
                    session.addInput(input)
                } else {
                    print("🔴 [Camera] Cannot add input")
                    DispatchQueue.main.async {
                        self.delegate?.cameraViewControllerDidCancel(self)
                    }
                    return
                }
                
                let output = AVCapturePhotoOutput()
                if session.canAddOutput(output) {
                    session.addOutput(output)
                    self.photoOutput = output
                } else {
                    print("🔴 [Camera] Cannot add output")
                    DispatchQueue.main.async {
                        self.delegate?.cameraViewControllerDidCancel(self)
                    }
                    return
                }
                
                session.commitConfiguration()
                self.captureSession = session
                
                // Setup preview layer on main thread
                DispatchQueue.main.async {
                    self.setupPreviewLayer()
                }
            } catch {
                print("🔴 [Camera] Error setting up camera: \(error)")
                DispatchQueue.main.async {
                    self.delegate?.cameraViewControllerDidCancel(self)
                }
            }
        }
    }
    
    private func setupPreviewLayer() {
        guard let captureSession = captureSession else { return }
        
        // Remove existing preview layer if any
        previewLayer?.removeFromSuperlayer()
        
        let preview = AVCaptureVideoPreviewLayer(session: captureSession)
        preview.frame = view.layer.bounds
        preview.videoGravity = .resizeAspectFill
        view.layer.insertSublayer(preview, at: 0) // Insert at bottom
        previewLayer = preview
        
        // Ensure buttons and overlay are on top
        if let cancelBtn = cancelButton {
            view.bringSubviewToFront(cancelBtn)
        }
        if let cameraBtn = cameraButton {
            view.bringSubviewToFront(cameraBtn)
        }
        if let overlay = overlayView {
            view.bringSubviewToFront(overlay)
        }
        
        // Update overlay frames immediately so shapes appear with the camera on first open
        updateOverlayFrames()
        
        // Start session so camera feed and shapes show right away (no wait for viewDidAppear)
        if !captureSession.isRunning {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession?.startRunning()
            }
        }
    }
    
    private func setupUI() {
        // Overlay view with face and card borders
        let overlay = UIView()
        overlay.backgroundColor = .clear
        overlay.isUserInteractionEnabled = false // Allow touches to pass through
        overlay.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(overlay)
        overlayView = overlay
        
        NSLayoutConstraint.activate([
            overlay.topAnchor.constraint(equalTo: view.topAnchor),
            overlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlay.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        // Cancel button
        let cancelBtn = UIButton(type: .system)
        cancelBtn.setTitle("cancel".localized, for: .normal)
        cancelBtn.setTitleColor(.white, for: .normal)
        cancelBtn.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        cancelBtn.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        cancelBtn.layer.cornerRadius = 8
        cancelBtn.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        cancelBtn.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        cancelBtn.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cancelBtn)
        cancelButton = cancelBtn
        
        // Camera button
        let cameraBtn = UIButton(type: .custom)
        cameraBtn.backgroundColor = .white
        cameraBtn.layer.cornerRadius = 35
        cameraBtn.layer.borderWidth = 4
        cameraBtn.layer.borderColor = UIColor.white.cgColor
        cameraBtn.addTarget(self, action: #selector(capturePhoto), for: .touchUpInside)
        cameraBtn.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cameraBtn)
        cameraButton = cameraBtn
        
        NSLayoutConstraint.activate([
            cancelBtn.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            cancelBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            cameraBtn.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            cameraBtn.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            cameraBtn.widthAnchor.constraint(equalToConstant: 70),
            cameraBtn.heightAnchor.constraint(equalToConstant: 70)
        ])
        
        // Ensure buttons and overlay are on top (will be called again after preview layer is added)
        view.bringSubviewToFront(overlay)
        view.bringSubviewToFront(cancelBtn)
        view.bringSubviewToFront(cameraBtn)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // Update preview layer frame
        if let previewLayer = previewLayer {
            previewLayer.frame = view.layer.bounds
        }
        
        // Optimized: Update overlay only if bounds changed
        updateOverlayFrames()
        
        // Ensure buttons and overlay stay on top (only when needed)
        if let overlay = overlayView, overlay.superview != nil {
            view.bringSubviewToFront(overlay)
        }
        if let cancelBtn = cancelButton, cancelBtn.superview != nil {
            view.bringSubviewToFront(cancelBtn)
        }
        if let cameraBtn = cameraButton, cameraBtn.superview != nil {
            view.bringSubviewToFront(cameraBtn)
        }
    }
    
    // Optimized: Track last bounds to avoid unnecessary updates
    private var lastBounds: CGRect = .zero
    
    private func updateOverlayFrames() {
        guard let overlay = overlayView else {
            return
        }
        
        // Wait for view to have proper bounds
        guard view.bounds.width > 0 && view.bounds.height > 0 else {
            // If bounds aren't ready, schedule update for next run loop
            DispatchQueue.main.async {
                self.updateOverlayFrames()
            }
            return
        }
        
        // Optimized: Only update if bounds actually changed
        if lastBounds.equalTo(view.bounds) {
            return
        }
        lastBounds = view.bounds
        
        // Remove existing shape layers
        overlay.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        
        // Remove existing image views safely
        if let personView = personShapeImageView, personView.superview != nil {
            personView.removeFromSuperview()
        }
        personShapeImageView = nil
        
        if let cardView = cardShapeImageView, cardView.superview != nil {
            cardView.removeFromSuperview()
        }
        cardShapeImageView = nil
        
        // Person shape (upper center) - only for selfie - vertical orientation
        if useFrontCamera {
            let personWidth = view.bounds.width * 0.4
            let personHeight = personWidth * 1.3 // Make it taller (vertical)
            let personRect = CGRect(
                x: (view.bounds.width - personWidth) / 2,
                y: view.bounds.height * 0.15,
                width: personWidth,
                height: personHeight
            )
            
            let personImageView = UIImageView(frame: personRect)
            personImageView.image = UIImage(named: "personshape")
            personImageView.contentMode = .scaleAspectFit
            personImageView.tintColor = .white
            personImageView.alpha = 0.9
            personImageView.isUserInteractionEnabled = false
            personImageView.transform = CGAffineTransform(rotationAngle: .pi)
            overlay.addSubview(personImageView)
            personShapeImageView = personImageView
        }

        // Card shape (lower center) - only for selfie - vertical orientation
        if useFrontCamera {
            let cardWidth = view.bounds.width * 0.5
            let cardHeight = cardWidth * 1.4 // Make it taller (vertical/portrait)
            let cardRect = CGRect(
                x: (view.bounds.width - cardWidth) / 2,
                y: view.bounds.height * 0.5,
                width: cardWidth,
                height: cardHeight
            )

            let cardImageView = UIImageView(frame: cardRect)
            cardImageView.image = UIImage(named: "cardshape")
            cardImageView.contentMode = .scaleAspectFit
            cardImageView.tintColor = .white
            cardImageView.alpha = 0.9
            cardImageView.isUserInteractionEnabled = false
            cardImageView.transform = CGAffineTransform(rotationAngle: .pi)
            overlay.addSubview(cardImageView)
            cardShapeImageView = cardImageView
        }
    }
    
    @objc private func capturePhoto() {
        guard let photoOutput = photoOutput else { return }
        
        // Prefer HEVC if available, otherwise use default settings
        let settings: AVCapturePhotoSettings
        if photoOutput.availablePhotoCodecTypes.contains(AVVideoCodecType.hevc) {
            settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.hevc])
        } else {
            // Default initializer uses a suitable codec (typically JPEG)
            settings = AVCapturePhotoSettings()
        }
        
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    @objc private func cancelTapped() {
        delegate?.cameraViewControllerDidCancel(self)
    }
}

extension CameraViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            return
        }
        
        let flipped = useFrontCamera ? image.withHorizontallyFlippedOrientation() : image
        let finalImage = flipped.rotated(by: .pi)
        
        DispatchQueue.main.async {
            self.delegate?.cameraViewController(self, didCaptureImage: finalImage)
        }
    }
}

// MARK: - Image Picker

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) var dismiss
    var sourceType: UIImagePickerController.SourceType = .photoLibrary
    var useFrontCamera: Bool = false
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        
        if sourceType == .camera {
            picker.cameraDevice = useFrontCamera ? .front : .rear
        }
        
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.selectedImage = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.selectedImage = originalImage
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

private extension UIImage {
    func rotated(by radians: CGFloat) -> UIImage {
        let newSize = CGSize(width: size.width, height: size.height)
        UIGraphicsBeginImageContextWithOptions(newSize, false, scale)
        guard let context = UIGraphicsGetCurrentContext() else { return self }
        context.translateBy(x: newSize.width / 2, y: newSize.height / 2)
        context.rotate(by: radians)
        draw(in: CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height))
        let result = UIGraphicsGetImageFromCurrentImageContext() ?? self
        UIGraphicsEndImageContext()
        return result
    }
}

#Preview {
    NavigationStack {
        PhotoIdentityScreenView()
    }
}
