//
//  SwiftDragView.swift
//  SwiftDrag
//
//  SwiftUI view for flat (non-sectioned) drag-and-drop lists
//

import SwiftUI
import UniformTypeIdentifiers

// MARK: - SwiftDragView

/// A reusable SwiftUI view that supports drag-and-drop reordering of a flat list of items.
///
/// - Parameters:
///   - Card: The draggable item view.
///   - DropView: A view to show during a drag-over state.
///   - Item: The item type conforming to `SwiftDragItem`.
///
/// - Example:
/// ```swift
/// SwiftDragView(items: $tasks) { item in
///     Text(item.title)
/// } dropView: { item in
///     Color.secondary
/// } dropCompleted: {
///     print("Items reordered")
/// }
/// ```
public struct SwiftDragView<Card: View, DropView: View, Item: SwiftDragItem>: View {

    @Environment(\.dragSupportedUTTypes) private var supportedUTTypes

    @State private var draggedItems: [Item] = []
    @State private var draggedButNotMoving: [Item] = []

    @Binding var items: [Item]
    private let card: (Item) -> Card
    private let dropView: (Item) -> DropView
    private let dropCompleted: () -> Void

    /// Creates a drag-and-drop view for a flat list of items.
    /// - Parameters:
    ///   - items: A binding to an array of items.
    ///   - card: View builder for each item.
    ///   - dropView: View builder for the drop-over indicator.
    ///   - dropCompleted: Called when a drop completes.
    public init(
        items: Binding<[Item]>,
        @ViewBuilder card: @escaping (Item) -> Card,
        @ViewBuilder dropView: @escaping (Item) -> DropView,
        dropCompleted: @escaping () -> Void
    ) {
        self._items = items
        self.card = card
        self.dropView = dropView
        self.dropCompleted = dropCompleted
    }

    public var body: some View {
        ForEach(items) { item in
            #if os(watchOS)
            card(item)
            #else
            SwiftDragItemContent(
                item: item,
                draggedItems: $draggedItems,
                draggedButNotMoving: $draggedButNotMoving,
                card: card,
                dropIndicator: dropView,
                dropCompleted: dropCompleted,
                onDragEnd: nil
            )
            .onDrop(
                of: supportedUTTypes,
                delegate: SwiftDragDropDelegate(
                    item: item,
                    items: $items,
                    draggedItems: $draggedItems,
                    draggedButNotMoving: $draggedButNotMoving,
                    onFirstMove: {
                        for draggedItem in draggedButNotMoving {
                            if !draggedItems.contains(where: { $0.id == draggedItem.id }) {
                                draggedItems.append(draggedItem)
                            }
                        }
                        draggedButNotMoving.removeAll()
                    }
                )
            )
            #endif
        }
    }
}
