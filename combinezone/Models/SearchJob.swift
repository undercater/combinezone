//
//  SearchJob.swift
//  combinezone
//
//  Created by Selim on 7.11.2025.
//

import Foundation

/// Search job status enum
enum SearchJobStatus: String, Codable {
    case pending = "pending"
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
}

/// Search job model representing a product search request
struct SearchJob: Identifiable, Codable {
    let jobId: UUID
    let userId: UUID
    let imageUrl: String
    let category: String
    let status: SearchJobStatus
    let creditsUsed: Int
    let errorMessage: String?
    let errorCode: String?
    let provider: String
    let providerJobId: String?
    let createdAt: Date
    let completedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case jobId = "job_id"
        case userId = "user_id"
        case imageUrl = "image_url"
        case category
        case status
        case creditsUsed = "credits_used"
        case errorMessage = "error_message"
        case errorCode = "error_code"
        case provider
        case providerJobId = "provider_job_id"
        case createdAt = "created_at"
        case completedAt = "completed_at"
    }
    
    /// Check if job is in progress
    var isInProgress: Bool {
        status == .pending || status == .processing
    }
    
    /// Check if job completed successfully
    var isCompleted: Bool {
        status == .completed
    }
    
    /// Check if job failed
    var hasFailed: Bool {
        status == .failed
    }
}

/// Search response model from API
struct SearchResponse: Codable {
    let jobId: UUID
    let results: [Product]
    let creditsRemaining: Int
    
    enum CodingKeys: String, CodingKey {
        case jobId = "job_id"
        case results
        case creditsRemaining = "credits_remaining"
    }
}

