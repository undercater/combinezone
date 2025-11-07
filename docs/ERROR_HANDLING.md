# Combinezone - Error Handling Guide

## Error Categories

### 1. API Errors

#### 400 Bad Request
```json
{
  "error": "invalid_image",
  "message": "Image format not supported. Please use JPEG."
}
```

**Handling:**
- Show user-friendly message
- Allow retry with different image
- Log error for debugging

#### 402 Payment Required
```json
{
  "error": "insufficient_credits",
  "credits_remaining": 0,
  "message": "Not enough credits. Purchase more to continue."
}
```

**Handling:**
- Show credits modal
- Redirect to purchase screen
- Don't charge credit (already checked)

#### 500 Internal Server Error
```json
{
  "error": "search_failed",
  "details": "API timeout",
  "message": "Search failed. Please try again later."
}
```

**Handling:**
- Show retry button
- Log error with context
- Return credit to user (rollback)

### 2. Network Errors

#### No Internet Connection
```swift
// Swift example
if error.code == .notConnectedToInternet {
    showAlert("No internet connection. Please check your network.")
}
```

#### Timeout
- Retry up to 3 times with exponential backoff
- Show loading indicator
- After 3 failures, show error message

### 3. Camera/Permission Errors

#### Camera Permission Denied
```swift
// Show permission request screen
// Explain why camera is needed
// Link to Settings app
```

#### Camera Unavailable
- Show error message
- Allow gallery selection as fallback

### 4. Image Processing Errors

#### Invalid Image Format
- Show message: "Invalid image format. Please use JPEG."
- Allow user to select different image
- Don't charge credit

#### Image Too Large
- Automatically compress image
- Show progress indicator
- Retry upload if compression fails

### 5. IAP Errors

#### Purchase Failed
```swift
// Apple StoreKit error codes
switch error.code {
case .paymentCancelled:
    // User cancelled - no action needed
case .storeProductNotAvailable:
    showAlert("Product not available. Please try again.")
case .paymentNotAllowed:
    showAlert("Payment not allowed. Check your payment method.")
default:
    showAlert("Purchase failed. Please try again.")
}
```

#### Receipt Validation Failed
- Retry validation
- Show "Restore Purchases" option
- Log error for support

## Error Response Format

### Standard Error Response
```json
{
  "error": "error_code",
  "message": "User-friendly message",
  "details": "Technical details (dev only)",
  "timestamp": "2024-01-15T10:30:00Z"
}
```

### Error Codes Reference

| Code | HTTP Status | User Message |
|------|-------------|--------------|
| `invalid_image` | 400 | "Invalid image format. Please use JPEG." |
| `insufficient_credits` | 402 | "Not enough credits. Purchase more to continue." |
| `invalid_device_token` | 401 | "Device verification failed. Please restart the app." |
| `search_failed` | 500 | "Search failed. Please try again later." |
| `rate_limit_exceeded` | 429 | "Too many requests. Please wait a moment." |
| `duplicate_transaction` | 400 | "This purchase was already processed." |

## User-Facing Error Messages

### English
```swift
enum ErrorMessage {
    static let noInternet = "No internet connection. Please check your network."
    static let searchFailed = "Search failed. Please try again later."
    static let noCredits = "Not enough credits. Purchase more to continue."
    static let invalidImage = "Invalid image format. Please use JPEG."
    static let imageProcessingFailed = "Image processing failed. Please try again."
}
```

### Turkish
```swift
enum ErrorMessageTR {
    static let noInternet = "İnternet bağlantısı yok. Lütfen ağınızı kontrol edin."
    static let searchFailed = "Arama başarısız. Lütfen daha sonra tekrar deneyin."
    static let noCredits = "Yetersiz kredi. Devam etmek için kredi satın alın."
    static let invalidImage = "Geçersiz görsel formatı. Lütfen JPEG kullanın."
    static let imageProcessingFailed = "Görsel işleme başarısız. Lütfen tekrar deneyin."
}
```

## Error Logging

### What to Log
- Error code and message
- User ID (hashed)
- Timestamp
- Device info (iOS version, model)
- Request context (image size, category)
- Stack trace (for crashes)

### What NOT to Log
- Full API keys
- User images
- Personal information
- Credit card numbers

## Retry Strategy

### Exponential Backoff
```swift
func retryWithBackoff(maxRetries: Int = 3) async throws {
    var delay: TimeInterval = 1.0
    for attempt in 0..<maxRetries {
        do {
            return try await performRequest()
        } catch {
            if attempt == maxRetries - 1 { throw error }
            try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            delay *= 2 // Exponential backoff
        }
    }
}
```

## Error Recovery

### Automatic Recovery
- Network errors: Retry automatically (3 times)
- Timeout: Retry with longer timeout
- Rate limit: Wait and retry

### Manual Recovery
- Invalid image: User must select new image
- Insufficient credits: User must purchase credits
- Permission denied: User must grant permission in Settings

