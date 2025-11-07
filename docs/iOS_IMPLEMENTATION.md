# Combinezone - iOS Implementation Guide

## Project Structure

```
combinezone/
├── combinezone/
│   ├── Models/
│   │   ├── User.swift
│   │   ├── SearchJob.swift
│   │   ├── Product.swift
│   │   └── Credit.swift
│   ├── Views/
│   │   ├── Camera/
│   │   │   └── CameraView.swift
│   │   ├── Search/
│   │   │   ├── ConfirmView.swift
│   │   │   ├── ResultsView.swift
│   │   │   └── ProductDetailView.swift
│   │   └── Profile/
│   │       ├── ProfileView.swift
│   │       └── CreditsView.swift
│   ├── Services/
│   │   ├── APIService.swift
│   │   ├── AuthService.swift
│   │   └── IAPService.swift
│   ├── Utils/
│   │   ├── Colors.swift
│   │   └── Extensions.swift
│   └── combinezoneApp.swift
└── combinezone.xcodeproj
```

## Core Components

### 1. Camera View

```swift
// CameraView.swift
import SwiftUI
import AVFoundation

struct CameraView: View {
    @StateObject private var camera = CameraManager()
    @State private var capturedImage: UIImage?
    
    var body: some View {
        ZStack {
            CameraPreview(camera: camera)
            
            VStack {
                Spacer()
                HStack {
                    Button("Gallery") { 
                        // Open gallery picker
                        openGallery()
                    }
                    Spacer()
                    CaptureButton(action: capturePhoto)
                    Spacer()
                    CreditsBadge(count: 8)
                }
                .padding()
            }
        }
        .onAppear {
            camera.startSession()
        }
        .sheet(item: $capturedImage) { image in
            ConfirmView(image: image)
        }
    }
    
    private func capturePhoto() {
        camera.capturePhoto { image in
            capturedImage = image
            // Navigate to ConfirmView with captured image
        }
    }
    
    private func openGallery() {
        // Open UIImagePickerController
        // On selection, navigate to ConfirmView
    }
}
```

### 3. API Service

```swift
// APIService.swift
import Foundation

class APIService {
    static let shared = APIService()
    private let baseURL = "https://xxx.supabase.co/functions/v1"
    private let apiKey = "your-anon-key"
    
    func searchProduct(image: UIImage, category: String) async throws -> SearchResponse {
        let idempotencyKey = UUID().uuidString
        
        // Convert image to base64
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw APIError.invalidImage
        }
        let base64Image = imageData.base64EncodedString()
        
        // Create request
        var request = URLRequest(url: URL(string: "\(baseURL)/search-product")!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue(idempotencyKey, forHTTPHeaderField: "Idempotency-Key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = SearchRequest(
            user_id: AuthService.shared.currentUserId,
            image_base64: base64Image,
            category: category
        )
        request.httpBody = try JSONEncoder().encode(body)
        
        // Perform request
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        if httpResponse.statusCode == 402 {
            throw APIError.insufficientCredits
        }
        
        guard httpResponse.statusCode == 200 else {
            let error = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw APIError.serverError(error?.error ?? "unknown")
        }
        
        return try JSONDecoder().decode(SearchResponse.self, from: data)
    }
}
```

### 4. IAP Service

```swift
// IAPService.swift
import StoreKit

class IAPService: NSObject, ObservableObject {
    @Published var products: [Product] = []
    @Published var purchasedCredits: Int = 0
    
    func loadProducts() async {
        let productIDs = [
            "com.combinezone.credits_10",
            "com.combinezone.credits_50",
            "com.combinezone.credits_100"
        ]
        
        do {
            products = try await Product.products(for: productIDs)
        } catch {
            print("Failed to load products: \(error)")
        }
    }
    
    func purchase(_ product: Product) async throws {
        let result = try await product.purchase()
        
        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await transaction.finish()
            
            // Notify backend
            try await APIService.shared.updateCredits(
                transactionID: String(transaction.id),
                productID: product.id
            )
            
        case .userCancelled:
            throw IAPError.userCancelled
        case .pending:
            throw IAPError.pending
        @unknown default:
            throw IAPError.unknown
        }
    }
    
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw IAPError.unverified
        case .verified(let safe):
            return safe
        }
    }
}
```

### 5. Color System

```swift
// Colors.swift
import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

enum AppColors {
    static let primaryRed = Color(hex: "#E60023")
    static let cherryRed = Color(hex: "#C41E3A")
    static let butterYellow = Color(hex: "#F4D03F")
    static let auraIndigo = Color(hex: "#4B0082")
    static let dillGreen = Color(hex: "#7CB342")
    static let alpineOat = Color(hex: "#E8DCC8")
    
    static let background = Color(hex: "#FFFFFF")
    static let backgroundSecondary = Color(hex: "#F7F7F7")
    static let textPrimary = Color(hex: "#211922")
    static let textSecondary = Color(hex: "#5F5F5F")
    static let border = Color(hex: "#EFEFEF")
}
```

## Testing

### Unit Tests
```swift
// APIServiceTests.swift
import XCTest
@testable import combinezone

class APIServiceTests: XCTestCase {
    func testSearchProductSuccess() async throws {
        let service = APIService.shared
        let image = UIImage(systemName: "photo")!
        let response = try await service.searchProduct(image: image, category: "sneaker")
        
        XCTAssertNotNil(response.job_id)
        XCTAssertGreaterThan(response.results.count, 0)
    }
}
```

## Performance Optimization

### Image Compression
- Compress images before upload (0.8 quality)
- Resize large images to max 2048x2048
- Use JPEG format (smaller than PNG)

### Caching
- Cache search results locally
- Store images in cache directory
- Clear cache after 7 days

### Background Processing
- Process image compression on background queue
- Update UI on main queue only

## Common Issues & Solutions

### Issue: Image upload too slow
- Compress images before upload (0.8 quality)
- Resize large images to max 2048x2048
- Show progress indicator during upload

### Issue: Camera permission denied
- Show permission explanation screen
- Link to Settings app
- Provide gallery fallback

### Issue: API timeout
- Increase timeout to 10 seconds
- Show loading indicator
- Implement retry logic

