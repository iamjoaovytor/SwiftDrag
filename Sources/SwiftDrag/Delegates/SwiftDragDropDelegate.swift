//
//  SwiftDragDropDelegate.swift
//  SwiftDrag
//
//  Drop delegate for flat (non-sectioned) drag-and-drop lists
//  Handles the logic for reordering items in a single array
//

import SwiftUI
import UIKit

// MARK: - SwiftDragDropDelegate

/// Delegate that handles drop operations for flat lists (SwiftDragView).
/// Manages item reordering, animations, and haptic feedback.
internal struct SwiftDragDropDelegate<Item: SwiftDragItem>: DropDelegate {

    // MARK: Properties

    private let item: Item
    @Binding private var items: [Item]
    @Binding private var draggedItems: [Item]
    @Binding private var draggedButNotMoving: [Item]
    private let onFirstMove: (() -> Void)?

    private let animation: Animation = .spring

    // MARK: Initialization

    init(
        item: Item,
        items: Binding<[Item]>,
        draggedItems: Binding<[Item]>,
        draggedButNotMoving: Binding<[Item]>,
        onFirstMove: (() -> Void)? = nil
    ) {
        self.item = item
        self._items = items
        self._draggedItems = draggedItems
        self._draggedButNotMoving = draggedButNotMoving
        self.onFirstMove = onFirstMove
    }

    // MARK: DropDelegate Methods

    func performDrop(info: DropInfo) -> Bool {
        return !draggedItems.isEmpty
    }

    func dropEntered(info: DropInfo) {
        if draggedItems.isEmpty {
            onFirstMove?()
        }

        guard !draggedItems.isEmpty else {
            return
        }

        // Prevent inserting on top of any dragged item (including those not moving yet)
        if draggedItems.contains(where: { $0.id == item.id }) ||
           draggedButNotMoving.contains(where: { $0.id == item.id }) {
            return
        }

        withAnimation(animation) {
            let moved = Reordering.reorderFlatList(
                target: item,
                items: &items,
                draggedItems: draggedItems
            )
            if moved {
                playHaptic()
            }
        }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .cancel)
    }

    // MARK: Helper Methods

    private func playHaptic() {
        HapticFeedback.play()
    }
}
