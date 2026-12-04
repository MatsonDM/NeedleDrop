//
//  SavedVinyl.swift
//  VinylApp
//
//  Created by Swift Class User on 11/30/26.
//

import Foundation
import FirebaseFirestore

// One saved vinyl = one document in the Firestore collection named "library".
struct SavedVinyl: Codable, Identifiable {
    @DocumentID var id: String? // Firestore fills this in. It is nil until the vinyl is saved.
    var ownerUID: String? // who saved it, so each user only sees their own vinyls
    var discogsID = 0
    var title = ""
    var year: String?
    var country: String?
    var thumb: String?
    var coverImage: String?
    var genre: [String]?
    var style: [String]?
    var format: [String]?

    // A computed property is not saved. It turns this record back into a Vinyl,
    // so VinylCoverView and VinylDetailView work without any change.
    var vinyl: Vinyl {
        return Vinyl(id: discogsID, title: title, year: year, country: country, thumb: thumb, cover_image: coverImage, genre: genre, style: style, format: format)
    }
}
