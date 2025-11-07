//
//  Credit.swift
//  combinezone
//
//  Created by Selim on 7.11.2025.
//

import Foundation

/// Credit transaction reason enum
enum CreditReason: String, Codable {
    case search = "search"
    case purchase = "purchase"
    case free = "free"
    case refund = "refund"
}

/// Credit transaction model
struct Credit: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    let jobId: UUID?
    let change: Int // Positive for additions, negative for deductions
    let reason: CreditReason
    let transactionId: String?
    let balanceAfter: Int?
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case jobId = "job_id"
        case change
        case reason
        case transactionId = "transaction_id"
        case balanceAfter = "balance_after"
        case createdAt = "created_at"
    }
    
    /// Check if this is a credit addition
    var isAddition: Bool {
        change > 0
    }
    
    /// Check if this is a credit deduction
    var isDeduction: Bool {
        change < 0
    }
    
    /// Formatted change string for display
    var formattedChange: String {
        if isAddition {
            return "+\(change)"
        } else {
            return "\(change)"
        }
    }
}

