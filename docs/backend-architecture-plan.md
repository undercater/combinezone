# Combinezone - Backend Architecture Plan

Backend architecture plan for a photo-to-product search application, **inspired by Rendio AI backend architecture**, but focused on visual search instead of video generation.[1][2]

## System Architecture Overview

```
┌─────────────────────────────────────────┐
│   iOS App (Swift/SwiftUI)               │
│   - Camera capture                      │
│   - Crop & Upload                       │
└──────────────┬──────────────────────────┘
               │ HTTPS
               ▼
┌─────────────────────────────────────────┐
│   Supabase Backend                      │
│   ┌─────────────────────────────────┐   │
│   │  Edge Functions (Deno/TS)       │   │
│   │  - /search-product              │   │
│   │  - /get-search-status           │   │
│   │  - /search-history              │   │
│   │  - /device/check                │   │
│   └───────────┬─────────────────────┘   │
│               │                          │
│   ┌───────────▼─────────────────────┐   │
│   │  PostgreSQL Database            │   │
│   │  - users                        │   │
│   │  - search_jobs                  │   │
│   │  - search_results               │   │
│   │  - quota_log                    │   │
│   │  - idempotency_log              │   │
│   └───────────┬─────────────────────┘   │
│               │                          │
│   ┌───────────▼─────────────────────┐   │
│   │  Storage                        │   │
│   │  - Cropped images               │   │
│   │  - Search result cache          │   │
│   └─────────────────────────────────┘   │
└──────────────┬──────────────────────────┘
               │ External API
               ▼
┌─────────────────────────────────────────┐
│   Google Cloud Vision API               │
│   (Web Detection)                       │
└─────────────────────────────────────────┘
```

## Phase 0: Setup & Infrastructure (2-3 days)

### Supabase Project Setup

```sql
-- ==========================================
-- TABLE: users (DeviceCheck + Apple Sign In)
-- ==========================================
CREATE TABLE public.users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT,
    device_id TEXT UNIQUE,
    apple_sub TEXT UNIQUE,
    is_guest BOOLEAN DEFAULT true,
    credits_remaining INTEGER DEFAULT 10, -- First 10 free searches
    credits_total INTEGER DEFAULT 10,
    language TEXT DEFAULT 'en',
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now(),
    
    CONSTRAINT users_identity_check CHECK (
        (email IS NOT NULL) OR (device_id IS NOT NULL)
    )
);

CREATE INDEX idx_users_device_id ON users(device_id);
CREATE INDEX idx_users_apple_sub ON users(apple_sub);

-- ==========================================
-- TABLE: search_jobs (Google Cloud Vision Web Detection)
-- ==========================================
CREATE TABLE public.search_jobs (
    job_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    image_url TEXT NOT NULL, -- Supabase Storage URL
    category TEXT DEFAULT 'sneaker', -- sneaker, clothing, bag, etc.
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'completed', 'failed')),
    credits_used INTEGER DEFAULT 1, -- 1 credit per search
    error_message TEXT,
    error_code TEXT,
    provider TEXT DEFAULT 'google_vision', -- google_vision
    provider_job_id TEXT,
    created_at TIMESTAMPTZ DEFAULT now(),
    completed_at TIMESTAMPTZ
);

CREATE INDEX idx_search_jobs_user ON search_jobs(user_id, created_at DESC);
CREATE INDEX idx_search_jobs_status ON search_jobs(status);

-- ==========================================
-- TABLE: search_results (Found products)
-- ==========================================
CREATE TABLE public.search_results (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    job_id UUID NOT NULL REFERENCES search_jobs(job_id) ON DELETE CASCADE,
    product_url TEXT NOT NULL,
    image_url TEXT NOT NULL,
    price TEXT,
    source TEXT, -- amazon, trendyol, aliexpress
    similarity_score DECIMAL(3,2), -- 0.00 - 1.00
    rank INTEGER, -- 1, 2, 3...
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_search_results_job ON search_results(job_id, rank);

-- ==========================================
-- TABLE: quota_log (Credit transactions)
-- ==========================================
CREATE TABLE public.quota_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    job_id UUID REFERENCES search_jobs(job_id) ON DELETE SET NULL,
    change INTEGER NOT NULL, -- -1 (search), +10 (purchase)
    reason TEXT NOT NULL,
    transaction_id TEXT UNIQUE, -- Apple IAP transaction ID
    balance_after INTEGER,
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_quota_log_user ON quota_log(user_id, created_at DESC);

-- ==========================================
-- TABLE: idempotency_log (Double-click prevention)
-- ==========================================
CREATE TABLE public.idempotency_log (
    idempotency_key UUID PRIMARY KEY,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    job_id UUID REFERENCES search_jobs(job_id) ON DELETE SET NULL,
    operation_type TEXT NOT NULL, -- search, purchase
    response_data JSONB,
    status_code INTEGER,
    created_at TIMESTAMPTZ DEFAULT now(),
    expires_at TIMESTAMPTZ DEFAULT now() + INTERVAL '24 hours'
);

CREATE INDEX idx_idempotency_expires ON idempotency_log(expires_at);
```

