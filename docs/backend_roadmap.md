# Combinezone - Backend Implementation Roadmap

**Purpose:** Step-by-step executable plan for implementing the Combinezone backend infrastructure and APIs.

**Total Timeline:** ~28 days (MVP: ~20 days, Production: ~28 days)

---

## Prerequisites Checklist

Before starting, ensure you have:

- [x] Supabase account created
- [ ] Google Cloud account with Vision API enabled
- [ ] Apple Developer account (for DeviceCheck and IAP)
- [ ] Local development environment set up (Deno CLI installed)
- [x] Supabase CLI installed (`npm install -g supabase`)

---

## Phase 0: Setup & Infrastructure (Days 1-3)

### Step 0.1: Create Supabase Project
**Time:** 30 minutes

- [x] Go to [supabase.com](https://supabase.com) and create a new project
- [x] Note down your project URL and API keys:
  - Project URL: `https://mqobjbxwnzlpvmwooprw.supabase.co`
  - Anon Key: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...`
  - Service Role Key: `xxx`
- [x] Initialize Supabase CLI: `supabase login`
- [x] Link to your project: `supabase link --project-ref mqobjbxwnzlpvmwooprw`

**Verification:** Run `supabase status` to confirm connection.

---

### Step 0.2: Create Database Tables
**Time:** 1 hour

- [x] Open Supabase Dashboard → SQL Editor
- [x] Create `users` table (copy SQL from architecture plan)
- [x] Create `search_jobs` table
- [x] Create `search_results` table
- [x] Create `quota_log` table
- [x] Create `idempotency_log` table
- [x] Verify all tables exist: Dashboard → Table Editor

**SQL Location:** See `backend-architecture-plan.md` lines 52-145

**Verification:**
```sql
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;
```
Expected: `idempotency_log`, `quota_log`, `search_jobs`, `search_results`, `users`

---

### Step 0.3: Create Indexes
**Time:** 15 minutes

- [x] Create index on `users.device_id`
- [x] Create index on `users.apple_sub`
- [x] Create index on `search_jobs(user_id, created_at DESC)`
- [x] Create index on `search_jobs.status`
- [x] Create index on `search_results(job_id, rank)`
- [x] Create index on `quota_log(user_id, created_at DESC)`
- [x] Create index on `idempotency_log.expires_at`

**Verification:** Check indexes in Dashboard → Database → Indexes

---

### Step 0.4: Create Stored Procedures
**Time:** 45 minutes

- [x] Create `deduct_search_credit` function
- [x] Create `add_credits` function
- [ ] Test `deduct_search_credit` with sample user:
  ```sql
  SELECT deduct_search_credit('user-uuid-here');
  ```
- [ ] Test `add_credits` with sample user:
  ```sql
  SELECT add_credits('user-uuid-here', 10, 'test-tx-123');
  ```

**SQL Location:** See `backend-architecture-plan.md` lines 147-235

**Verification:** Both functions should return JSONB with `success: true`

---

### Step 0.5: Setup Storage Buckets
**Time:** 30 minutes

- [ ] Go to Dashboard → Storage
- [ ] Create bucket: `search-images`
  - Public: `false` (private)
  - File size limit: 10MB
  - Allowed MIME types: `image/jpeg`, `image/png`
- [ ] Create bucket: `search-result-cache` (optional, for future)
- [ ] Note bucket policies for later RLS setup

**Verification:** Upload a test image manually to verify bucket works

---

### Step 0.6: Configure Google Cloud Vision API
**Time:** 1 hour

- [x] Go to [Google Cloud Console](https://console.cloud.google.com)
- [x] Create new project or select existing
- [x] Enable Vision API:
  - Navigation → APIs & Services → Library
  - Search "Cloud Vision API"
  - Click "Enable"
- [x] Create API Key:
  - APIs & Services → Credentials
  - Create Credentials → API Key
  - Restrict key to Vision API only
- [x] Note down:
  - Project ID: `xxx`
  - API Key: `xxx`
  - Endpoint: `https://vision.googleapis.com/v1/images:annotate`

**Verification:** Test API with curl:
```bash
curl -X POST "https://vision.googleapis.com/v1/images:annotate?key=YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"requests":[{"image":{"content":"BASE64_IMAGE"},"features":[{"type":"WEB_DETECTION"}]}]}'
```

---

## Phase 0.5: Security Essentials (Days 4-5)

### Step 0.5.1: Enable Row-Level Security (RLS)
**Time:** 1 hour

- [x] Enable RLS on `users` table
- [x] Enable RLS on `search_jobs` table
- [x] Enable RLS on `search_results` table
- [x] Enable RLS on `quota_log` table
- [x] Enable RLS on `idempotency_log` table

**SQL Location:** See `backend-architecture-plan.md` lines 241-245

**Verification:** Try querying tables without auth - should return empty

---

### Step 0.5.2: Create RLS Policies
**Time:** 2 hours

- [x] Create `users_select_own` policy
- [x] Create `search_jobs_select_own` policy
- [x] Create `search_jobs_insert_own` policy
- [x] Create `search_results_select_own` policy
- [ ] Test policies with authenticated user
- [ ] Test policies with different user (should fail)

**SQL Location:** See `backend-architecture-plan.md` lines 247-270

**Verification:** 
- Authenticated user can see own data
- Authenticated user cannot see other users' data

---

### Step 0.5.3: Setup Environment Variables
**Time:** 30 minutes

- [x] Go to Supabase Dashboard → Project Settings → Edge Functions
- [x] Add secrets:
  - `SUPABASE_URL` = Your project URL
  - `SUPABASE_SERVICE_ROLE_KEY` = Service role key
  - [x] `GOOGLE_CLOUD_VISION_PROJECT_ID` = GCP project ID
  - [x] `GOOGLE_CLOUD_VISION_API_KEY` = GCP API key
  - [x] `GOOGLE_CLOUD_VISION_ENDPOINT` = Vision API endpoint
  - `APPLE_BUNDLE_ID` = `com.yourapp.combinezone`
  - `APPLE_TEAM_ID` = Your Apple Team ID
  - `APPLE_IAP_SHARED_SECRET` = IAP shared secret (from App Store Connect)
  - `APPLE_DEVICECHECK_KEY_ID` = DeviceCheck key ID
  - `APPLE_DEVICECHECK_PRIVATE_KEY` = DeviceCheck private key (full PEM)

**Note:** For local development, create `.env` file in `supabase/functions/` directory

**Verification:** List secrets: `supabase secrets list`

---

### Step 0.5.4: Setup Apple DeviceCheck (Optional for MVP)
**Time:** 2 hours

- [ ] Go to [Apple Developer Portal](https://developer.apple.com)
- [ ] Create DeviceCheck key:
  - Certificates, Identifiers & Profiles → Keys
  - Create new key with DeviceCheck enabled
- [ ] Download private key (.p8 file)
- [ ] Note Key ID
- [ ] Add to Supabase secrets (see Step 0.5.3)

**Note:** For MVP testing, you can skip DeviceCheck verification and use a mock function.

**Verification:** Test DeviceCheck API with sample token (or mock for MVP)

---

## Phase 1: Core API - Device Check & User Creation (Days 6-9)

### Step 1.1: Initialize Edge Function Project
**Time:** 30 minutes

- [ ] Initialize Supabase functions: `supabase functions new device-check`
- [ ] Verify function structure created:
  ```
  supabase/functions/device-check/
    └── index.ts
  ```

**Verification:** Check `supabase/functions/device-check/index.ts` exists

---

### Step 1.2: Implement DeviceCheck Function
**Time:** 4 hours

- [ ] Copy base template from architecture plan
- [ ] Implement DeviceCheck token verification (or mock for MVP)
- [ ] Implement user lookup by `device_id`
- [ ] Implement new user creation with 10 free credits
- [ ] Add error handling
- [ ] Add request validation

**Code Location:** See `backend-architecture-plan.md` lines 296-361

**Key Features:**
- Verify DeviceCheck token (or mock)
- Check if user exists
- Create new user if not exists
- Return user_id and credits_remaining

**Verification:** Test locally:
```bash
supabase functions serve device-check
# In another terminal:
curl -X POST http://localhost:54321/functions/v1/device-check \
  -H "Content-Type: application/json" \
  -d '{"device_id": "test-device-123", "device_check_token": "mock-token"}'
```

---

### Step 1.3: Deploy DeviceCheck Function
**Time:** 30 minutes

- [ ] Deploy function: `supabase functions deploy device-check`
- [ ] Test deployed function:
  ```bash
  curl -X POST https://xxx.supabase.co/functions/v1/device-check \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer YOUR_ANON_KEY" \
    -d '{"device_id": "test-device-123", "device_check_token": "mock-token"}'
  ```
- [ ] Verify response: Should return `user_id` and `credits_remaining: 10`

**Verification:** 
- Status code: 201 for new user, 200 for existing
- Response includes `user_id`, `credits_remaining`, `is_new`

---

### Step 1.4: Test DeviceCheck Edge Cases
**Time:** 1 hour

- [ ] Test with invalid device_check_token (should return 401)
- [ ] Test with duplicate device_id (should return existing user)
- [ ] Test with missing fields (should return 400)
- [ ] Test concurrent requests (should handle race conditions)

**Verification:** All edge cases return appropriate error codes

---

## Phase 2: Visual Search API (Days 10-14)

### Step 2.1: Initialize Search Product Function
**Time:** 30 minutes

- [ ] Create function: `supabase functions new search-product`
- [ ] Verify function structure created

**Verification:** Check `supabase/functions/search-product/index.ts` exists

---

### Step 2.2: Implement Idempotency Check
**Time:** 1 hour

- [ ] Parse `Idempotency-Key` header from request
- [ ] Query `idempotency_log` table for existing key
- [ ] Return cached response if exists
- [ ] Add to function

**Code Location:** See `backend-architecture-plan.md` lines 381-398

**Verification:** Test with same idempotency key twice - should return same response

---

### Step 2.3: Implement Credit Deduction
**Time:** 1 hour

- [ ] Call `deduct_search_credit` stored procedure
- [ ] Handle insufficient credits (return 402)
- [ ] Handle successful deduction
- [ ] Add to function

**Code Location:** See `backend-architecture-plan.md` lines 400-412

**Verification:** 
- User with credits: Should deduct and continue
- User without credits: Should return 402

---

### Step 2.4: Implement Image Upload to Storage
**Time:** 2 hours

- [ ] Decode base64 image from request
- [ ] Generate unique filename: `{user_id}/{uuid}.jpg`
- [ ] Upload to `search-images` bucket
- [ ] Get public URL for uploaded image
- [ ] Handle upload errors
- [ ] Add to function

**Code Location:** See `backend-architecture-plan.md` lines 414-427

**Verification:** 
- Image uploaded successfully
- URL is accessible
- File size validation works

---

### Step 2.5: Create Search Job Record
**Time:** 1 hour

- [ ] Insert into `search_jobs` table
- [ ] Set status to `processing`
- [ ] Store `image_url`, `category`, `credits_used`
- [ ] Get `job_id` from insert
- [ ] Add to function

**Code Location:** See `backend-architecture-plan.md` lines 429-443

**Verification:** Check `search_jobs` table - new record with status `processing`

---

### Step 2.6: Integrate Google Cloud Vision API
**Time:** 3 hours

- [ ] Build Vision API request payload
- [ ] Call Vision API endpoint (synchronous)
- [ ] Parse Web Detection response
- [ ] Extract `pagesWithMatchingImages`
- [ ] Extract `visuallySimilarImages` (fallback)
- [ ] Handle API errors and timeouts
- [ ] Add retry logic (basic)
- [ ] Add to function

**Code Location:** See `backend-architecture-plan.md` lines 445-511

**Key Features:**
- Use `WEB_DETECTION` feature type
- Max results: 20
- Parse product URLs and images
- Extract domain/source

**Verification:** 
- Vision API returns results
- Products array populated correctly
- Error handling works for API failures

---

### Step 2.7: Implement Result Parsing
**Time:** 2 hours

- [ ] Parse `pagesWithMatchingImages` (primary)
- [ ] Match with `visuallySimilarImages` for thumbnails
- [ ] Fallback to `visuallySimilarImages` if no pages
- [ ] Extract domain using `extractDomain()` helper
- [ ] Calculate similarity scores
- [ ] Rank products (1, 2, 3...)
- [ ] Add `extractDomain()` helper function

**Code Location:** See `backend-architecture-plan.md` lines 472-511, 574-580

**Verification:** 
- Products have valid URLs
- Images are extracted correctly
- Domains are categorized (amazon, trendyol, etc.)

---

### Step 2.8: Save Results to Database
**Time:** 1 hour

- [ ] Insert products into `search_results` table
- [ ] Link to `job_id`
- [ ] Store all product fields (URL, image, price, source, score, rank)
- [ ] Handle insert errors
- [ ] Add to function

**Code Location:** See `backend-architecture-plan.md` lines 513-518

**Verification:** Check `search_results` table - products linked to job_id

---

### Step 2.9: Update Job Status
**Time:** 30 minutes

- [ ] Update `search_jobs` status to `completed`
- [ ] Set `completed_at` timestamp
- [ ] Add to function

**Code Location:** See `backend-architecture-plan.md` lines 520-524

**Verification:** Job status changed to `completed` in database

---

### Step 2.10: Implement Idempotency Storage
**Time:** 30 minutes

- [ ] Store idempotency key in `idempotency_log`
- [ ] Save response data and status code
- [ ] Set expiration (24 hours)
- [ ] Add to function

**Code Location:** See `backend-architecture-plan.md` lines 526-538

**Verification:** Idempotency log entry created

---

### Step 2.11: Implement Error Handling & Rollback
**Time:** 2 hours

- [ ] Catch Vision API errors
- [ ] Rollback credit deduction on failure
- [ ] Update job status to `failed`
- [ ] Store error message and code
- [ ] Return appropriate error response
- [ ] Add to function

**Code Location:** See `backend-architecture-plan.md` lines 550-571

**Verification:** 
- Failed search returns credit
- Job marked as failed
- Error message stored

---

### Step 2.12: Deploy and Test Search Product Function
**Time:** 2 hours

- [ ] Deploy function: `supabase functions deploy search-product`
- [ ] Test with valid image and sufficient credits
- [ ] Test with insufficient credits (should return 402)
- [ ] Test with invalid image (should return 400)
- [ ] Test with duplicate idempotency key
- [ ] Test with Vision API failure (should rollback credit)

**Verification:** All test scenarios pass

---

## Phase 3: History & IAP (Days 15-16)

### Step 3.1: Implement Search History Function
**Time:** 2 hours

- [ ] Create function: `supabase functions new search-history`
- [ ] Query `search_jobs` with nested `search_results`
- [ ] Filter by `user_id` and `status = 'completed'`
- [ ] Order by `created_at DESC`
- [ ] Implement pagination (limit/offset)
- [ ] Return formatted response

**Code Location:** See `backend-architecture-plan.md` lines 596-627

**Verification:** 
- Returns user's search history
- Includes nested results
- Pagination works correctly

---

### Step 3.2: Deploy Search History Function
**Time:** 30 minutes

- [ ] Deploy function: `supabase functions deploy search-history`
- [ ] Test with user_id:
  ```bash
  curl -X POST https://xxx.supabase.co/functions/v1/search-history \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer YOUR_ANON_KEY" \
    -d '{"user_id": "xxx", "limit": 20, "offset": 0}'
  ```

**Verification:** Returns search history with results

---

### Step 3.3: Implement Apple IAP Verification (Optional for MVP)
**Time:** 4 hours

- [ ] Research Apple IAP verification endpoint
- [ ] Implement `verifyAppleIAP()` function
- [ ] Handle production and sandbox environments
- [ ] Verify receipt with Apple
- [ ] Extract transaction_id and product_id

**Note:** For MVP, can use mock verification and implement fully later.

**Verification:** IAP verification returns valid/invalid status

---

### Step 3.4: Implement Update Credits Function
**Time:** 2 hours

- [ ] Create function: `supabase functions new update-credits`
- [ ] Verify Apple IAP transaction
- [ ] Map product_id to credit amount
- [ ] Call `add_credits` stored procedure
- [ ] Handle duplicate transactions
- [ ] Return updated credit balance

**Code Location:** See `backend-architecture-plan.md` lines 629-676

**Verification:** 
- Credits added successfully
- Duplicate transactions rejected
- Balance updated correctly

---

### Step 3.5: Deploy Update Credits Function
**Time:** 30 minutes

- [ ] Deploy function: `supabase functions deploy update-credits`
- [ ] Test with mock IAP transaction
- [ ] Test with duplicate transaction (should fail)

**Verification:** Credits update correctly

---

## Phase 4: Integration & Testing (Days 17-20)

### Step 4.1: Create Test Suite
**Time:** 4 hours

- [ ] Create test script: `tests/api-tests.sh`
- [ ] Test 1: New device check (should create user with 10 credits)
- [ ] Test 2: Product search with sufficient credits (should return results)
- [ ] Test 3: Product search with insufficient credits (should return 402)
- [ ] Test 4: Duplicate search (same idempotency key, should return cached)
- [ ] Test 5: Search history (should return user's searches)
- [ ] Test 6: IAP credit purchase (should add credits)

**Test Scenarios:** See `backend-architecture-plan.md` lines 712-743

**Verification:** All tests pass

---

### Step 4.2: Performance Testing
**Time:** 2 hours

- [ ] Test search response time (should be < 5 seconds)
- [ ] Test concurrent requests (10 simultaneous searches)
- [ ] Test with large images (verify size limits)
- [ ] Test database query performance

**Verification:** 
- Response time acceptable
- No race conditions
- No memory leaks

---

### Step 4.3: Error Scenario Testing
**Time:** 2 hours

- [ ] Test with invalid image format
- [ ] Test with missing required fields
- [ ] Test with invalid user_id
- [ ] Test with Vision API timeout
- [ ] Test with Vision API rate limit
- [ ] Test with database connection failure

**Verification:** All errors handled gracefully

---

### Step 4.4: iOS Integration Testing
**Time:** 4 hours

- [ ] Integrate DeviceCheck function in iOS app
- [ ] Integrate Search Product function in iOS app
- [ ] Integrate Search History function in iOS app
- [ ] Test end-to-end flow: Camera → Crop → Search → Results
- [ ] Test error handling in iOS app
- [ ] Test credit display updates

**Code Location:** See `backend-architecture-plan.md` lines 680-710

**Verification:** Full iOS app flow works correctly

---

### Step 4.5: Documentation
**Time:** 2 hours

- [ ] Document all API endpoints
- [ ] Document request/response formats
- [ ] Document error codes
- [ ] Create API examples
- [ ] Update `API_DOCS.md`

**Verification:** Documentation complete and accurate

---

## Phase 5: Production Features (Days 21-28)

### Step 5.1: Implement Retry Logic
**Time:** 2-3 days

- [ ] Create `utils/retry.ts` helper
- [ ] Implement exponential backoff
- [ ] Add retry to Vision API calls
- [ ] Add retry to database operations
- [ ] Configure max retries (3)
- [ ] Add retry logging

**Code Location:** See `backend-architecture-plan.md` lines 747-773

**Verification:** 
- Retries work on transient failures
- Exponential backoff applied correctly
- Max retries respected

---

### Step 5.2: Implement Error i18n
**Time:** 2-3 days

- [ ] Create `errors.ts` with error messages
- [ ] Add English messages
- [ ] Add Turkish messages
- [ ] Implement `getErrorMessage()` function
- [ ] Update all error responses to use i18n
- [ ] Get user language from `users` table

**Code Location:** See `backend-architecture-plan.md` lines 775-797

**Verification:** 
- Errors return in user's language
- Fallback to English works

---

### Step 5.3: Implement Rate Limiting
**Time:** 2 days

- [ ] Research Supabase rate limiting options
- [ ] Implement rate limit check function
- [ ] Add rate limits per user tier:
  - Guest: 10 searches/hour
  - Premium: 100 searches/hour
- [ ] Add rate limit headers to responses
- [ ] Return 429 status on limit exceeded

**Code Location:** See `backend-architecture-plan.md` lines 799-819

**Note:** May require Redis or Supabase rate limiting feature.

**Verification:** 
- Rate limits enforced correctly
- Headers include limit info
- 429 returned when exceeded

---

### Step 5.4: Monitoring & Logging
**Time:** 1 day

- [ ] Setup Supabase function logs monitoring
- [ ] Add structured logging to all functions
- [ ] Monitor error rates
- [ ] Monitor API response times
- [ ] Setup alerts for critical errors

**Verification:** Logs accessible and useful

---

### Step 5.5: Security Audit
**Time:** 1 day

- [ ] Review all RLS policies
- [ ] Review input validation
- [ ] Review authentication/authorization
- [ ] Review API key security
- [ ] Review error message information leakage
- [ ] Test SQL injection prevention
- [ ] Test XSS prevention

**Verification:** Security issues identified and fixed

---

## Completion Checklist

### MVP (Day 20)
- [x] All database tables created
- [x] All stored procedures working
- [x] RLS policies configured
- [ ] DeviceCheck function deployed
- [ ] Search Product function deployed
- [ ] Search History function deployed
- [ ] Update Credits function deployed
- [ ] All tests passing
- [ ] iOS integration complete
- [ ] Documentation complete

### Production (Day 28)
- [ ] Retry logic implemented
- [ ] Error i18n implemented
- [ ] Rate limiting implemented
- [ ] Monitoring setup
- [ ] Security audit complete
- [ ] Performance optimized
- [ ] Production deployment verified

---

## Quick Reference

### Function Deployment Commands
```bash
# Deploy single function
supabase functions deploy function-name

# Deploy all functions
supabase functions deploy

# Test locally
supabase functions serve function-name
```

### Database Access
```bash
# Open SQL editor
supabase db open

# Run migrations
supabase db push

# View logs
supabase functions logs function-name
```

### Testing Endpoints
```bash
# Base URL
https://xxx.supabase.co/functions/v1/

# Device Check
POST /device-check

# Search Product
POST /search-product

# Search History
POST /search-history

# Update Credits
POST /update-credits
```

---

## Notes

- **MVP Focus:** Prioritize core search functionality. DeviceCheck and IAP can be mocked initially.
- **Testing:** Test each step before moving to the next.
- **Documentation:** Update docs as you implement.
- **Error Handling:** Always handle errors gracefully.
- **Security:** Never skip RLS policies or input validation.

---

**Last Updated:** [Date]
**Status:** Ready for Implementation

