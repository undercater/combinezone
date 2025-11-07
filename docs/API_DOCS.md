# Combinezone - API Documentation

## POST /search

**Request:**

- multipart/form-data
- image: JPEG
- category: sneaker, bag, etc.
- user_id (header: Authorization)
- Idempotency-Key (header)

**200 Response:**

```json
{
  "job_id": "uuid",
  "results": [
    { 
      "image_url": "...", 
      "product_url": "...", 
      "price": "169.99", 
      "source": "amazon", 
      "similarity": 0.93 
    }
  ],
  "credits_remaining": 7
}
```

**400 Response:**

```json
{ "error": "invalid_image" }
```

**500 Response:**

```json
{ "error": "search_failed", "details": "API timeout" }
```

**API Key Usage:**

- Google Cloud Vision: API key as query parameter (`?key=xxx`)
- Supabase: Anon Key header

