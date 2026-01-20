//
//  IconPickerView.swift
//  ExpenseTracker
//
//  Created on 2026-01-20.
//

import SwiftUI

/// SF Symbols icon picker trong grid layout
struct IconPickerView: View {
    @Binding var selectedIcon: String?
    
    private let commonIcons = [
        "fork.knife", "cup.and.saucer", "wineglass", "birthday.cake",
        "car.fill", "bus.fill", "bicycle", "airplane",
        "cart.fill", "bag.fill", "gift.fill", "creditcard.fill",
        "ticket.fill", "film.fill", "gamecontroller.fill", "music.note",
        "house.fill", "building.2.fill", "lightbulb.fill", "bolt.fill",
        "heart.fill", "star.fill", "flag.fill", "bell.fill",
        "book.fill", "bookmark.fill", "pencil", "folder.fill",
        "phone.fill", "envelope.fill", "paperplane.fill", "link",
        "square.grid.2x2", "circle.fill", "triangle.fill", "diamond.fill"
    ]
    
    private let columns = [
        GridItem(.adaptive(minimum: 60), spacing: 16)
    ]
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(commonIcons, id: \.self) { icon in
                    IconCell(
                        icon: icon,
                        isSelected: selectedIcon == icon
                    )
                    .onTapGesture {
                        selectedIcon = icon
                    }
                }
            }
            .padding()
        }
    }
}

private struct IconCell: View {
    let icon: String
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(isSelected ? .white : .primary)
                .frame(width: 60, height: 60)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? Color.blue : Color(.systemGray6))
                )
        }
    }
}

#Preview {
    IconPickerView(selectedIcon: .constant("fork.knife"))
}
