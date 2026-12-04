//
//  Message.swift
//  VinylApp
//
//  One message = one document in the Firestore collection named "messages".
//

import Foundation
import FirebaseFirestore

struct Message: Codable, Identifiable {
    @DocumentID var id: String? // Firestore fills this in. It is nil until the message is saved.
    var eventID = "" // the sale this message is about
    var buyerUID = "" // the user who is asking about the sale
    var sellerUID = "" // the user who made the sale
    var senderUID = "" // who wrote this message: the buyer or the seller
    var text = ""
    var sentAt = Date() // when it was sent, used to put messages in order
}
