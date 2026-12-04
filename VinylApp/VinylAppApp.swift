//
//  VinylAppApp.swift
//  VinylApp
//
//  Created by Swift Class User on 11/30/26.
//

import SwiftUI
import FirebaseCore
import GooglePlacesSwift

@main
struct VinylApp: App {
    
    // init runs once, when the app launches, before any screen is shown.
    init() {
        FirebaseApp.configure() // connects this app to YOUR Firebase project, using GoogleService-Info.plist
// provideAPIKey hands back true or false.
        let _ = PlacesClient.provideAPIKey(Secrets.googleMapsAPIKey)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