### Stored Procedures (Atomic Operations)

```sql
-- ==========================================
-- Credit deduction (race condition safe)
-- ==========================================
CREATE OR REPLACE FUNCTION deduct_search_credit(
    p_user_id UUID,
    p_job_id UUID DEFAULT NULL
) RETURNS JSONB AS $$
DECLARE
    current_credits INTEGER;
    new_balance INTEGER;
BEGIN
    SELECT credits_remaining INTO current_credits
    FROM users
    WHERE id = p_user_id
    FOR UPDATE; -- Row lock
    
    IF current_credits < 1 THEN
        RETURN jsonb_build_object(
            'success', false,
            'error', 'insufficient_credits',
            'current_credits', current_credits
        );
    END IF;
    
    UPDATE users
    SET credits_remaining = credits_remaining - 1,
        updated_at = now()
    WHERE id = p_user_id
    RETURNING credits_remaining INTO new_balance;
    
    INSERT INTO quota_log (user_id, job_id, change, reason, balance_after)
    VALUES (p_user_id, p_job_id, -1, 'product_search', new_balance);
    
    RETURN jsonb_build_object(
        'success', true,
        'credits_remaining', new_balance
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ==========================================
-- Credit addition (with IAP)
-- ==========================================
CREATE OR REPLACE FUNCTION add_credits(
    p_user_id UUID,
    p_amount INTEGER,
    p_transaction_id TEXT
) RETURNS JSONB AS $$
DECLARE
    new_balance INTEGER;
    existing_tx BOOLEAN;
BEGIN
    -- Duplicate transaction check
    SELECT EXISTS(
        SELECT 1 FROM quota_log 
        WHERE transaction_id = p_transaction_id
    ) INTO existing_tx;
    
    IF existing_tx THEN
        RETURN jsonb_build_object(
            'success', false,
            'error', 'duplicate_transaction'
        );
    END IF;
    
    UPDATE users
    SET credits_remaining = credits_remaining + p_amount,
        credits_total = credits_total + p_amount,
        updated_at = now()
    WHERE id = p_user_id
    RETURNING credits_remaining INTO new_balance;
    
    INSERT INTO quota_log (
        user_id, change, reason, balance_after, transaction_id
    ) VALUES (
        p_user_id, p_amount, 'iap_purchase', new_balance, p_transaction_id
    );
    
    RETURN jsonb_build_object(
        'success', true,
        'credits_added', p_amount,
        'credits_remaining', new_balance
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

## Phase 0.5: Security Essentials (2 days)

### Row-Level Security (RLS)

```sql
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE search_jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE search_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE quota_log ENABLE ROW LEVEL SECURITY;

