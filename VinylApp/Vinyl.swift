//
//  Vinyl.swift
//  VinylApp
//
//  Created by Swift Class User on 11/30/26.
//

import Foundation

// One struct for each { } in the Discogs search JSON. Property names match the JSON keys exactly.

// The top of the JSON: { "pagination": { }, "results": [ ] }
struct VinylPage: Codable {
    var pagination: Pagination
    var results: [Vinyl]
}

// "pagination": { "items": 15732, "urls": { } }
struct Pagination: Codable {
    var items: Int // how many records Discogs found in all
    var urls: PageURLs
}

// "urls": { "next": "https://..." }  (next is missing on the last page, so it is an optional)
struct PageURLs: Codable {
    var next: String?
}

// One record in "results". The JSON has an id number, so Identifiable needs no UUID and no CodingKeys.
struct Vinyl: Codable, Identifiable {
    var id: Int
    var title = ""
    var year: String?
    var country: String?
    var thumb: String? // a small picture (150 points tall)
    var cover_image: String? // the large picture
    var genre: [String]?
    var style: [String]?
    var format: [String]?
    var label: [String]?
}
