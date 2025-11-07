# Combinezone - Setup & Development Guide

## Prerequisites

- macOS (for iOS development)
- Xcode 15.0+
- Swift 5.9+
- Node.js 18+ (for Supabase CLI)
- Supabase account
- Google Cloud Vision API key
- Apple Developer account

## Local Development Setup

### 1. Clone Repository

```bash
git clone <repository-url>
cd combinezone
```

### 2. iOS Project Setup

```bash
# Open Xcode project
open combinezone.xcodeproj

# Install Swift packages (if any)
# File > Packages > Resolve Package Versions
```

### 3. Supabase Setup

```bash
# Install Supabase CLI
brew install supabase/tap/supabase

# Login to Supabase
supabase login

# Link to your project
supabase link --project-ref <your-project-ref>

# Start local Supabase (optional, for local testing)
supabase start
```

### 4. Environment Variables

Create `.env` file in project root:

```bash
# Supabase
SUPABASE_URL=https://xxx.supabase.co
SUPABASE_ANON_KEY=xxx
SUPABASE_SERVICE_ROLE_KEY=xxx

# Google Cloud Vision API
GOOGLE_CLOUD_VISION_PROJECT_ID=xxx
GOOGLE_CLOUD_VISION_API_KEY=xxx
GOOGLE_CLOUD_VISION_ENDPOINT=https://vision.googleapis.com/v1/images:annotate

# Apple
APPLE_BUNDLE_ID=com.yourapp.combinezone
APPLE_TEAM_ID=xxx
APPLE_IAP_SHARED_SECRET=xxx
```

### 5. Database Schema Setup

Run SQL migrations from `backend-architecture-plan.md`:

```bash
# Via Supabase Dashboard SQL Editor
# Or via CLI:
supabase db push
```

### 6. Camera Setup

```bash
# Camera permissions already handled in iOS
# No additional model setup needed
# Google Vision API handles all detection
```

### 7. Edge Functions Setup

```bash
# Deploy Edge Functions
supabase functions deploy device-check
supabase functions deploy search-product
supabase functions deploy search-history
supabase functions deploy update-credits
```

## Testing Setup

### Unit Tests

```bash
# Run iOS unit tests
xcodebuild test -scheme combinezone -destination 'platform=iOS Simulator,name=iPhone 15'
```

### Integration Tests

- Test API endpoints with Postman/curl
- Test Edge Functions locally: `supabase functions serve`

## Common Issues

### Issue: Supabase connection failed
- Check `.env` file exists
- Verify SUPABASE_URL and keys are correct
- Check network connectivity

### Issue: Camera permission denied
- Check Info.plist includes NSCameraUsageDescription
- Test permission flow in app

### Issue: Edge Function deployment fails
- Verify Supabase CLI is logged in
- Check function code syntax
- Review Supabase dashboard logs

## Next Steps

1. Complete database schema setup
2. Deploy Edge Functions
3. Configure iOS app with environment variables
4. Test camera capture and upload
5. Test API integration

