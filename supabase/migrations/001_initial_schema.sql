-- ==========================================
-- Combinezone Database Schema
-- Initial migration: Create all tables, indexes, and stored procedures
-- ==========================================

-- ==========================================
-- TABLE: users (DeviceCheck + Apple Sign In)
-- ==========================================
CREATE TABLE IF NOT EXISTS public.users (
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

CREATE INDEX IF NOT EXISTS idx_users_device_id ON users(device_id);
CREATE INDEX IF NOT EXISTS idx_users_apple_sub ON users(apple_sub);

-- ==========================================
-- TABLE: search_jobs (Google Cloud Vision Web Detection)
-- ==========================================
CREATE TABLE IF NOT EXISTS public.search_jobs (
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

CREATE INDEX IF NOT EXISTS idx_search_jobs_user ON search_jobs(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_search_jobs_status ON search_jobs(status);

-- ==========================================
-- TABLE: search_results (Found products)
-- ==========================================
CREATE TABLE IF NOT EXISTS public.search_results (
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

CREATE INDEX IF NOT EXISTS idx_search_results_job ON search_results(job_id, rank);

-- ==========================================
-- TABLE: quota_log (Credit transactions)
-- ==========================================
CREATE TABLE IF NOT EXISTS public.quota_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    job_id UUID REFERENCES search_jobs(job_id) ON DELETE SET NULL,
    change INTEGER NOT NULL, -- -1 (search), +10 (purchase)
    reason TEXT NOT NULL,
    transaction_id TEXT UNIQUE, -- Apple IAP transaction ID
    balance_after INTEGER,
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_quota_log_user ON quota_log(user_id, created_at DESC);

-- ==========================================
-- TABLE: idempotency_log (Double-click prevention)
-- ==========================================
CREATE TABLE IF NOT EXISTS public.idempotency_log (
    idempotency_key UUID PRIMARY KEY,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    job_id UUID REFERENCES search_jobs(job_id) ON DELETE SET NULL,
    operation_type TEXT NOT NULL, -- search, purchase
    response_data JSONB,
    status_code INTEGER,
    created_at TIMESTAMPTZ DEFAULT now(),
    expires_at TIMESTAMPTZ DEFAULT now() + INTERVAL '24 hours'
);

CREATE INDEX IF NOT EXISTS idx_idempotency_expires ON idempotency_log(expires_at);

-- ==========================================
-- STORED PROCEDURES
-- ==========================================

-- Credit deduction (race condition safe)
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

-- Credit addition (with IAP)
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

