# 🎵 Needledrop

Needledrop is an iOS app for vinyl collectors. As an user, you can digitize your personal library or explore events and listening parties posted by other users. Additionally, you can sell vinyls on the app and look at a map view version of all events in the app.

## Key Technologies

- **SwiftUI**: every screen, built with NavigationStack, TabView, List, and LazyVGrid
- **Firebase Authentication**: email/password sign-up and sign-in
- **Cloud Firestore**: live database for saved vinyls, events, and messages
- **Cloud Storage for Firebase**: photo uploads, picked with PhotosPicker
- **Discogs web API**: vinyl search results, fetched with async/await and decoded from JSON into Codable structs
- **MVVM with @Observable**: a ViewModel loads the paged API data
- **Apple MapKit**: a map of event locations, with a Marker for each event
- **Google Places SDK**: search for a venue and fill in its name, address, and coordinates

## Screenshots

## Screenshots

| Login | Events | Your Vinyls | Event Map |
|---|---|---|---|
| <img src="screenshots/login.png" width="200" alt="Needle Drop login screen"> | <img src="screenshots/events.png" width="200" alt="Events list with a garage sale banner"> | <img src="screenshots/library.png" width="200" alt="Your Vinyls collection grid"> | <img src="screenshots/map.png" width="200" alt="Map of event locations around Boston"> |

| 
## Demo Video
[![Needledrop demo video](https://img.youtube.com/vi/W_ABFFmm5Es/hqdefault.jpg)](https://www.youtube.com/shorts/W_ABFFmm5Es)

## Contact

**Your Name**
- LinkedIn: https://www.linkedin.com/in/matson-martin-589426216/[](https://www.linkedin.com/in/your-profile)
- Email: martimad@bc.edu
```
