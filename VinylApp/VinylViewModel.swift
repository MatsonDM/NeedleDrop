//
//  VinylViewModel.swift
//  VinylApp
//
//  Created by Swift Class User on 11/30/26.
//

import Foundation
import Observation

@Observable
class VinylViewModel {
    var vinyls: [Vinyl] = [] // every record we have so far
    var searchText = "nirvana" // the word we ask Discogs to search for
    var urlString = "https://api.discogs.com/database/search" // the web address of the NEXT page to get. "" means there are no more pages.
    var isFirstPage = true // the first call needs query items. Later pages already have them inside the web address Discogs gave us.
    var count = 0 // how many records Discogs says it found in all
    var isLoading = false // true while a page is on its way
    var errorMessage = "" // a sentence for the user when a call fails. "" means no error.
    let headers = [
        "Authorization": "Discogs token=\(Secrets.discogsToken)", // proves who we are
        "User-Agent": "VinylApp/1.0" // Discogs wants every app to name itself
    ]

    // Get the next page of records and add it to the array.
    func getData() async {
        guard !isLoading else {
            return // a page is already on its way, so do not ask for it twice
        }
        guard !urlString.isEmpty else {
            return // "" means we already have the last page
        }
        isLoading = true
        errorMessage = "" // forget an old error before we try again
        print("🕸 Getting \(urlString)")
        do {
            var queryItems: [String: String] = [:]
            if isFirstPage {
                queryItems = ["q": searchText, "type": "release", "format": "vinyl", "per_page": "30"]
            }
            let page = try await APIClient.fetch(VinylPage.self, from: urlString, queryItems: queryItems, headers: headers)
            isFirstPage = false
            count = page.pagination.items
            urlString = page.pagination.urls.next ?? "" // next is nil on the last page
            vinyls += page.results // add this page's records to the ones we already have
        } catch {
            print("😡 ERROR: Could not get vinyls from \(urlString). \(error.localizedDescription)")
            if !error.localizedDescription.hasSuffix("cancelled") { // "cancelled" is normal: the screen went away
                errorMessage = "Could not get vinyls. \(error.localizedDescription)"
            }
        }
        isLoading = false
    }

    // The grid calls this each time a cover appears. If that cover is the last one we have, get the next page.
    func loadNextIfNeeded(_ vinyl: Vinyl) async {
        guard vinyl.id == vinyls.last?.id else {
            return // not the last cover, which is normal, so no error message
        }
        await getData()
    }

    // Start a brand-new search. The grid empties, then fills with the records Discogs finds for this text.
    func search(for text: String) async {
        let trimmedText = text.trimmingCharacters(in: .whitespaces) // removes spaces from both ends
        guard !trimmedText.isEmpty else {
            return // searching for nothing is normal, so no error message
        }
        guard !isLoading else {
            return // a page is on its way. Wait for it, then press Search again.
        }
        searchText = trimmedText
        vinyls = [] // a new search starts with an empty grid
        urlString = "https://api.discogs.com/database/search" // back to the first page
        isFirstPage = true
        await getData()
    }
}
