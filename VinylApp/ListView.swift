//
//  ListView.swift
//  VinylApp
//
//  Created by Swift Class User on 11/30/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ListView: View {
    // The R in CRUD. Fills the array with every document in "teams" and keeps it up to date:
    // when ANY user on ANY device adds, changes, or deletes a team, this list changes by itself.
    @FirestoreQuery(collectionPath: "events") private var events: [Events]
    @State private var sheetIsPresented = false
    @State private var filter = "All" // which type the Picker is showing
    @State private var homeFilter = "Explore"
    @FirestoreQuery(collectionPath: "library", predicates: [.whereField("ownerUID", isEqualTo: Auth.auth().currentUser?.uid ?? "")]) private var savedVinyls: [SavedVinyl]
    @State private var searchSheetIsPresented = false
    @State private var libraryFilter = "All" // which choice the library Picker is on: All, A-Z, or Genre
    @State private var selectedGenre = "" // which genre is picked ("" = no genre picked yet)
    var currentUID: String { // the signed-in user's id ("" if no one is signed in)
        return Auth.auth().currentUser?.uid ?? ""
    }
    var filteredEvents: [Events] {
        if filter == "All" {
            return events
        }
        if filter == "Bookmarked" {
            return events.filter { ($0.bookmarkedBy ?? []).contains(currentUID) }
        }
        return events.filter { $0.type == filter }
    }
    var genres: [String] { // every genre in your library, with no repeats
        var found: [String] = []
        for savedVinyl in savedVinyls {
            for genre in savedVinyl.genre ?? [] { // ?? [] means "an empty list if there is no genre"
                var alreadyThere = false
                for name in found {
                    if name == genre {
                        alreadyThere = true
                    }
                }
                if !alreadyThere {
                    found.append(genre)
                }
            }
        }
        return found
    }
    var filteredVinyls: [SavedVinyl] {
        if libraryFilter == "A-Z" {
            var alphabetical = savedVinyls // a copy we are allowed to reorder
            for i in 0..<alphabetical.count {
                for j in (i + 1)..<alphabetical.count {
                    if alphabetical[j].title.uppercased() < alphabetical[i].title.uppercased() {
                        let temp = alphabetical[i] // swap the two vinyls
                        alphabetical[i] = alphabetical[j]
                        alphabetical[j] = temp
                    }
                }
            }
            return alphabetical
        }
        if libraryFilter == "Genre" && selectedGenre != "" {
            var matches: [SavedVinyl] = []
            for savedVinyl in savedVinyls {
                for genre in savedVinyl.genre ?? [] {
                    if genre == selectedGenre {
                        matches.append(savedVinyl)
                    }
                }
            }
            return matches
        }
        return savedVinyls
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) { // spacing: 0 removes the gap above the orange Picker
                
                if homeFilter == "Explore"{
                    List {
                        Picker("Filter:", selection: $filter) {
                            Text("All").tag("All")
                            Text("Vinyl's For Sale").tag(EventType.sale.rawValue)
                            Text("Listening Parties").tag(EventType.party.rawValue)
                            Text("Discover").tag(EventType.discover.rawValue)
                            Text("Bookmarked").tag("Bookmarked")
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .tint(.orange)
                        ForEach(filteredEvents) { event in
                            NavigationLink {
                                if event.ownerUID == currentUID {
                                    DetailView(event: event) // the creator can edit
                                } else {
                                    EventDetailView(event: event) // everyone else can only look, RSVP, or bookmark
                                }
                            } label: {
                                EventBannerView(event: event)
                            }
                            .swipeActions {
                                if event.ownerUID == currentUID {
                                    Button("Delete", systemImage: "trash", role: .destructive) {
                                        deleteData(event)
                                    }
                                }
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(Color(white: 0.15))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .navigationTitle("Events")
                    .toolbar {
                        ToolbarItem(placement: .principal) { // the center of the bar, where the title goes
                            HStack{
                                Text("Needle")
                                Text("Drop")
                                    .foregroundStyle(.orange)
                            }
                                .font(.custom("Shrikhand-Regular", size: 30))
                                .minimumScaleFactor(0.5)
                                .lineLimit(1)
                        }
                        ToolbarItem(placement: .topBarLeading) { // the left side of the bar
                            Button("Sign Out") {
                                signOut()
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Add", systemImage: "plus") {
                                sheetIsPresented = true
                            }
                            .tint(.orange)
                        }
                    }
                    .sheet(isPresented: $sheetIsPresented) {
                        NavigationStack { // a sheet needs its own NavigationStack or its toolbar won't show
                            DetailView(event: Events()) // a brand-new, blank team
                        }
                    }
                } else if homeFilter == "Library" {
                    ScrollView {
                        HStack {
                            Picker("Sort:", selection: $libraryFilter) {
                                Text("All").tag("All")
                                Text("A-Z").tag("A-Z")
                                Text("Genre").tag("Genre")
                            }
                            .pickerStyle(.menu)
                            .tint(.orange)
                            if libraryFilter == "Genre" { // the genre menu only shows when Genre is chosen
                                Picker("Genre:", selection: $selectedGenre) {
                                    Text("Any genre").tag("")
                                    ForEach(genres, id: \.self) { genre in
                                        Text(genre).tag(genre)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(.orange)
                            }
                            Spacer()
                        }
                        .padding(.horizontal)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))]) {
                            ForEach(filteredVinyls) { savedVinyl in
                                NavigationLink {
                                    VinylDetailView(savedVinyl: savedVinyl)
                                } label: {
                                    VStack {
                                        VinylCoverView(vinyl: savedVinyl.vinyl)
                                        Text(savedVinyl.title) // the title under the cover
                                            .font(.caption)
                                            .lineLimit(2)
                                            .multilineTextAlignment(.center)
                                            .foregroundStyle(.white)
                                    }
                                }
                                .contextMenu {
                                    Button("Remove", systemImage: "trash", role: .destructive) {
                                        deleteData(savedVinyl)
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                    .navigationTitle("Your Vinyls:")
                    .scrollContentBackground(.hidden)
                    .background(Color(white: 0.15))
                    .toolbar {
                        ToolbarItem(placement: .principal) { // the center of the bar, where the title goes
                            HStack{
                                Text("Needle")
                                Text("Drop")
                                    .foregroundStyle(.orange)
                            }
                                .font(.custom("Shrikhand-Regular", size: 30))
                                .minimumScaleFactor(0.5)
                                .lineLimit(1)
                        }
                        ToolbarItem(placement: .topBarLeading) { // the left side of the bar
                            Button("Sign Out") {
                                signOut()
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Add", systemImage: "plus") {
                                searchSheetIsPresented = true
                            }
                            .tint(.orange)
                        }
                    }
                    .sheet(isPresented: $searchSheetIsPresented) {
                        NavigationStack { // a sheet needs its own NavigationStack or its toolbar won't show
                            SearchView()
                        }
                    }
                } else {
                    EventMapView(events: events)
                        .navigationTitle("Event Map:")
                        .toolbar {
                            ToolbarItem(placement: .principal) { // the center of the bar, where the title goes
                                HStack{
                                    Text("Needle")
                                    Text("Drop")
                                        .foregroundStyle(.orange)
                                }
                                    .font(.custom("Shrikhand-Regular", size: 30))
                                    .minimumScaleFactor(0.5)
                                    .lineLimit(1)
                            }
                            ToolbarItem(placement: .topBarLeading) { // the left side of the bar
                                Button("Sign Out") {
                                    signOut()
                                }
                            }
                        }
                }
                Picker("Filter", selection: $homeFilter) {
                    Image(systemName: "safari").accessibilityLabel("Explore").tag("Explore")
                    Image(systemName: "books.vertical").accessibilityLabel("Personal Library").tag("Library")
                    Image(systemName: "map").accessibilityLabel("Map").tag("Map")
                }
                .pickerStyle(.segmented)
                .tint(.orange)
                .padding()
                .frame(maxWidth: .infinity)
                .background(.orange)
            }
        }
    }

    func deleteData(_ event: Events) {
        guard let id = event.id else {
            print("😡 ERROR: Tried to delete an event that has no id.")
            return
        }
        Task {
            do {
                try await Firestore.firestore().collection("events").document(id).delete()
            } catch {
                print("😡 ERROR: Could not delete \(event.name). \(error.localizedDescription)")
            }
        }
    }

    func signOut() {
        do {
            try Auth.auth().signOut() // ContentView is listening, so it switches to LoginView
        } catch {
            print("😡 ERROR: Could not sign out. \(error.localizedDescription)")
        }
    }

    func deleteData(_ savedVinyl: SavedVinyl) {
        guard let id = savedVinyl.id else {
            print("😡 ERROR: Tried to delete a vinyl that has no id.")
            return
        }
        Task {
            do {
                try await Firestore.firestore().collection("library").document(id).delete()
            } catch {
                print("😡 ERROR: Could not delete \(savedVinyl.title). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    ListView()
}
