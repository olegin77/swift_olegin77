import UIKit

/// Utility for processing and compressing images for upload
class ImageProcessor {
    static let shared = ImageProcessor()
    
    private init() {}
    
    /// Process image for upload with compression to meet size requirements
    /// - Parameter image: The image to process
    /// - Returns: Compressed image data as PNG, or nil if processing fails
    func processImageForUpload(_ image: UIImage) async -> Data? {
        // Server limit appears to be very strict, target 600KB to be safe
        let maxUploadSizeBytes = Int(0.6 * 1024 * 1024) // 600KB
        let maxDimension: CGFloat = 600
        let minDimension: CGFloat = 300
        
        // Calculate initial dimension - start smaller
        let originalDimension = max(image.size.width, image.size.height)
        
        // Optimized: Try fewer fixed dimensions first, then binary search if needed
        let dimensions: [CGFloat] = [500, 400, 350, 300]
        
        for (attempt, dimension) in dimensions.enumerated() {
            // Resize image
            let scale = dimension / originalDimension
            let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            
            // Use scale factor 1.0 for consistent quality
            guard let resizedImage = await resizeImage(image, to: newSize),
                  let imageData = resizedImage.pngData() else {
                continue
            }
            
            let fileSize = imageData.count
            print("📊 [ImageProcessing] Attempt \(attempt + 1):")
            print("   Dimension: \(dimension)")
            print("   File size: \(String(format: "%.2f", Double(fileSize) / (1024 * 1024))) MB (\(fileSize) bytes)")
            
            if fileSize <= maxUploadSizeBytes {
                print("✅ [ImageProcessing] Image processed successfully")
                return imageData
            }
        }
        
        // Optimized binary search with fewer iterations
        var low: CGFloat = 300
        var high: CGFloat = 500
        var bestData: Data?
        var bestSize: Int = Int.max
        
        for _ in 0..<6 { // Reduced from 10 to 6 iterations
            let testDimension = (low + high) / 2
            let scale = testDimension / originalDimension
            let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            
            guard let resizedImage = await resizeImage(image, to: newSize),
                  let imageData = resizedImage.pngData() else {
                high = testDimension
                continue
            }
            
            let fileSize = imageData.count
            print("📊 [ImageProcessing] Binary search - Dimension: \(testDimension), Size: \(String(format: "%.2f", Double(fileSize) / (1024 * 1024))) MB")
            
            if fileSize <= maxUploadSizeBytes {
                if fileSize < bestSize {
                    bestSize = fileSize
                    bestData = imageData
                }
                low = testDimension
            } else {
                high = testDimension
            }
            
            if abs(high - low) < 20 { // Increased threshold for faster convergence
                break
            }
        }
        
        if let bestData = bestData {
            print("✅ [ImageProcessing] Image processed successfully (binary search)")
            return bestData
        }
        
        print("🔴 [ImageProcessing] Failed to compress image below 600KB")
        return nil
    }
    
    /// Resize image on background thread
    /// - Parameters:
    ///   - image: Image to resize
    ///   - size: Target size
    /// - Returns: Resized image
    private func resizeImage(_ image: UIImage, to size: CGSize) async -> UIImage? {
        return await Task.detached(priority: .userInitiated) {
            UIGraphicsBeginImageContextWithOptions(size, false, 1.0)
            defer { UIGraphicsEndImageContext() }
            
            image.draw(in: CGRect(origin: .zero, size: size))
            return UIGraphicsGetImageFromCurrentImageContext()
        }.value
    }
    
    /// Create thumbnail for display to reduce memory usage
    /// - Parameters:
    ///   - image: Original image
    ///   - maxHeight: Maximum height for thumbnail
    /// - Returns: Thumbnail image
    func createThumbnail(from image: UIImage, maxHeight: CGFloat = 200) -> UIImage? {
        let scale = min(1.0, maxHeight / image.size.height)
        let thumbnailSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        
        UIGraphicsBeginImageContextWithOptions(thumbnailSize, false, 0.0)
        defer { UIGraphicsEndImageContext() }
        image.draw(in: CGRect(origin: .zero, size: thumbnailSize))
        return UIGraphicsGetImageFromCurrentImageContext() ?? image
    }
}
