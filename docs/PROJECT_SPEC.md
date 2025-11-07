# Combinezone - Project Specification

**Purpose:**

Users take photos in the app to find similar products with prices and links.

**User Flow:**

- App opens
- Photo is taken with camera
- AI detects the object
- Image is cropped and sent to API
- Similar products are listed (photo + price + link)

**MVP Scope:**

- Single category: Sneaker
- Google Cloud Vision API (Web Detection)
- Take photo, result list, remaining credits indicator
- Simple history

**API Flow:**

- POST /search with image upload
- Product list comes from API
- Response: products, price, source

**UX Flow:**

- Camera > Crop > Loading > Grid Results > Detail Sheet
- Onboarding, credit warning, simple modal
- Pinterest color palette

---

## Quick Reference

### Core Features
- ✅ Photo-based product search
- ✅ Google Cloud Vision API integration (Web Detection + Object Detection)
- ✅ Credit-based usage system
- ✅ Search history
- ✅ In-app purchases

### Tech Stack
- **Frontend:** SwiftUI
- **Backend:** Supabase (Edge Functions, PostgreSQL, Storage)
- **APIs:** Google Cloud Vision API (Web Detection)
- **Auth:** Apple DeviceCheck, Apple Sign In
- **Payments:** Apple StoreKit IAP

### MVP Timeline
- **Phase 0:** Infrastructure setup (2-3 days)
- **Phase 1:** Core API (3-4 days)
- **Phase 2:** Visual Search (4-5 days)
- **Phase 3:** History & IAP (2 days)
- **Phase 4:** Testing & Integration (3-4 days)
- **Total MVP:** ~20 days

### Key Constraints
- Single category focus (Sneaker) for MVP
- Synchronous API calls (1-3 second response time)
- 10 free credits for new users
- Direct photo upload to backend, Google Vision handles detection and search
