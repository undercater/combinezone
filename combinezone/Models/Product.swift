//
//  Product.swift
//  combinezone
//
//  Created by Selim on 7.11.2025.
//

import Foundation

/// Product model representing a search result
/// Contains product information from Google Cloud Vision API
struct Product: Identifiable, Codable {
    let id: UUID
    let jobId: UUID
    let productUrl: String
    let imageUrl: String
    let price: String?
    let source: String?
    let similarityScore: Double?
    let rank: Int
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case jobId = "job_id"
        case productUrl = "product_url"
        case imageUrl = "image_url"
        case price
        case source
        case similarityScore = "similarity_score"
        case rank
        case createdAt = "created_at"
    }
    
    /// Formatted price string for display
    var formattedPrice: String {
        guard let price = price, !price.isEmpty else {
            return "Price unavailable"
        }
        return price
    }
    
    /// Display name for source (capitalized)
    var sourceDisplayName: String {
        guard let source = source, !source.isEmpty else {
            return "Unknown"
        }
        return source.capitalized
    }
    
    /// Similarity percentage (0-100)
    var similarityPercentage: Int {
        guard let score = similarityScore else {
            return 0
        }
        return Int(score * 100)
    }
}

