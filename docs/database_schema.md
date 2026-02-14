# NutriScan Database Schema (MongoDB)

## Overview
We recommend **MongoDB** for its flexibility with JSON-like documents, which fits the varied structure of food product data perfectly.

## Collections

### 1. `products`
Stores cached product data to reduce calls to Open Food Facts and allow for custom overrides.

```json
{
  "_id": "ObjectId(...)",
  "barcode": "8901058000473", // Indexed, Unique
  "name": "Maggi 2-Minute Noodles",
  "brand": "Nestle",
  "nutriments": {
    "energy_kcal": 300,
    "sugar": 2.5,
    "fat": 12.0,
    "protein": 8.0,
    "salt": 1.2
  },
  "ingredients_text": "Wheat flour, palm oil, salt...",
  "nova_group": 4,
  "health_score": {
    "score": 35,
    "verdict": "Unhealthy",
    "calculated_at": "2024-05-20T10:00:00Z"
  },
  "images": {
    "front": "https://...",
    "nutrition": "https://..."
  },
  "meta": {
    "source": "openfoodfacts", // or "manual"
    "last_updated": "2024-05-20T10:00:00Z"
  }
}
```

### 2. `scans`
Tracks user activity for analytics (popular products, scan times).

```json
{
  "_id": "ObjectId(...)",
  "user_id": "user_123", // Optional if auth is added later
  "barcode": "8901058000473",
  "scanned_at": "2024-05-21T15:30:00Z",
  "location": { // Optional
    "lat": 12.9716,
    "lng": 77.5946
  }
}
```

## Indexes
- `products`: `barcode` (Unique)
- `scans`: `barcode`, `scanned_at`

## Strategy
1. **Check DB first**: `db.products.findOne({ barcode: "..." })`
2. **If missing**: Fetch from Open Food Facts API.
3. **Calculate Score**: Run algorithm.
4. **Upsert**: Save result to `products` collection.
5. **Return**: Send JSON to mobile app.
