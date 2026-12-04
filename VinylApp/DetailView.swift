//
//  DetailView.swift
//  VinylApp
//
//  Created by Swift Class User on 11/30/26.
//

import SwiftUI
import PhotosUI
import MapKit
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage

struct DetailView: View {
    // NOT private, because ListView passes the team in: DetailView(team: team).
    // Team is a struct, so this screen gets its own COPY. Typing in the TextFields changes
    // only the copy. Nothing changes in Firestore until saveData() runs. That is why Cancel works.
    @State var event: Events
    @State private var selectedPhoto: PhotosPickerItem? // Part 5: the photo the user picked
    @State private var isUploading = false // Part 5: true while a photo is on its way to Cloud Storage
    @State private var cameraPosition: MapCameraPosition = .automatic // Part 6: the part of the world the map shows
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ScrollView { // with a map and a photo, the screen can be taller than the phone
            VStack(alignment: .center) {
                Text("What event are you creating?")
                    .bold()
                    .font(.custom("Shrikhand-Regular", size: 30))
                    .multilineTextAlignment(.center)
                Picker("Type Selection", selection: $event.type) {
                    Text("Vinyl For Sale").tag(EventType.sale.rawValue)
                    Text("Listening Party!").tag(EventType.party.rawValue)
                    Text("Vinyl Discovery").tag(EventType.discover.rawValue)
                }
                .pickerStyle(.palette)
                .frame(maxWidth: .infinity)
                .controlSize(.extraLarge)
                .font(.largeTitle)
                .tint(.orange)
                
                if event.type != "" {
                    HStack {
                        Text("Add a banner image:")
                            .bold()
                            .font(Font.system(size: 19))
                        Spacer()
                        PhotosPicker("Select Photo", selection: $selectedPhoto, matching: .images)
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)
                            .padding()
                    }
                    
                    if isUploading {
                        ProgressView("Uploading photo…")
                    } else {
                        EventBannerView(event: event)
                            .clipShape(.rect(cornerRadius: 12))

                    }
                    Spacer()
                    HStack {
                        Text(event.type == EventType.sale.rawValue ? "Vinyl Name:" : "Event:")
                            .font(Font.system(size: 19))
                            .bold()
                        Spacer()
                        TextField("event name", text: $event.name)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 262.5)
                    }
                    if event.type == EventType.party.rawValue{
                        HStack {
                            Text("Genre:")
                                .font(Font.system(size: 19))
                                .bold()
                            Spacer()
                            TextField("give a description", text: $event.description)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 262.5)
                        }
                        if event.id != nil { // only a saved party has guests, so a new one shows nothing
                            Text("Guest Count: \((event.rsvpedBy ?? []).count)")
                                .font(Font.system(size: 19))
                                .bold()
                        }
                        HStack {
                            Text("Date:")
                                .font(Font.system(size: 19))
                                .bold()
                            Spacer()
                            if let date = event.date { // a time was chosen: show the picker
                                DatePicker("Pick a date:", selection: Binding(get: { return date }, set: { event.date = $0 }))
                                    .labelsHidden()
                                    .tint(.orange)
                            } else { // no time yet: show a button that starts with the current time
                                Button("Set Time") {
                                    event.date = Date()
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.orange)
                            }
                        }
                        HStack {
                            Text(event.location.isEmpty ? "Pick a location:" : event.location)
                            Spacer()
                            PlaceSearchButton("Find") { place in
                                // This closure runs after the user picks a place. Copy what we need into the team.
                                event.location = place.name
                                event.address = place.address
                                event.latitude = place.latitude
                                event.longitude = place.longitude
                                showOnMap()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)
                        }
                    }
                    if event.type == EventType.sale.rawValue {
                        HStack {
                            Text("Price:")
                                .font(Font.system(size: 19))
                                .bold()
                            Spacer()
                            TextField("enter price here", text: $event.price)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.decimalPad)
                                .frame(width: 262.5)
                        }
                        HStack {
                            Text("Description:")
                                .font(Font.system(size: 19))
                                .bold()
                            Spacer()
                            TextField("give a description", text: $event.description)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 262.5)
                        }
                        HStack {
                            Text("Vinyl Condition?")
                                .font(Font.system(size: 19))
                                .bold()
                            Spacer()
                            Picker("Vinyl Condition", selection: $event.condition) {
                                Text("Mint").tag("Mint")
                                Text("Near Mint").tag("Near Mint")
                                Text("Great").tag("Great")
                                Text("Good").tag("Good")
                                Text("Okay").tag("Okay")
                                Text("Poor").tag("Poor")
                            }
                            .pickerStyle(.menu)
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)
                        }
                        HStack {
                            Text(event.location.isEmpty ? "Pick a location:" : event.location)
                            Spacer()
                            PlaceSearchButton("Find") { place in
                                // This closure runs after the user picks a place. Copy what we need into the team.
                                event.location = place.name
                                event.address = place.address
                                event.latitude = place.latitude
                                event.longitude = place.longitude
                                showOnMap()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)
                        }
                    }
                    if event.type == EventType.discover.rawValue {
                        HStack {
                            Text("Type of Discovery:")
                                .font(Font.system(size: 19))
                                .bold()
                            Spacer()
                            Picker("Discovery Type", selection: $event.discoType) {
                                Text("Vinyl Store").tag("Store")
                                Text("Flea Market").tag("Flea Market")
                                Text("Thrift Store").tag("Thrift")
                                Text("Garage Sale").tag("Garage Sale")
                            }
                            .pickerStyle(.menu)
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)
                        }
                        HStack {
                            Text(event.location.isEmpty ? "Pick a location:" : event.location)
                            Spacer()
                            PlaceSearchButton("Find") { place in
                                // This closure runs after the user picks a place. Copy what we need into the team.
                                event.location = place.name
                                event.address = place.address
                                event.latitude = place.latitude
                                event.longitude = place.longitude
                                showOnMap()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)
                        }
                    }
                    if event.type == EventType.sale.rawValue && event.id != nil { // only a saved sale can have messages
                        NavigationLink {
                            InboxView(event: event)
                        } label: {
                            Label("Messages", systemImage: "message")
                        }
                        .buttonStyle(.glassProminent)
                        .tint(.orange)
                    }
                    Text(event.address)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    if event.latitude != 0.0 || event.longitude != 0.0 { // only show a map once we have a location
                        Map(position: $cameraPosition) {
                            Marker(event.type, coordinate: event.coordinate)
                        }
                        .frame(height: 200)
                        .clipShape(.rect(cornerRadius: 12))
                        .onAppear {
                            showOnMap()
                        }
                    }
                }
            }
            .font(.title2)
            .padding()
        }
        .navigationBarBackButtonHidden() // we supply our own Cancel and checkmark buttons
        .background(Color(white: 0.15))
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm) {
                    saveData()
                }
                .disabled(event.name.isEmpty || event.imageURL.isEmpty || event.type.isEmpty || event.address.isEmpty || isUploading || (event.type == EventType.sale.rawValue && (event.price.isEmpty || event.condition.isEmpty)) || (event.type == EventType.discover.rawValue && event.discoType.isEmpty) || (event.type == EventType.party.rawValue && event.date == nil))
                .tint(.orange)
            }
        }
        .onChange(of: selectedPhoto) { // runs each time the user picks a photo
            saveImage()
        }
        .onChange(of: event.type) { // runs each time the user picks a different event type
            clearTypeFields()
        }
    }

    // Each type uses different fields, so wipe the ones a new type might not use.
    func clearTypeFields() {
        event.price = ""
        event.condition = ""
        event.description = ""
        event.discoType = ""
        event.date = nil
    }

    func saveData() {
        Task {
            do {
                let events = Firestore.firestore().collection("events")
                var document = events.document() // a new document with a new, random id (used for a new team)
                if let id = event.id {
                    document = events.document(id) // this team was saved before, so use its existing document
                }
                if event.ownerUID == nil {
                    event.ownerUID = Auth.auth().currentUser?.uid // a new event belongs to the user who is signed in
                }
                let data = try Firestore.Encoder().encode(event) // convert the Team struct into fields Firestore can store
                try await document.setData(data) // send it to Firestore and wait for the server to confirm
                dismiss()
            } catch {
                print("😡 ERROR: Could not save \(event.name). \(error.localizedDescription)")
            }
        }
    }
    
    // Part 5: upload the picked photo to Cloud Storage, then remember its web address in the team.
    // The address is saved to Firestore later, when the user taps the checkmark.
    func saveImage() {
        guard let selectedPhoto else {
            return // nothing was picked, which is normal, so no error message
        }
        isUploading = true
        Task {
            do {
                guard let data = try await selectedPhoto.loadTransferable(type: Data.self) else {
                    print("😡 ERROR: Could not read the selected photo.")
                    isUploading = false
                    return
                }
                // Each photo gets its own file name inside a "events" folder in Cloud Storage
                let photoReference = Storage.storage().reference().child("events/\(UUID().uuidString).jpg")
                let _ = try await photoReference.putDataAsync(data) // upload, and wait until it finishes
                let url = try await photoReference.downloadURL() // ask Storage for the photo's web address
                event.imageURL = url.absoluteString
            } catch {
                print("😡 ERROR: Could not upload the photo. \(error.localizedDescription)")
            }
            isUploading = false
        }
    }
    
    // Part 6: point the map at the team's university, showing about 750 meters around it
    func showOnMap() {
        cameraPosition = .region(MKCoordinateRegion(center: event.coordinate, latitudinalMeters: 750, longitudinalMeters: 750))
    }
}

#Preview {
    NavigationStack {
        DetailView(event: Events(name: "Baldwin's Bytes", type: "Discover!", address: "140 Commonwealth Ave, Chestnut Hill, MA 02467", latitude: 42.3355488, longitude: -71.1684945))
    }
}
