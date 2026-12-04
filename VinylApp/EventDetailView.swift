//
//  EventDetailView.swift
//  VinylApp
//
//  The read-only screen for people who did NOT create the event.
//

import SwiftUI
import MapKit
import FirebaseAuth
import FirebaseFirestore

struct EventDetailView: View {
    let event: Events
    @State private var isRsvped = false // did the signed-in user RSVP to this party?
    @State private var isBookmarked = false // did the signed-in user bookmark this event?
    @State private var guestCount = 0 // how many people RSVP'd
    @State private var cameraPosition: MapCameraPosition = .automatic
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                EventBannerView(event: event)
                    .clipShape(.rect(cornerRadius: 12))

                Text(event.name)
                    .font(.title)
                    .bold()

                if event.type == EventType.party.rawValue {
                    Text("Genre: \(event.description)")
                    if let date = event.date {
                        Text(date.formatted(date: .abbreviated, time: .shortened))
                    }
                    Text("Guest Count: \(guestCount)")
                        .font(.subheadline)
                    Button(isRsvped ? "RSVP'd!" : "RSVP?", systemImage: isRsvped ? "checkmark.square" : "square") {
                        toggleRsvp()
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.orange)
                }

                if event.type == EventType.sale.rawValue {
                    Text("Price: \(event.price)")
                    Text("Condition: \(event.condition)")
                    Text(event.description)
                    if let ownerUID = event.ownerUID, let uid = Auth.auth().currentUser?.uid, ownerUID != uid { // only someone else can message the seller
                        NavigationLink {
                            ChatView(event: event, buyerUID: uid)
                        } label: {
                            Label("Message Seller", systemImage: "message")
                        }
                        .buttonStyle(.glassProminent)
                        .tint(.orange)
                    }
                }

                if event.type == EventType.discover.rawValue {
                    Text("Type of Discovery: \(event.discoType)")
                }

                if event.type == EventType.sale.rawValue || event.type == EventType.discover.rawValue {
                    Button(isBookmarked ? "Bookmarked" : "Bookmark", systemImage: isBookmarked ? "bookmark.fill" : "bookmark") {
                        toggleBookmark()
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.orange)
                }

                Text(event.location)
                    .font(.headline)
                Text(event.address)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if event.latitude != 0.0 || event.longitude != 0.0 {
                    Map(position: $cameraPosition) {
                        Marker(event.type, coordinate: event.coordinate)
                    }
                    .frame(height: 200)
                    .clipShape(.rect(cornerRadius: 12))
                }
            }
            .padding()
        }
        .background(Color(white: 0.15))
        .onAppear {
            let uid = Auth.auth().currentUser?.uid ?? ""
            isRsvped = (event.rsvpedBy ?? []).contains(uid)
            isBookmarked = (event.bookmarkedBy ?? []).contains(uid)
            guestCount = (event.rsvpedBy ?? []).count
            if event.latitude != 0.0 || event.longitude != 0.0 {
                cameraPosition = .region(MKCoordinateRegion(center: event.coordinate, latitudinalMeters: 750, longitudinalMeters: 750))
            }
        }
    }

    func toggleRsvp() {
        guard let id = event.id, let uid = Auth.auth().currentUser?.uid else {
            print("😡 ERROR: Could not RSVP to \(event.name) because the event has no id or no one is signed in.")
            return
        }
        Task {
            do {
                let document = Firestore.firestore().collection("events").document(id)
                if isRsvped {
                    try await document.updateData(["rsvpedBy": FieldValue.arrayRemove([uid])])
                    isRsvped = false
                    guestCount -= 1
                } else {
                    try await document.updateData(["rsvpedBy": FieldValue.arrayUnion([uid])])
                    isRsvped = true
                    guestCount += 1
                }
            } catch {
                print("😡 ERROR: Could not change the RSVP for \(event.name). \(error.localizedDescription)")
            }
        }
    }

    func toggleBookmark() {
        guard let id = event.id, let uid = Auth.auth().currentUser?.uid else {
            print("😡 ERROR: Could not bookmark \(event.name) because the event has no id or no one is signed in.")
            return
        }
        Task {
            do {
                let document = Firestore.firestore().collection("events").document(id)
                if isBookmarked {
                    try await document.updateData(["bookmarkedBy": FieldValue.arrayRemove([uid])])
                    isBookmarked = false
                } else {
                    try await document.updateData(["bookmarkedBy": FieldValue.arrayUnion([uid])])
                    isBookmarked = true
                }
            } catch {
                print("😡 ERROR: Could not change the bookmark for \(event.name). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        EventDetailView(event: Events(name: "Sunday Spin", type: "Party!", address: "140 Commonwealth Ave, Chestnut Hill, MA 02467", latitude: 42.3355488, longitude: -71.1684945, description: "Jazz", location: "Boston College"))
    }
}
