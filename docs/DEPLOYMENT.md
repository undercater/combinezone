# Combinezone - Deployment Guide

## Production Deployment Checklist

### Pre-Deployment

- [ ] All environment variables configured
- [ ] Database migrations applied
- [ ] Edge Functions deployed and tested
- [ ] Storage buckets created and configured
- [ ] RLS policies enabled and tested
- [ ] API keys secured (not in code)
- [ ] Error tracking configured (Sentry/Crashlytics)

### Supabase Production Setup

#### 1. Create Production Project

```bash
# Via Supabase Dashboard
# Create new project: combinezone-production
# Note: project-ref and keys
```

#### 2. Database Setup

```sql
-- Run all migrations from backend-architecture-plan.md
-- Verify tables created:
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public';
```

#### 3. Storage Buckets

```bash
# Create storage bucket via Dashboard:
# Storage > Buckets > New Bucket
# Name: search-images
# Public: false (use signed URLs)
```

#### 4. Edge Functions Deployment

```bash
# Set production project
supabase link --project-ref <production-ref>

# Deploy all functions
supabase functions deploy device-check --no-verify-jwt
supabase functions deploy search-product --no-verify-jwt
supabase functions deploy search-history --no-verify-jwt
supabase functions deploy update-credits --no-verify-jwt
```

#### 5. Environment Variables (Supabase Dashboard)

Go to: Project Settings > Edge Functions > Secrets

```
GOOGLE_CLOUD_VISION_PROJECT_ID=<your-project-id>
GOOGLE_CLOUD_VISION_API_KEY=<your-api-key>
GOOGLE_CLOUD_VISION_ENDPOINT=https://vision.googleapis.com/v1/images:annotate
SUPABASE_SERVICE_ROLE_KEY=<service-role-key>
APPLE_IAP_SHARED_SECRET=<shared-secret>
```

### iOS App Deployment

#### 1. App Store Connect Setup

- Create app in App Store Connect
- Configure App ID and Bundle ID
- Set up In-App Purchase products:
  - `com.combinezone.credits_10` - $0.99
  - `com.combinezone.credits_50` - $3.99
  - `com.combinezone.credits_100` - $6.99

#### 2. Build Configuration

```swift
// Config.swift
enum Config {
    #if DEBUG
    static let supabaseURL = "https://xxx-dev.supabase.co"
    static let supabaseKey = "dev-anon-key"
    #else
    static let supabaseURL = "https://xxx-prod.supabase.co"
    static let supabaseKey = "prod-anon-key"
    #endif
}
```

#### 3. Archive & Upload

```bash
# Build for App Store
xcodebuild archive \
  -scheme combinezone \
  -archivePath ./build/combinezone.xcarchive \
  -configuration Release

# Upload to App Store Connect
xcodebuild -exportArchive \
  -archivePath ./build/combinezone.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath ./build
```

#### 4. TestFlight

- Upload build to TestFlight
- Invite internal testers
- Test IAP, API calls, camera functionality
- Monitor crash reports

### Monitoring & Logging

#### Supabase Logs

- Monitor Edge Function logs: Dashboard > Edge Functions > Logs
- Set up alerts for error rates > 5%
- Monitor database query performance

#### iOS Crash Reporting

- Integrate Firebase Crashlytics or Sentry
- Track API errors, crashes, performance metrics

### Rollback Plan

If deployment fails:

1. **Database:** Restore from backup (Supabase daily backups)
2. **Edge Functions:** Revert to previous version
3. **iOS App:** Submit new build with fixes

### Post-Deployment

- [ ] Monitor error rates (first 24 hours)
- [ ] Check API response times
- [ ] Verify IAP purchases working
- [ ] Test on multiple devices
- [ ] Review user feedback

## Environment Variables Reference

### Required for Production

| Variable | Source | Purpose |
|----------|--------|---------|
| `SUPABASE_URL` | Supabase Dashboard | Backend connection |
| `SUPABASE_ANON_KEY` | Supabase Dashboard | Client-side auth |
| `GOOGLE_CLOUD_VISION_API_KEY` | Google Cloud Console | Visual search API |
| `GOOGLE_CLOUD_VISION_PROJECT_ID` | Google Cloud Console | Project identifier |
| `APPLE_IAP_SHARED_SECRET` | App Store Connect | IAP verification |

### Security Notes

- **Never** commit `.env` files to git
- Use Supabase secrets for Edge Functions
- Rotate API keys quarterly
- Use different keys for dev/staging/prod