-- Users can only see their own profile
CREATE POLICY "users_select_own"
ON users FOR SELECT
USING (auth.uid() = id OR device_id = current_setting('app.device_id', true));

-- Search jobs: users can only see their own searches
CREATE POLICY "search_jobs_select_own"
ON search_jobs FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "search_jobs_insert_own"
ON search_jobs FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- Search results: users can only see their own results
CREATE POLICY "search_results_select_own"
ON search_results FOR SELECT
USING (
    EXISTS(
        SELECT 1 FROM search_jobs
        WHERE search_jobs.job_id = search_results.job_id
        AND search_jobs.user_id = auth.uid()
    )
);
```

### Environment Variables

```bash
# .env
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
APPLE_DEVICECHECK_KEY_ID=xxx
APPLE_DEVICECHECK_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----..."
```

## Phase 1: Core API - Device Check & User Creation (3-4 days)

### Edge Function: `/device/check`

```typescript
// supabase/functions/device-check/index.ts
import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

serve(async (req) => {
  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
  )

  const { device_id, device_check_token } = await req.json()

  // 1. Verify DeviceCheck token with Apple
  const isValid = await verifyDeviceCheckToken(device_check_token)
  if (!isValid) {
    return new Response(
      JSON.stringify({ error: 'invalid_device_token' }),
      { status: 401 }
    )
  }

  // 2. Check if user exists
  const { data: existingUser } = await supabase
    .from('users')
    .select('*')
    .eq('device_id', device_id)
    .single()

  if (existingUser) {
    return new Response(
      JSON.stringify({
        user_id: existingUser.id,
        credits_remaining: existingUser.credits_remaining,
        is_new: false
      }),
      { status: 200 }
    )
  }

  // 3. Create new user (10 free credits)
  const { data: newUser, error } = await supabase
    .from('users')
    .insert({
      device_id,
      is_guest: true,
      credits_remaining: 10,
      credits_total: 10
    })
    .select()
    .single()

  if (error) throw error

  return new Response(
    JSON.stringify({
      user_id: newUser.id,
      credits_remaining: 10,
      is_new: true
    }),
    { status: 201 }
  )
})
```

## Phase 2: Visual Search API (4-5 days)

### Edge Function: `/search-product`

**Important Note:** Google Cloud Vision API supports **synchronous responses** for Web Detection. Visual search typically completes in 1-3 seconds, so a **synchronous approach** is used.

```typescript
// supabase/functions/search-product/index.ts
import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

