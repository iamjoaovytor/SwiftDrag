//
//  SwiftDragDropDelegate.swift
//  SwiftDrag
//
//  Drop delegate for flat (non-sectioned) drag-and-drop lists
//  Handles the logic for reordering items in a single array
//

import SwiftUI
import UIKit

#if !os(watchOS)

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

        guard let targetIndex = index(of: item) else {
            return
        }

        let draggedIndices = draggedItems.compactMap { index(of: $0) }.sorted()

        guard let firstDraggedIndex = draggedIndices.first else {
            return
        }

        let isLastItem = targetIndex == items.count - 1
        let shouldInsertAfter = isLastItem

        let finalPosition: Int
        if shouldInsertAfter {
            finalPosition = targetIndex + 1 - draggedIndices.count
        } else if targetIndex < firstDraggedIndex {
            finalPosition = targetIndex
        } else {
            finalPosition = targetIndex - draggedIndices.count + 1
        }

        if draggedIndices.first == finalPosition &&
           draggedIndices == Array(finalPosition..<finalPosition + draggedItems.count) {
            return
        }

        withAnimation(animation) {
            for idx in draggedIndices.reversed() {
                items.remove(at: idx)
            }

            var newTargetIndex: Int
            if shouldInsertAfter {
                newTargetIndex = items.count
            } else {
                newTargetIndex = index(of: item) ?? targetIndex
                if targetIndex > firstDraggedIndex {
                    newTargetIndex += 1
                }
            }

            for (offset, draggedItem) in draggedItems.enumerated() {
                items.insert(draggedItem, at: newTargetIndex + offset)
            }
        }

        playHaptic()
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .cancel)
    }

    // MARK: Helper Methods

    private func index(of item: Item) -> Int? {
        items.firstIndex(where: { $0.id == item.id })
    }

    private func playHaptic() {
        HapticFeedback.play()
    }
}

#endif
