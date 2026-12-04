//
//  Events.swift
//  VinylApp
//
//  Created by Swift Class User on 11/30/26.
//
import Foundation
import CoreLocation
import FirebaseFirestore

// One Team = one "document" in the Firestore collection named "teams".
// It is a struct (SwiftData needed a class; Firestore does not).
// Codable: Swift can convert a Team to and from the fields Firestore stores.
// Identifiable: ForEach can tell teams apart using id.
struct Events: Codable, Identifiable {
    @DocumentID var id: String? // Firestore fills this in with the document's name. It is nil until the team is saved.
    var name = ""
    var type = ""
    var address = ""
    var latitude = 0.0
    var longitude = 0.0
    var date: Date? // nil = no time chosen yet (only parties use it)
    var price = ""
    var description = ""
    var condition = ""
    var discoType = ""
    var location = ""
    var imageURL = "" // the web address of the team photo in Cloud Storage ("" = no photo yet)
    var ownerUID: String? // the id of the user who created the event (nil on events made before this existed)
    var rsvpedBy: [String]? // ids of the users who RSVP'd to a party
    var bookmarkedBy: [String]? // ids of the users who bookmarked a sale or discover event

    // A computed property is not saved to Firestore. Only the stored properties above are.
    var coordinate: CLLocationCoordinate2D { // the type MapKit uses for a point on a map
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
