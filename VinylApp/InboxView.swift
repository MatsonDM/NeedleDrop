//
//  InboxView.swift
//  VinylApp
//
//  The seller's list of buyers who wrote about one sale.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct InboxView: View {
    let event: Events // the sale whose messages we are looking at
    // Every message where I am the seller, kept up to date by Firestore
    @FirestoreQuery(collectionPath: "messages", predicates: [.whereField("sellerUID", isEqualTo: Auth.auth().currentUser?.uid ?? "")]) private var messages: [Message]

    var eventMessages: [Message] { // only the messages about this sale
        var matches: [Message] = []
        for message in messages {
            if message.eventID == event.id {
                matches.append(message)
            }
        }
        return matches
    }

    var buyers: [String] { // every buyer who wrote about this sale, with no repeats
        var found: [String] = []
        for message in eventMessages {
            var alreadyThere = false
            for buyer in found {
                if buyer == message.buyerUID {
                    alreadyThere = true
                }
            }
            if !alreadyThere {
                found.append(message.buyerUID)
            }
        }
        return found
    }

    var body: some View {
        List {
            if buyers.isEmpty {
                Text("No messages yet.")
                    .foregroundStyle(.secondary)
            }
            ForEach(buyers.indices, id: \.self) { index in
                NavigationLink {
                    ChatView(event: event, buyerUID: buyers[index])
                } label: {
                    VStack(alignment: .leading) {
                        Text("Buyer \(index + 1)")
                            .font(.headline)
                        Text(lastMessage(from: buyers[index]))
                            .font(.caption)
                            .lineLimit(1)
                    }
                }
            }
        }
        .listStyle(.plain)
        .background(Color(white: 0.15))
        .navigationTitle("Messages")
    }

    // The newest message in the conversation with one buyer
    func lastMessage(from buyerUID: String) -> String {
        var newest = Message()
        for message in eventMessages {
            if message.buyerUID == buyerUID && message.sentAt > newest.sentAt {
                newest = message
            }
        }
        return newest.text
    }
}

#Preview {
    NavigationStack {
        InboxView(event: Events(name: "Abbey Road", type: "Sale!"))
    }
}
