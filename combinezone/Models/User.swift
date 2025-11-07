//
//  User.swift
//  combinezone
//
//  Created by Selim on 7.11.2025.
//

import Foundation

/// User model representing app user
/// Supports both guest (device-based) and authenticated (Apple Sign In) users
struct User: Identifiable, Codable {
    let id: UUID
    let email: String?
    let deviceId: String?
    let appleSub: String?
    let isGuest: Bool
    let creditsRemaining: Int
    let creditsTotal: Int
    let language: String
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case deviceId = "device_id"
        case appleSub = "apple_sub"
        case isGuest = "is_guest"
        case creditsRemaining = "credits_remaining"
        case creditsTotal = "credits_total"
        case language
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    /// Check if user has sufficient credits for a search
    var hasCredits: Bool {
        creditsRemaining > 0
    }
    
    /// Check if user is running low on credits (less than 3)
    var isLowOnCredits: Bool {
        creditsRemaining < 3
    }
}

