# Combinezone - Models & Data Processing

## Object Detection

- Google Cloud Vision API handles object detection
- Backend processes image and detects objects
- User can manually crop/adjust before search

## Segmentation (Optional)

- Additional model usage for cloth/person mask

## Google Cloud Vision API Calls

- Google Cloud Vision Web Detection:
  - Input: Base64 encoded JPEG image
  - Output: JSON (similar products, web pages, entities)
  - Feature: `WEB_DETECTION` with `maxResults: 20`

## JSON Response Mapping

- Google Cloud Vision output mapping:
  - `webDetection.pagesWithMatchingImages[].url` → `product_url`
  - `webDetection.pagesWithMatchingImages[].score` → `similarity_score`
  - `webDetection.visuallySimilarImages[].url` → `image_url` (fallback)
  - Price extraction: Requires additional parsing from page content
  - Source: Extracted from URL domain (amazon, trendyol, etc.)
  - Rank: Based on score ordering

