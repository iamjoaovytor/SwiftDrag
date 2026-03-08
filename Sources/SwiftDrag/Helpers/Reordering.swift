//
//  Reordering.swift
//  SwiftDrag
//
//  Pure reordering logic extracted for testability
//

import Foundation

enum Reordering {

    /// Reorders items in a flat list by moving dragged items to the target position.
    /// Returns `true` if items were actually moved.
    @discardableResult
    static func reorderFlatList<Item: SwiftDragItem>(
        target: Item,
        items: inout [Item],
        draggedItems: [Item]
    ) -> Bool {
        guard let targetIndex = items.firstIndex(where: { $0.id == target.id }),
              !draggedItems.contains(where: { $0.id == target.id }) else {
            return false
        }

        let draggedIndices = draggedItems.compactMap { dragged in
            items.firstIndex(where: { $0.id == dragged.id })
        }.sorted()

        guard let firstDraggedIndex = draggedIndices.first else {
            return false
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
            return false
        }

        for idx in draggedIndices.reversed() {
            items.remove(at: idx)
        }

        var newTargetIndex: Int
        if shouldInsertAfter {
            newTargetIndex = items.count
        } else {
            newTargetIndex = items.firstIndex(where: { $0.id == target.id }) ?? targetIndex
            if targetIndex > firstDraggedIndex {
                newTargetIndex += 1
            }
        }

        for (offset, draggedItem) in draggedItems.enumerated() {
            items.insert(draggedItem, at: newTargetIndex + offset)
        }

        return true
    }

    /// Reorders items across sections by moving dragged items to the target position.
    /// When `target` is nil, items are inserted at the beginning of the section.
    /// Returns `true` if items were actually moved.
    @discardableResult
    static func reorderSectionedList<Section: SwiftDragSection>(
        target: Section.Item?,
        toSectionIndex: Int,
        sections: inout [Section],
        draggedItems: [Section.Item]
    ) -> Bool {
        let targetPosition: Int
        if let target {
            guard let index = itemIndex(for: target, in: sections),
                  !draggedItems.contains(where: { $0.id == target.id }) else { return false }
            targetPosition = index
        } else {
            targetPosition = 0
        }

        let isLastItemInSection = target != nil &&
            targetPosition == sections[toSectionIndex].items.count - 1
        let shouldInsertAfter = isLastItemInSection

        let draggedIndicesInTarget = draggedItems.compactMap { draggedItem -> Int? in
            guard let section = sectionIndex(for: draggedItem, in: sections),
                  section == toSectionIndex else {
                return nil
            }
            return itemIndex(for: draggedItem, in: sections)
        }.sorted()

        // Check if items are already in the correct position (same-section moves)
        if !draggedIndicesInTarget.isEmpty && draggedIndicesInTarget.count == draggedItems.count {
            guard let firstDraggedIndexInTarget = draggedIndicesInTarget.first else {
                return false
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
                return false
            }
        }

        // 1. Remove all dragged items from their current positions
        for draggedItem in draggedItems.reversed() {
            if let fromSectionIndex = sectionIndex(for: draggedItem, in: sections),
               let fromIndex = itemIndex(for: draggedItem, in: sections) {
                sections[fromSectionIndex].items.remove(at: fromIndex)
            }
        }

        // 2. Calculate new insertion position
        let newTargetPosition: Int
        if shouldInsertAfter {
            newTargetPosition = sections[toSectionIndex].items.count
        } else if let target, let newIndex = itemIndex(for: target, in: sections) {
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
        for (offset, draggedItem) in draggedItems.enumerated() {
            sections[toSectionIndex].items.insert(draggedItem, at: newTargetPosition + offset)
        }

        return true
    }

    // MARK: - Helpers

    static func sectionIndex<Section: SwiftDragSection>(
        for item: Section.Item,
        in sections: [Section]
    ) -> Int? {
        sections.firstIndex { section in
            section.items.contains { $0.id == item.id }
        }
    }

    static func itemIndex<Section: SwiftDragSection>(
        for item: Section.Item,
        in sections: [Section]
    ) -> Int? {
        for section in sections {
            if let index = section.items.firstIndex(where: { $0.id == item.id }) {
                return index
            }
        }
        return nil
    }
}
