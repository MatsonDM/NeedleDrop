//
//  SearchView.swift
//  VinylApp
//
//  Created by Swift Class User on 11/30/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct SearchView: View {
    @State private var viewModel = VinylViewModel() // gets the vinyl records from Discogs
    @State private var searchText = "" // what the user typed in the search field
    @FirestoreQuery(collectionPath: "library", predicates: [.whereField("ownerUID", isEqualTo: Auth.auth().currentUser?.uid ?? "")]) private var savedVinyls: [SavedVinyl] // your saved vinyls, kept up to date by Firestore
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isFocused: Bool // true while the search bar has the keyboard
    var body: some View {
        List {
            if !viewModel.errorMessage.isEmpty { // only shows when a call failed
                Text(viewModel.errorMessage)
                    .foregroundStyle(.red)
            }
            ForEach(viewModel.vinyls) { vinyl in
                HStack {
                    VinylCoverView(vinyl: vinyl)
                    VStack(alignment: .leading) {
                        Text(vinyl.title)
                            .font(.headline)
                        if let year = vinyl.year {
                            Text(year)
                                .font(.caption)
                        }
                    }
                    Spacer()
                    Button(isSaved(vinyl) ? "Added" : "Add", systemImage: isSaved(vinyl) ? "checkmark" : "plus") {
                        saveData(vinyl)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.orange)
                    .foregroundStyle(.white)
                    .disabled(isSaved(vinyl))
                }
                .task {
                    await viewModel.loadNextIfNeeded(vinyl)
                }
            }
        }
        .listStyle(.plain)
        .overlay {
            if viewModel.isLoading { // a spinner while a page is on its way
                ProgressView()
                    .controlSize(.extraLarge)
            }
        }
        .navigationTitle("Add a Vinyl:")
        
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm) {
                    dismiss()
                }
                .tint(.orange)
            }
        }
        .searchable(text: $searchText, prompt: "Search any vinyl")
        .searchFocused($isFocused)
        .searchPresentationToolbarBehavior(.avoidHidingContent)
        .onSubmit(of: .search) { // runs when the user presses Search on the keyboard
            Task {
                await viewModel.search(for: searchText)
            }
            isFocused = false
        }
    }

    func isSaved(_ vinyl: Vinyl) -> Bool {
        for savedVinyl in savedVinyls {
            if savedVinyl.discogsID == vinyl.id {
                return true
            }
        }
        return false
    }

    func saveData(_ vinyl: Vinyl) {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("😡 ERROR: Tried to save \(vinyl.title) but no one is signed in.")
            return
        }
        Task {
            do {
                let library = Firestore.firestore().collection("library")
                let document = library.document() // a new document with a new, random id
                var savedVinyl = SavedVinyl()
                savedVinyl.ownerUID = uid
                savedVinyl.discogsID = vinyl.id
                savedVinyl.title = vinyl.title
                savedVinyl.year = vinyl.year
                savedVinyl.country = vinyl.country
                savedVinyl.thumb = vinyl.thumb
                savedVinyl.coverImage = vinyl.cover_image
                savedVinyl.genre = vinyl.genre
                savedVinyl.style = vinyl.style
                savedVinyl.format = vinyl.format
                let data = try Firestore.Encoder().encode(savedVinyl)
                try await document.setData(data)
            } catch {
                print("😡 ERROR: Could not save \(vinyl.title). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        SearchView()
    }
}
