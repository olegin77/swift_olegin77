import SwiftUI

struct PhotoUploadCard: View {
    let title: String
    let description: String
    @Binding var image: UIImage?
    var isUploading: Bool = false
    var isUploaded: Bool = false
    var isFailed: Bool = false
    let onTap: () -> Void
    
    // Optimized: Create thumbnail for display to reduce memory usage
    private var displayImage: UIImage? {
        guard let image = image else { return nil }
        return ImageProcessor.shared.createThumbnail(from: image, maxHeight: 200)
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                ZStack {
                    if let displayImage = displayImage {
                        Image(uiImage: displayImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 200)
                            .clipped()
                            .cornerRadius(16)
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 40))
                                .foregroundColor(AppColors.primaryButton)
                            
                            Text("tap_to_upload".localized)
                                .font(.urbanist(size: 14, weight: .regular))
                                .foregroundColor(Color(hex: "#717680"))
                        }
                        .frame(height: 200)
                        .frame(maxWidth: .infinity)
                        .background(AppColors.surface)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(Color(hex: "#D5D7DA"), style: StrokeStyle(lineWidth: 1, dash: [5]))
                        )
                    }
                    
                    // Uploading overlay
                    if isUploading {
                        ZStack {
                            Color.black.opacity(0.5)
                                .cornerRadius(16)
                            
                            VStack(spacing: 12) {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(1.5)
                                
                                Text("uploading".localized)
                                    .font(.urbanist(size: 14, weight: .medium))
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(height: 200)
                    }
                    
                    // Success checkmark overlay
                    if isUploaded && !isUploading && !isFailed {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.green)
                                    .background(Color.white.clipShape(Circle()))
                                    .padding(8)
                            }
                        }
                        .frame(height: 200)
                    }
                    
                    // Failed error overlay
                    if isFailed && !isUploading {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Image(systemName: "exclamationmark.circle.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.red)
                                    .background(Color.white.clipShape(Circle()))
                                    .padding(8)
                            }
                        }
                        .frame(height: 200)
                    }
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.urbanist(size: 16, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(description)
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(Color(hex: "#A1A1AA"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(16)
            .background(AppColors.surface)
            .cornerRadius(24)
        }
        .disabled(isUploading)
    }
}
