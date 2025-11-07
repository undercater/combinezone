# Combinezone - Architecture

## Frontend Components

- Camera view (direct capture)
- Crop editor
- Results grid (Grid/List)
- Detail sheet
- Profile/history, credit purchase, settings

## Backend Components

- Supabase Edge Functions
- PostgreSQL (users, search_jobs, results, quota_log, idempotency_log)
- Storage (image upload)
- API wrapper (Google Cloud Vision)

## Models and Data Flow

- Direct photo capture and upload
- Cropped image upload
- Visual search in API
- Results normalized and sent to DB and frontend

## API Schema

- /search: POST JPEG, category
- /device/check: POST device & token
- /update-credits: POST Apple IAP

