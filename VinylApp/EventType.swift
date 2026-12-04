//
//  EventType.swift
//  VinylApp
//
//  The three kinds of event. Used by several views, so it lives in its own file.
//

import SwiftUI

// The raw value is the text saved in Firestore, so existing events keep working.
enum EventType: String {
    case sale = "Sale!"
    case party = "Party!"
    case discover = "Discover!"

    // The color of this type's pin on the map
    var color: Color {
        switch self {
        case .sale:
            return .green
        case .party:
            return .purple
        case .discover:
            return .blue
        }
    }
}
