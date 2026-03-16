//
//  CharacterRowView.swift
//  HarryPotterApp
//
//  Created by Aleksa Vlaski on 13. 3. 2026..
//

import Foundation
import SwiftUI

struct CharacterRowView: View {

    let item: CharacterListItem

    var body: some View {
        HStack(spacing: 12) {

            AsyncImage(url: item.imageURL) { phase in
                
                
                
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure, .empty:
                    placeholderAvatar
                @unknown default:
                    placeholderAvatar
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.headline)
                    .foregroundStyle(.primary)

                if let house = item.house, !house.isEmpty {
                    Text(house)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Circle()
                .fill(item.alive ? Color.green : Color.red)
                .frame(width: 10, height: 10)
        }
        .padding(.vertical, 4)
    }

    private var placeholderAvatar: some View {
        ZStack {
            Circle()
                .fill(Color(.systemGray5))
            Image(systemName: "person.fill")
                .font(.title2)
                .foregroundStyle(.secondary)
        }
    }
}
#Preview {
    CharacterRowView(item: CharacterListItem(
        id: "1",
        name: "Harry Potter",
        imageURL: URL(string: "https://ik.imagekit.io/hpapi/harry.jpg"),
        house: "Gryffindor",
        alive: true
    ))
}
