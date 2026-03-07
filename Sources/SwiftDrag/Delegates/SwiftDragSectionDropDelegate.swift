//
//  SwiftDragSectionDropDelegate.swift
//  SwiftDrag
//
//  Drop delegate for sectioned drag-and-drop lists
//  Handles the logic for moving items within and between sections
//

import SwiftUI
import UIKit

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
        if let item, let index = Reordering.sectionIndex(for: item, in: sections) {
            toSectionIndex = index
        } else if let index = sections.firstIndex(where: { $0.id == sectionID }) {
            toSectionIndex = index
        } else {
            return
        }

        withAnimation(animation) {
            let moved = Reordering.reorderSectionedList(
                target: item,
                toSectionIndex: toSectionIndex,
                sections: &sections,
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

    func validateDrop(info: DropInfo) -> Bool {
        if item == nil {
            // Dropping on section header - check if item is in same section
            let sectionIndices = Set(draggedItems.compactMap { Reordering.sectionIndex(for: $0, in: sections) })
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

    private func playHaptic() {
        HapticFeedback.play()
    }
}
