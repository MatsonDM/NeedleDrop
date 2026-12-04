//
//  VinylCoverView.swift
//  VinylApp
//
//  Created by Swift Class User on 11/30/26.
//

import SwiftUI

struct VinylCoverView: View {
    let vinyl: Vinyl

    var body: some View {
        AsyncImage(url: URL(string: vinyl.thumb ?? "")) { image in // downloads the picture, then shows it
            image
                .resizable()
                .scaledToFit()
        } placeholder: {
            ProgressView() // shown while the picture downloads
        }
        .frame(width: 100, height: 100)
        .clipShape(.rect(cornerRadius: 8))
        .accessibilityLabel(vinyl.title) // VoiceOver reads the title, because the cover has no text
    }
}

#Preview {
    VinylCoverView(vinyl: Vinyl(id: 1, title: "Nirvana - Nirvana"))
}
