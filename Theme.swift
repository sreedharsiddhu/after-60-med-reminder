//
//  Theme.swift
//  after60
//
//  Created by sreedhar rongala on 16/02/26.
//

import SwiftUI

struct Theme {
    // MARK: - Time of Day Themes
    
    struct TimeOfDayTheme {
        let gradient: LinearGradient
        let primaryColor: Color
        let secondaryColor: Color
        
        static func forDate(_ date: Date) -> TimeOfDayTheme {
            let hour = Calendar.current.component(.hour, from: date)
            
            switch hour {
            case 5..<12: // Morning (5AM - 11:59AM)
                return .morning
            case 12..<17: // Afternoon (12PM - 4:59PM)
                return .afternoon
            case 17..<20: // Evening (5PM - 7:59PM)
                return .evening
            default: // Night (8PM - 4:59AM)
                return .night
            }
        }
        
        static let morning = TimeOfDayTheme(
            gradient: LinearGradient(
                colors: [Color(hex: "FFF0D1"), Color(hex: "FAD0C4")], // Soft peach/gold
                startPoint: .top,
                endPoint: .bottom
            ),
            primaryColor: Color(hex: "5D4037"),
            secondaryColor: Color(hex: "8D6E63")
        )
        
        static let afternoon = TimeOfDayTheme(
            gradient: LinearGradient(
                colors: [Color(hex: "E0F7FA"), Color(hex: "B3E5FC")], // Clear sky blue
                startPoint: .top,
                endPoint: .bottom
            ),
            primaryColor: Color(hex: "01579B"),
            secondaryColor: Color(hex: "0277BD")
        )
        
        static let evening = TimeOfDayTheme(
            gradient: LinearGradient(
                colors: [Color(hex: "E1F5FE"), Color(hex: "9FA8DA")], // Twilight indigo/purple
                startPoint: .top,
                endPoint: .bottom
            ),
            primaryColor: Color(hex: "283593"),
            secondaryColor: Color(hex: "5C6BC0")
        )
        
        static let night = TimeOfDayTheme(
            gradient: LinearGradient(
                colors: [Color(hex: "37474F"), Color(hex: "263238")], // Deep dark tech
                startPoint: .top,
                endPoint: .bottom
            ),
            primaryColor: Color(hex: "ECEFF1"),
            secondaryColor: Color(hex: "B0BEC5")
        )
    }

    // MARK: - Colors
    
    struct Colors {
        // Background colors - warm, easy on eyes
        static let background = Color(hex: "EBE4D1")
        static let cardBackground = Color(hex: "F5F0E8")
        static let timelineBackground = Color(hex: "D8D1BF")
        
        // Text colors - high contrast for readability
        static let primaryText = Color(hex: "2C2C2C")
        static let secondaryText = Color(hex: "5A5A5A")
        static let tertiaryText = Color(hex: "8A8A8A")
        
        // Accent colors
        static let accent = Color(hex: "4A90E2")
        static let accentLight = Color(hex: "7FB3E8")
        static let success = Color(hex: "5CB85C")
        static let error = Color(hex: "FF3B30")
        
        // Visual Match Palette
        static let visualMatchBeige = Color(hex: "E3E0D0") // Default/Ok
        static let visualMatchTan = Color(hex: "DAB88B")   // Soso/Late
        static let visualMatchRed = Color(hex: "C88A8A")   // Dangerous/Missed
        static let darkText = Color(hex: "1A1A1A")
        static let timelinePast = Color(hex: "8B8B7A")
        static let warning = Color(hex: "F0AD4E")
        static let danger = Color(hex: "D9534F")
        
        // Timeline colors
        static let timelineLine = Color(hex: "9B8B7E")
        static let timelineDot = Color(hex: "2C2C2C")
        static let completedDot = Color(hex: "5CB85C")
    }
    
    // MARK: - Typography
    
    struct Typography {
        // Extra large sizes for seniors
        static let largeTitle: Font = .system(size: 34, weight: .bold)
        static let title1: Font = .system(size: 28, weight: .bold)
        static let title2: Font = .system(size: 24, weight: .semibold)
        static let title3: Font = .system(size: 20, weight: .semibold)
        
        // Body text - larger than standard
        static let body: Font = .system(size: 20, weight: .regular)
        static let bodyBold: Font = .system(size: 20, weight: .bold)
        
        // Supporting text
        static let callout: Font = .system(size: 18, weight: .regular)
        static let caption: Font = .system(size: 16, weight: .regular)
        static let caption2: Font = .system(size: 14, weight: .regular)
        
        // Time display - very large and clear
        static let timeDisplay: Font = .system(size: 48, weight: .bold, design: .rounded)
        static let timeLabel: Font = .system(size: 16, weight: .medium)
    }
    
    // MARK: - Spacing
    
    struct Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
        
        // Component-specific
        static let cardPadding: CGFloat = 20
        static let screenPadding: CGFloat = 20
        static let buttonHeight: CGFloat = 60 // Large touch target
        static let iconSize: CGFloat = 32
    }
    
    // MARK: - Corner Radius
    
    struct CornerRadius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let button: CGFloat = 30 // Pill-shaped buttons
    }
    
    // MARK: - Shadows
    
    struct Shadow {
        static let soft = ShadowStyle(
            color: Color.black.opacity(0.08),
            radius: 8,
            x: 0,
            y: 2
        )
        
        static let medium = ShadowStyle(
            color: Color.black.opacity(0.12),
            radius: 12,
            x: 0,
            y: 4
        )
    }
    
    struct ShadowStyle {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - View Modifiers

extension View {
    func cardStyle() -> some View {
        self
            .background(Theme.Colors.cardBackground)
            .cornerRadius(Theme.CornerRadius.lg)
            .shadow(
                color: Theme.Shadow.soft.color,
                radius: Theme.Shadow.soft.radius,
                x: Theme.Shadow.soft.x,
                y: Theme.Shadow.soft.y
            )
    }
    
    func primaryButtonStyle() -> some View {
        self
            .font(Theme.Typography.title3)
            .foregroundColor(.white)
            .frame(height: Theme.Spacing.buttonHeight)
            .background(Theme.Colors.accent)
            .cornerRadius(Theme.CornerRadius.button)
            .shadow(
                color: Theme.Shadow.medium.color,
                radius: Theme.Shadow.medium.radius,
                x: Theme.Shadow.medium.x,
                y: Theme.Shadow.medium.y
            )
    }
}