serve(async (req) => {
  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
  )

  // 1. Parse request
  const idempotencyKey = req.headers.get('Idempotency-Key')
  const { user_id, image_base64, category } = await req.json()

  // 2. Check idempotency (prevent double-click)
  if (idempotencyKey) {
    const { data: existing } = await supabase
      .from('idempotency_log')
      .select('*')
      .eq('idempotency_key', idempotencyKey)
      .single()

    if (existing) {
      return new Response(
        JSON.stringify(existing.response_data),
        { status: existing.status_code }
      )
    }
  }

  // 3. Deduct credit (atomic)
  const { data: creditResult } = await supabase
    .rpc('deduct_search_credit', { p_user_id: user_id })

  if (!creditResult.success) {
    return new Response(
      JSON.stringify({ 
        error: creditResult.error,
        credits_remaining: creditResult.current_credits 
      }),
      { status: 402 } // Payment Required
    )
  }

  // 4. Upload image to Storage
  const imageBuffer = Uint8Array.from(atob(image_base64), c => c.charCodeAt(0))
  const fileName = `${user_id}/${crypto.randomUUID()}.jpg`
  
  const { data: uploadData, error: uploadError } = await supabase
    .storage
    .from('search-images')
    .upload(fileName, imageBuffer, { contentType: 'image/jpeg' })

  if (uploadError) throw uploadError

  const imageUrl = supabase.storage
    .from('search-images')
    .getPublicUrl(fileName).data.publicUrl

  // 5. Create search job
  const { data: job, error: jobError } = await supabase
    .from('search_jobs')
    .insert({
      user_id,
      image_url: imageUrl,
      category,
      status: 'processing',
      credits_used: 1,
      provider: 'google_vision'
    })
    .select()
    .single()

  if (jobError) throw jobError

  // 6. Call Google Cloud Vision API Web Detection (SYNCHRONOUS)
  try {
    const visionEndpoint = `${Deno.env.get('GOOGLE_CLOUD_VISION_ENDPOINT')}?key=${Deno.env.get('GOOGLE_CLOUD_VISION_API_KEY')}`
    
    const visionRequest = {
      requests: [{
        image: {
          content: image_base64
        },
        features: [{
          type: 'WEB_DETECTION',
          maxResults: 20
        }]
      }]
    }

    const visionResponse = await fetch(visionEndpoint, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify(visionRequest)
    })

    const visionData = await visionResponse.json()

    // 7. Parse results from Web Detection
    const webDetection = visionData.responses[0]?.webDetection
    const products = []
    
    // Primary: Use pages with matching images (most relevant for product pages)
    if (webDetection?.pagesWithMatchingImages && webDetection.pagesWithMatchingImages.length > 0) {
      // Get visually similar images for thumbnails
      const similarImages = webDetection.visuallySimilarImages || []
      
      products.push(...webDetection.pagesWithMatchingImages
        .slice(0, 20)
        .map((page, index) => {
          // Try to match with visually similar image URL for thumbnail
          const matchedImage = similarImages[index]?.url || null
          
          return {
            product_url: page.url,
            image_url: matchedImage || page.url, // Use page URL as fallback
            price: null, // Price extraction requires additional parsing from page content
            source: extractDomain(page.url),
            similarity_score: page.score || 0.5,
            rank: index + 1
          }
        })
      )
    }
    
    // Fallback: Use visually similar images if no pages found
    if (products.length === 0 && webDetection?.visuallySimilarImages) {
      products.push(...webDetection.visuallySimilarImages
        .slice(0, 20)
        .map((image, index) => ({
          product_url: image.url || null,
          image_url: image.url,
          price: null,
          source: image.url ? extractDomain(image.url) : 'unknown',
          similarity_score: image.score || 0.5,
          rank: index + 1
        }))
      )
    }

    // 8. Save results to database
    await supabase
      .from('search_results')
      .insert(
        products.map(p => ({ job_id: job.job_id, ...p }))
      )

    // 9. Update job status
    await supabase
      .from('search_jobs')
      .update({ status: 'completed', completed_at: new Date().toISOString() })
      .eq('job_id', job.job_id)

    // 10. Store idempotency
    if (idempotencyKey) {
      await supabase
        .from('idempotency_log')
        .insert({
          idempotency_key: idempotencyKey,
          user_id,
          job_id: job.job_id,
          operation_type: 'search',
          response_data: { job_id: job.job_id, status: 'completed' },
          status_code: 200
        })
    }

    return new Response(
      JSON.stringify({
        job_id: job.job_id,
        status: 'completed',
        results_count: products.length,
        credits_remaining: creditResult.credits_remaining
      }),
      { status: 200 }
    )

  } catch (error) {
    // Rollback: Return credit
    await supabase.rpc('add_credits', {
      p_user_id: user_id,
      p_amount: 1,
      p_transaction_id: `rollback_${job.job_id}`
    })

    await supabase
      .from('search_jobs')
      .update({ 
        status: 'failed', 
        error_message: error.message,
        completed_at: new Date().toISOString()
      })
      .eq('job_id', job.job_id)

    return new Response(
      JSON.stringify({ error: 'search_failed', details: error.message }),
      { status: 500 }
    )
  }
})

