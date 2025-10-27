//
//  Color+Theme.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import SwiftUI

extension Color {
    // MARK: - Theme Colors
    
    /// Primary brand color
    static let brand = Color.blue
    
    /// Accent color for highlights
    static let accent = Color.accentColor
    
    /// Success color (for completions, positive actions)
    static let success = Color.green
    
    /// Warning color
    static let warning = Color.orange
    
    /// Error/destructive color
    static let destructive = Color.red
    
    /// Credit/reward color
    static let credit = Color.yellow
    
    /// Streak/fire color
    static let streak = Color.orange
    
    // MARK: - Semantic Colors
    
    /// Background for cards
    static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)
    
    /// Background for the app
    static let appBackground = Color(uiColor: .systemGroupedBackground)
    
    // MARK: - Hex Initializer
    
    /// Initialize color from hex string
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }
        
        let red = Double((rgb & 0xFF0000) >> 16) / 255.0
        let green = Double((rgb & 0x00FF00) >> 8) / 255.0
        let blue = Double(rgb & 0x0000FF) / 255.0
        
        self.init(red: red, green: green, blue: blue)
    }
    
    /// Convert color to hex string
    var hexString: String {
        guard let components = UIColor(self).cgColor.components else { return "#000000" }
        
        let r = Int(components[0] * 255.0)
        let g = Int(components[1] * 255.0)
        let b = Int(components[2] * 255.0)
        
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}
