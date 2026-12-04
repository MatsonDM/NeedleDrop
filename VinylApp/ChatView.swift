//
//  ChatView.swift
//  VinylApp
//
//  One conversation between a buyer and the seller of one sale.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ChatView: View {
    let event: Events // the sale the conversation is about
    let buyerUID: String // which buyer the conversation is with
    // Two live lists. Security Rules only let me read messages I am part of, so each list says which side I am.
    @FirestoreQuery(collectionPath: "messages", predicates: [.whereField("buyerUID", isEqualTo: Auth.auth().currentUser?.uid ?? "")]) private var messagesAsBuyer: [Message]
    @FirestoreQuery(collectionPath: "messages", predicates: [.whereField("sellerUID", isEqualTo: Auth.auth().currentUser?.uid ?? "")]) private var messagesAsSeller: [Message]
    @State private var messageText = "" // what the user is typing

    var currentUID: String { // the signed-in user's id ("" if no one is signed in)
        return Auth.auth().currentUser?.uid ?? ""
    }

    var chatMessages: [Message] { // only this sale and this buyer, oldest first
        var all = messagesAsBuyer
        all += messagesAsSeller // put both lists together
        var matches: [Message] = []
        for message in all {
            if message.eventID == event.id && message.buyerUID == buyerUID {
                matches.append(message)
            }
        }
        for i in 0..<matches.count {
            for j in (i + 1)..<matches.count {
                if matches[j].sentAt < matches[i].sentAt {
                    let temp = matches[i] // swap the two messages
                    matches[i] = matches[j]
                    matches[j] = temp
                }
            }
        }
        return matches
    }

    var body: some View {
        VStack {
            ScrollView {
                VStack(spacing: 8) {
                    if chatMessages.isEmpty {
                        Text("No messages yet. Say hello!")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(chatMessages) { message in
                        HStack {
                            if message.senderUID == currentUID {
                                Spacer() // my messages sit on the right
                            }
                            Text(message.text)
                                .padding()
                                .background(message.senderUID == currentUID ? Color.orange : Color.gray)
                                .clipShape(.rect(cornerRadius: 12))
                            if message.senderUID != currentUID {
                                Spacer() // their messages sit on the left
                            }
                        }
                    }
                }
                .padding()
            }
            HStack {
                TextField("Message", text: $messageText)
                    .textFieldStyle(.roundedBorder)
                Button("Send", systemImage: "paperplane") {
                    sendMessage()
                }
                .buttonStyle(.glassProminent)
                .tint(.orange)
                .disabled(messageText.isEmpty)
            }
            .padding()
        }
        .background(Color(white: 0.15))
        .navigationTitle(event.name)
    }

    func sendMessage() {
        guard let eventID = event.id, let sellerUID = event.ownerUID else {
            print("😡 ERROR: Could not send a message about \(event.name) because the event has no id or no owner.")
            return
        }
        guard !currentUID.isEmpty else {
            print("😡 ERROR: Could not send a message about \(event.name) because no one is signed in.")
            return
        }
        Task {
            do {
                var message = Message()
                message.eventID = eventID
                message.buyerUID = buyerUID
                message.sellerUID = sellerUID
                message.senderUID = currentUID
                message.text = messageText
                let document = Firestore.firestore().collection("messages").document() // a new document with a new, random id
                let data = try Firestore.Encoder().encode(message)
                try await document.setData(data)
                messageText = "" // empty the box only after the server said yes
            } catch {
                print("😡 ERROR: Could not send a message about \(event.name). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        ChatView(event: Events(name: "Abbey Road", type: "Sale!"), buyerUID: "preview")
    }
}
