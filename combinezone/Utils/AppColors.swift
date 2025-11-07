//
//  AppColors.swift
//  combinezone
//
//  Created by Selim on 7.11.2025.
//

import SwiftUI

/// App-wide color system using Pinterest palette
/// All colors should use this enum - never hardcode hex values
enum AppColors {
    
    // MARK: - Primary Colors (Pinterest Palette)
    
    /// Pinterest Red - Main CTA buttons, primary actions
    static let primaryRed = Color(hex: "#E60023")
    
    /// Cherry Red - Price text, accents
    static let cherryRed = Color(hex: "#C41E3A")
    
    /// Butter Yellow - Warnings, badges
    static let butterYellow = Color(hex: "#F4D03F")
    
    /// Aura Indigo - Credits badge, secondary actions
    static let auraIndigo = Color(hex: "#4B0082")
    
    /// Dill Green - Success states, similarity badges
    static let dillGreen = Color(hex: "#7CB342")
    
    /// Alpine Oat - Background accents
    static let alpineOat = Color(hex: "#E8DCC8")
    
    // MARK: - UI System Colors
    
    /// White background
    static let background = Color(hex: "#FFFFFF")
    
    /// Light gray background for secondary surfaces
    static let backgroundSecondary = Color(hex: "#F7F7F7")
    
    /// Primary text color (almost black)
    static let textPrimary = Color(hex: "#211922")
    
    /// Secondary text color (medium gray)
    static let textSecondary = Color(hex: "#5F5F5F")
    
    /// Border color for dividers and cards
    static let border = Color(hex: "#EFEFEF")
    
    // MARK: - Status Colors
    
    /// Success state (same as dillGreen)
    static let success = Color(hex: "#7CB342")
    
    /// Error state (same as primaryRed)
    static let error = Color(hex: "#E60023")
    
    /// Warning state (same as butterYellow)
    static let warning = Color(hex: "#F4D03F")
    
    /// Info state (same as auraIndigo)
    static let info = Color(hex: "#4B0082")
}

// MARK: - Color Extension

extension Color {
    /// Initialize Color from hex string
    /// Supports formats: "#RRGGBB" or "RRGGBB"
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RRGGBB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // RRGGBBAA (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

