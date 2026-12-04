//
//  EventBannerView.swift
//  VinylApp
//
//  Created by Swift Class User on 11/30/26.
//

import SwiftUI

struct EventBannerView: View {
    let event: Events
    var body: some View {
            if let url = URL(string: event.imageURL) { // URL(string:) is nil when imageURL is ""
                AsyncImage(url: url) { image in // downloads the image from the web, then shows it
                    image
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                } placeholder: {
                    ProgressView() // shown while the image downloads
                }
                .frame(maxWidth: .infinity)
                .overlay (alignment: .topTrailing){
                    if event.type == EventType.sale.rawValue {
                            Text("Condition: \(event.condition)")
                                .font(.title2)
                                .padding()
                    }
                }
                .overlay {
                    VStack{
                        Text(event.name)
                            .font(.custom("Shrikhand-Regular", size: 30))
                            .frame(alignment: .center)
                            .bold()
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.5)
                            .foregroundStyle(.white)
                            .shadow(color: .black, radius: 4)
                            .padding(.bottom)
                        if let date = event.date { // show "When:" only when a time was chosen
                            HStack {
                                Text("When:")
                                    .bold()
                                Text("\(date.formatted(date: .numeric, time: .shortened))")
                            }
                                .font(Font.system(size: 15))
                                .minimumScaleFactor(0.2)
                                .lineLimit(1)
                                .frame(width: 190, alignment: .leading)
                                .foregroundStyle(.white)
                                .shadow(color: .black, radius: 4)
                                .padding(.bottom)
                        }
                        HStack {
                            Text("Where:")
                                .bold()
                            Text("\(event.address)")
                        }
                            .font(Font.system(size: 15))
                            .minimumScaleFactor(0.2)
                            .lineLimit(3)
                            .frame(width: 190, alignment: .leading)
                            .foregroundStyle(.white)
                            .shadow(color: .black, radius: 4)
                            .padding(.bottom)
                    }
                }
                .overlay(alignment: .bottom){
                    HStack{
                        if event.type == EventType.sale.rawValue && event.description != ""{
                            Text("$\(event.price)")
                                .font(.title)
                                .frame(alignment: .trailing)
                                .bold()
                                .foregroundStyle(.white)
                                .shadow(color: .black, radius: 4)
                                .padding()
                            Spacer()
                            Text("Description: \(event.description)")
                                .font(.caption)
                                .minimumScaleFactor(0.2)
                                .multilineTextAlignment(.leading)
                                .frame(width: 190, alignment: .leading)
                                .bold()
                                .foregroundStyle(.white)
                                .shadow(color: .black, radius: 4)
                        } else if event.description != ""{
                            Text("Description: \(event.description)")
                                .font(Font.system(size: 15))
                                .minimumScaleFactor(0.2)
                                .multilineTextAlignment(.leading)
                                .frame(width: 190, alignment: .center)
                                .bold()
                                .foregroundStyle(.white)
                                .shadow(color: .black, radius: 4)
                        } else if event.type == EventType.sale.rawValue{
                            Text("$\(event.price)")
                                .font(.title)
                                .frame(alignment: .trailing)
                                .bold()
                                .foregroundStyle(.white)
                                .shadow(color: .black, radius: 4)
                                .padding()
                        }
                    }
                    .padding(.bottom)
                }
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.gray)
                    .frame(height: 200)
            }
        }
}

#Preview {
        EventBannerView(event: Events(name: "Baldwin's Bytes", type: "Sale!", address: "140 Commonwealth Ave, Chestnut Hill, MA 02467"))
}