function extractDomain(url: string): string {
  const domain = new URL(url).hostname
  if (domain.includes('amazon')) return 'amazon'
  if (domain.includes('trendyol')) return 'trendyol'
  if (domain.includes('aliexpress')) return 'aliexpress'
  return 'other'
}
```

### Why Synchronous Approach?

Google Cloud Vision API supports **synchronous responses** for Web Detection. The API typically responds in 1-3 seconds, making it ideal for real-time visual search.

**Benefits:**
- Fast response time (1-3 seconds)
- Simple implementation (no polling needed)
- Better user experience (immediate results)

**Note:** For high-volume scenarios, consider implementing caching or async processing with job queues.

## Phase 3: History & IAP (2 days)

### Edge Function: `/search-history`

```typescript
// supabase/functions/search-history/index.ts
serve(async (req) => {
  const { user_id, limit = 20, offset = 0 } = await req.json()

  const { data: jobs } = await supabase
    .from('search_jobs')
    .select(`
      job_id,
      image_url,
      category,
      status,
      created_at,
      search_results (
        product_url,
        image_url,
        price,
        source,
        similarity_score,
        rank
      )
    `)
    .eq('user_id', user_id)
    .eq('status', 'completed')
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1)

  return new Response(JSON.stringify({ searches: jobs }), { status: 200 })
})
```

### Edge Function: `/update-credits`

```typescript
// supabase/functions/update-credits/index.ts
serve(async (req) => {
  const { user_id, transaction_id, product_id } = await req.json()

  // 1. Verify with Apple IAP
  const appleVerification = await verifyAppleIAP(transaction_id)
  if (!appleVerification.valid) {
    return new Response(
      JSON.stringify({ error: 'invalid_purchase' }),
      { status: 400 }
    )
  }

  // 2. Determine credit amount
  const creditMap = {
    'com.combinezone.credits_10': 10,
    'com.combinezone.credits_50': 50,
    'com.combinezone.credits_100': 100
  }
  const credits = creditMap[product_id]

  // 3. Add credits (atomic, duplicate-safe)
  const { data: result } = await supabase
    .rpc('add_credits', {
      p_user_id: user_id,
      p_amount: credits,
      p_transaction_id: transaction_id
    })

  if (!result.success) {
    return new Response(
      JSON.stringify({ error: result.error }),
      { status: 400 }
    )
  }

  return new Response(
    JSON.stringify({
      credits_added: credits,
      credits_remaining: result.credits_remaining
    }),
    { status: 200 }
  )
})
```

## Phase 4: Integration & Testing (3-4 days)

### iOS Integration Example

```swift
// SearchService.swift
class SearchService {
    func searchProduct(image: UIImage, category: String) async throws -> SearchJob {
        let idempotencyKey = UUID().uuidString
        
        let request = SearchRequest(
            user_id: AuthManager.shared.currentUserId,
            image_base64: image.jpegData(compressionQuality: 0.8)!.base64EncodedString(),
            category: category
        )
        
        var urlRequest = URLRequest(url: URL(string: "\(Config.supabaseURL)/functions/v1/search-product")!)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue(idempotencyKey, forHTTPHeaderField: "Idempotency-Key")
        urlRequest.setValue("Bearer \(Config.supabaseAnonKey)", forHTTPHeaderField: "Authorization")
        urlRequest.httpBody = try JSONEncoder().encode(request)
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        
        if (response as? HTTPURLResponse)?.statusCode == 402 {
            throw SearchError.insufficientCredits
        }
        
        let result = try JSONDecoder().decode(SearchResponse.self, from: data)
        return result.job
    }
}
```

### Test Scenarios

```bash
# 1. New device check
curl -X POST https://xxx.supabase.co/functions/v1/device-check \
  -H "Content-Type: application/json" \
  -d '{"device_id": "test-device-123", "device_check_token": "xxx"}'

# Expected: 201 Created, 10 credits

