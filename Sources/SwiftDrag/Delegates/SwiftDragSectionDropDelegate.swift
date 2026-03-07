//
//  SwiftDragSectionDropDelegate.swift
//  SwiftDrag
//
//  Drop delegate for sectioned drag-and-drop lists
//  Handles the logic for moving items within and between sections
//

import SwiftUI
import UIKit

#if !os(watchOS)

// MARK: - SwiftDragSectionDropDelegate

/// Delegate that handles drop operations for sectioned lists (SwiftDragSectionedView).
/// Manages item movement within sections and between different sections.
internal struct SwiftDragSectionDropDelegate<Section: SwiftDragSection>: DropDelegate {

    // MARK: Properties

    /// The target item for the drop. When nil, it means dropping into a section header.
    private let item: Section.Item?
    private let sectionID: Section.ID
    @Binding private var sections: [Section]
    @Binding private var draggedItems: [Section.Item]
    @Binding private var draggedButNotMoving: [Section.Item]
    private let onFirstMove: (() -> Void)?

    private let animation: Animation = .spring

    // MARK: Initialization

    init(
        item: Section.Item?,
        sectionID: Section.ID,
        sections: Binding<[Section]>,
        draggedItems: Binding<[Section.Item]>,
        draggedButNotMoving: Binding<[Section.Item]>,
        onFirstMove: (() -> Void)? = nil
    ) {
        self.item = item
        self.sectionID = sectionID
        self._sections = sections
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
        if let item = item {
            if draggedItems.contains(where: { $0.id == item.id }) ||
               draggedButNotMoving.contains(where: { $0.id == item.id }) {
                return
            }
        }

        // Determine target section
        let toSectionIndex: Int
        if let item, let index = sectionIndex(for: item) {
            toSectionIndex = index
        } else if let index = sections.firstIndex(where: { $0.id == sectionID }) {
            toSectionIndex = index
        } else {
            return
        }

        // Determine target position within section
        let targetPosition: Int
        if let item, let index = itemIndex(for: item) {
            targetPosition = index
        } else {
            targetPosition = .zero
        }

        let isLastItemInSection = item != nil && targetPosition == sections[toSectionIndex].items.count - 1
        let shouldInsertAfter = isLastItemInSection

        // Get current positions of dragged items in the target section
        let draggedIndicesInTarget = draggedItems.compactMap { draggedItem -> Int? in
            guard let section = sectionIndex(for: draggedItem), section == toSectionIndex else {
                return nil
            }
            return itemIndex(for: draggedItem)
        }.sorted()

        // Check if items are already in the correct position (only for same-section moves)
        if !draggedIndicesInTarget.isEmpty && draggedIndicesInTarget.count == draggedItems.count {
            guard let firstDraggedIndexInTarget = draggedIndicesInTarget.first else {
                return
            }

            let finalPosition: Int
            if shouldInsertAfter {
                finalPosition = targetPosition + 1 - draggedItems.count
            } else if targetPosition < firstDraggedIndexInTarget {
                finalPosition = targetPosition
            } else {
                finalPosition = targetPosition - draggedItems.count + 1
            }

            if firstDraggedIndexInTarget == finalPosition &&
               draggedIndicesInTarget == Array(finalPosition..<finalPosition + draggedItems.count) {
                return
            }
        }

        withAnimation(animation) {
            // 1. Remove all dragged items from their current positions
            var itemsToMove: [(item: Section.Item, fromSection: Int)] = []

            for draggedItem in draggedItems.reversed() {
                if let fromSectionIndex = sectionIndex(for: draggedItem),
                   let fromIndex = itemIndex(for: draggedItem) {
                    itemsToMove.append((draggedItem, fromSectionIndex))
                    sections[fromSectionIndex].items.remove(at: fromIndex)
                }
            }

            itemsToMove.reverse()

            // 2. Calculate new insertion position
            let newTargetPosition: Int
            if shouldInsertAfter {
                newTargetPosition = sections[toSectionIndex].items.count
            } else if let item, let newIndex = itemIndex(for: item) {
                var position = newIndex
                if !draggedIndicesInTarget.isEmpty,
                   let firstDraggedIndexInTarget = draggedIndicesInTarget.first,
                   targetPosition > firstDraggedIndexInTarget {
                    position += 1
                }
                newTargetPosition = position
            } else {
                newTargetPosition = 0
            }

            // 3. Insert all items at the new position
            for (offset, (draggedItem, _)) in itemsToMove.enumerated() {
                sections[toSectionIndex].items.insert(draggedItem, at: newTargetPosition + offset)
            }
        }

        playHaptic()
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .cancel)
    }

    func validateDrop(info: DropInfo) -> Bool {
        if item == nil {
            // Dropping on section header - check if item is in same section
            let sectionIndices = Set(draggedItems.compactMap { sectionIndex(for: $0) })
            if sectionIndices.count == 1,
               let sectionIndex = sectionIndices.first,
               sections[sectionIndex].id == sectionID {
                return false // Don't allow drop if already in this section
            } else {
                return true
            }
        }

        return true
    }

    // MARK: Helper Methods

    /// Finds the section index containing the given item
    private func sectionIndex(for item: Section.Item) -> Int? {
        sections.firstIndex(where: { section in
            section.items.contains { $0.id == item.id }
        })
    }

    /// Finds the item index within its section
    private func itemIndex(for item: Section.Item) -> Int? {
        for section in sections {
            if let index = section.items.firstIndex(where: { $0.id == item.id }) {
                return index
            }
        }
        return nil
    }

    private func playHaptic() {
        HapticFeedback.play()
    }
}

#endif
