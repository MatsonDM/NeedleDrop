//
//  EventMapView.swift
//  VinylApp
//
//  Created by Swift Class User on 12/1/26.
//

import SwiftUI
import MapKit
import FirebaseAuth

struct EventMapView: View {
    let events: [Events] // the events to put on the map
    @State private var cameraPosition: MapCameraPosition = .automatic // .automatic zooms to fit every marker

    @State private var selectedEventID: String? // the id of the tapped pin. nil = no pin tapped

    var body: some View {
        Map(position: $cameraPosition, selection: $selectedEventID) {
            ForEach(events) { event in
                if event.latitude != 0.0 || event.longitude != 0.0 { // skip events saved without a place
                    Marker(event.name, coordinate: event.coordinate)
                        .tint(EventType(rawValue: event.type)?.color ?? .orange) // pin color by event type
                        .tag(event.id ?? "") // the label the map hands back when this pin is tapped
                }
            }
        }
        .safeAreaInset(edge: .bottom) { // the map shrinks to leave room for the banner
            if let selectedEvent = events.first(where: { $0.id == selectedEventID }) {
                ZStack(alignment: .topTrailing) { // stacks the close button on top of the banner, in its top right corner
                    NavigationLink {
                        if let uid = Auth.auth().currentUser?.uid, selectedEvent.ownerUID == uid {
                            DetailView(event: selectedEvent) // the creator can edit
                        } else {
                            EventDetailView(event: selectedEvent) // everyone else can only look, RSVP, or bookmark
                        }
                    } label: {
                        EventBannerView(event: selectedEvent)
                    }
                    .buttonStyle(.plain) // keeps the banner's own colors instead of turning it blue
                    Button("Close", systemImage: "xmark") {
                        selectedEventID = nil // nothing selected, so the banner goes away
                    }
                    .labelStyle(.iconOnly) // shows only the X, VoiceOver still reads "Close"
                    .buttonStyle(.glassProminent)
                    .tint(.orange)
                    .padding(8)
                }
                .padding()
            }
        }
    }
}

#Preview {
    EventMapView(events: [Events()])
}