# 2. Product search (sufficient credits)
curl -X POST https://xxx.supabase.co/functions/v1/search-product \
  -H "Content-Type: application/json" \
  -H "Idempotency-Key: $(uuidgen)" \
  -d '{"user_id": "xxx", "image_base64": "...", "category": "sneaker"}'

# Expected: 200 OK, job_id + results

# 3. Product search (insufficient credits)
# (Reduce credits to 0, try again)
# Expected: 402 Payment Required

# 4. Duplicate search (same Idempotency-Key)
# Expected: 200 OK, same job_id (credit not deducted)

# 5. IAP credit purchase
curl -X POST https://xxx.supabase.co/functions/v1/update-credits \
  -H "Content-Type: application/json" \
  -d '{"user_id": "xxx", "transaction_id": "apple-tx-123", "product_id": "com.combinezone.credits_10"}'

# Expected: 200 OK, credits_remaining: 10
```

## Phase 5: Production Features

### Retry Logic (2-3 days)

```typescript
// utils/retry.ts
async function retryWithBackoff<T>(
  fn: () => Promise<T>,
  maxRetries = 3,
  baseDelay = 1000
): Promise<T> {
  for (let attempt = 0; attempt < maxRetries; attempt++) {
    try {
      return await fn()
    } catch (error) {
      if (attempt === maxRetries - 1) throw error
      
      const delay = baseDelay * Math.pow(2, attempt) // Exponential backoff
      await new Promise(resolve => setTimeout(resolve, delay))
    }
  }
  throw new Error('Max retries exceeded')
}

// Usage
const visionResponse = await retryWithBackoff(() =>
  fetch(GOOGLE_CLOUD_VISION_ENDPOINT, { ... })
)
```

### Error Handling with i18n (2-3 days)

```typescript
// errors.ts
const ERROR_MESSAGES = {
  en: {
    insufficient_credits: 'Not enough credits. Purchase more to continue.',
    invalid_image: 'Invalid image format. Please try again.',
    search_failed: 'Search failed. Please try again later.',
    rate_limit_exceeded: 'Too many requests. Please wait a moment.'
  },
  tr: {
    insufficient_credits: 'Yetersiz kredi. Devam etmek için kredi satın alın.',
    invalid_image: 'Geçersiz görsel formatı. Lütfen tekrar deneyin.',
    search_failed: 'Arama başarısız. Lütfen daha sonra tekrar deneyin.',
    rate_limit_exceeded: 'Çok fazla istek. Lütfen bir süre bekleyin.'
  }
}

function getErrorMessage(code: string, lang: string): string {
  return ERROR_MESSAGES[lang]?.[code] || ERROR_MESSAGES.en[code]
}
```

### Rate Limiting (2 days)

```typescript
// middleware/rate-limit.ts
const RATE_LIMITS = {
  guest: { max: 10, window: 3600 }, // 10 searches/hour
  premium: { max: 100, window: 3600 } // 100 searches/hour
}

async function checkRateLimit(userId: string, tier: string): Promise<boolean> {
  const limit = RATE_LIMITS[tier]
  const key = `rate_limit:${userId}`
  
  const count = await redis.incr(key)
  if (count === 1) {
    await redis.expire(key, limit.window)
  }
  
  return count <= limit.max
}
```

## Implementation Timeline

| Phase | Feature | Duration | Cumulative |
|-------|---------|----------|------------|
| 0 | Database + Supabase Setup | 2-3 days | 3 days |
| 0.5 | Security (RLS + DeviceCheck) | 2 days | 5 days |
| 1 | User Management API | 3-4 days | 9 days |
| 2 | Visual Search API (Google Vision) | 4-5 days | 14 days |
| 3 | History + IAP | 2 days | 16 days |
| 4 | Testing + Integration | 3-4 days | **20 days (MVP)** |
| 5 | Retry Logic | 2-3 days | 23 days |
| 6 | Error i18n | 2-3 days | 26 days |
| 7 | Rate Limiting | 2 days | **28 days (Production)** |

