//
//  VinylDetailView.swift
//  VinylApp
//
//  Created by Swift Class User on 11/30/26.
//

import SwiftUI
import FirebaseFirestore

struct VinylDetailView: View {
    let savedVinyl: SavedVinyl // the saved record, so we know its Firestore id for Remove
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let vinyl = savedVinyl.vinyl // the Vinyl that this screen shows
        ScrollView {
            VStack(spacing: 12) {
                AsyncImage(url: URL(string: vinyl.cover_image ?? "")) { image in
                    image
                        .resizable()
                        .scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .frame(height: 300)
                .clipShape(.rect(cornerRadius: 12))

                Text(vinyl.title)
                    .font(.title)
                    .bold()
                    .multilineTextAlignment(.center)
                if let year = vinyl.year {
                    Text("Year: \(year)")
                }
                if let country = vinyl.country {
                    Text("Country: \(country)")
                }
                if let genre = vinyl.genre {
                    Text("Genre: \(genre.joined(separator: ", "))")
                }
                if let style = vinyl.style {
                    Text("Style: \(style.joined(separator: ", "))")
                }
                if let format = vinyl.format {
                    Text("Format: \(format.joined(separator: ", "))")
                }

                Button("Remove", systemImage: "trash", role: .destructive) {
                    deleteData()
                }
                .buttonStyle(.glassProminent)
                .tint(.red)
                .padding(.top)
            }
            .padding()
        }
        .background(Color(white: 0.15))
    }

    func deleteData() {
        guard let id = savedVinyl.id else {
            print("😡 ERROR: Tried to delete a vinyl that has no id.")
            return
        }
        Task {
            do {
                try await Firestore.firestore().collection("library").document(id).delete()
                dismiss() // go back to the library once the vinyl is gone
            } catch {
                print("😡 ERROR: Could not delete \(savedVinyl.title). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        VinylDetailView(savedVinyl: SavedVinyl(discogsID: 1, title: "Nirvana - Nirvana", year: "2015", country: "Europe", genre: ["Rock"], style: ["Grunge"]))
    }
}
