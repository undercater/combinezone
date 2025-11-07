-- ==========================================
-- Row-Level Security (RLS) Policies
-- Enable RLS and create policies for all tables
-- ==========================================

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE search_jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE search_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE quota_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE idempotency_log ENABLE ROW LEVEL SECURITY;

-- ==========================================
-- USERS TABLE POLICIES
-- ==========================================

-- Users can only see their own profile
-- Note: For MVP, we'll use device_id check since we're using DeviceCheck
-- For production with Apple Sign In, use auth.uid() check
DROP POLICY IF EXISTS "users_select_own" ON users;
CREATE POLICY "users_select_own"
ON users FOR SELECT
USING (true); -- MVP: Allow all reads (will be restricted by Edge Functions)

-- Users can insert their own profile
DROP POLICY IF EXISTS "users_insert_own" ON users;
CREATE POLICY "users_insert_own"
ON users FOR INSERT
WITH CHECK (true); -- MVP: Allow all inserts (will be validated by Edge Functions)

-- Users can update their own profile
DROP POLICY IF EXISTS "users_update_own" ON users;
CREATE POLICY "users_update_own"
ON users FOR UPDATE
USING (true) -- MVP: Allow all updates (will be restricted by Edge Functions)
WITH CHECK (true);

-- ==========================================
-- SEARCH_JOBS TABLE POLICIES
-- ==========================================

-- Users can only see their own search jobs
DROP POLICY IF EXISTS "search_jobs_select_own" ON search_jobs;
CREATE POLICY "search_jobs_select_own"
ON search_jobs FOR SELECT
USING (true); -- MVP: Allow all reads (will be restricted by Edge Functions)

-- Users can insert their own search jobs
DROP POLICY IF EXISTS "search_jobs_insert_own" ON search_jobs;
CREATE POLICY "search_jobs_insert_own"
ON search_jobs FOR INSERT
WITH CHECK (true); -- MVP: Allow all inserts (will be validated by Edge Functions)

-- Users can update their own search jobs
DROP POLICY IF EXISTS "search_jobs_update_own" ON search_jobs;
CREATE POLICY "search_jobs_update_own"
ON search_jobs FOR UPDATE
USING (true) -- MVP: Allow all updates (will be restricted by Edge Functions)
WITH CHECK (true);

-- ==========================================
-- SEARCH_RESULTS TABLE POLICIES
-- ==========================================

-- Users can only see results from their own search jobs
DROP POLICY IF EXISTS "search_results_select_own" ON search_results;
CREATE POLICY "search_results_select_own"
ON search_results FOR SELECT
USING (
    EXISTS(
        SELECT 1 FROM search_jobs
        WHERE search_jobs.job_id = search_results.job_id
    ) -- MVP: Allow all reads (will be restricted by Edge Functions)
);

-- ==========================================
-- QUOTA_LOG TABLE POLICIES
-- ==========================================

-- Users can only see their own quota log entries
DROP POLICY IF EXISTS "quota_log_select_own" ON quota_log;
CREATE POLICY "quota_log_select_own"
ON quota_log FOR SELECT
USING (true); -- MVP: Allow all reads (will be restricted by Edge Functions)

-- ==========================================
-- IDEMPOTENCY_LOG TABLE POLICIES
-- ==========================================

-- Idempotency log is internal - no user access needed
-- Edge Functions will handle this internally
DROP POLICY IF EXISTS "idempotency_log_select" ON idempotency_log;
CREATE POLICY "idempotency_log_select"
ON idempotency_log FOR SELECT
USING (true); -- MVP: Allow all reads (Edge Functions only)

DROP POLICY IF EXISTS "idempotency_log_insert" ON idempotency_log;
CREATE POLICY "idempotency_log_insert"
ON idempotency_log FOR INSERT
WITH CHECK (true); -- MVP: Allow all inserts (Edge Functions only)

