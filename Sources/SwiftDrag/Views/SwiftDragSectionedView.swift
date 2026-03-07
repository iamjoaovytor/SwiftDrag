//
//  SwiftDragSectionedView.swift
//  SwiftDrag
//
//  SwiftUI view for sectioned drag-and-drop lists
//

import SwiftUI
import UniformTypeIdentifiers

// MARK: - SwiftDragSectionedView

/// A reusable SwiftUI view that supports sectioned drag-and-drop reordering of items.
///
/// Each section has a header and a list of draggable items represented by `Card`.
///
/// - Parameters:
///   - Header: A view shown as the section header.
///   - Card: A draggable item view.
///   - DropView: A view to display during drag-over state.
///   - Section: The section type conforming to `SwiftDragSection`.
///
/// - Example:
/// ```swift
/// SwiftDragSectionedView(sections: $sections) { section in
///     Text(section.title)
/// } card: { item in
///     Text(item.title)
/// } dropView: { item in
///     Color.gray
/// } dropCompleted: {
///     print("Drop completed")
/// }
/// ```
public struct SwiftDragSectionedView<Header: View,
                                     Card: View,
                                     DropView: View,
                                     Section: SwiftDragSection>: View {

    @Environment(\.dragSupportedUTTypes) private var supportedUTTypes

    @Binding private var sections: [Section]
    @State private var draggedItems: [Section.Item] = []
    @State private var draggedButNotMoving: [Section.Item] = []
    @State private var refreshTrigger = 0

    private let header: (Section) -> Header
    private let card: (Section.Item) -> Card
    private let dropView: (Section.Item) -> DropView
    private let dropCompleted: () -> Void

    /// Creates a sectioned drag-and-drop view.
    /// - Parameters:
    ///   - sections: A binding to an array of sections.
    ///   - header: View builder for each section header.
    ///   - card: View builder for each item.
    ///   - dropView: View builder for the drop-over indicator.
    ///   - dropCompleted: Called when a drop completes.
    public init(
        sections: Binding<[Section]>,
        @ViewBuilder header: @escaping (Section) -> Header,
        @ViewBuilder card: @escaping (Section.Item) -> Card,
        @ViewBuilder dropView: @escaping (Section.Item) -> DropView,
        dropCompleted: @escaping () -> Void
    ) {
        self._sections = sections
        self.header = header
        self.card = card
        self.dropView = dropView
        self.dropCompleted = dropCompleted
    }

    public var body: some View {
        let isDragging = !draggedItems.isEmpty || !draggedButNotMoving.isEmpty

        ForEach(sections) { section in
            header(section)
                .onDrop(
                    of: supportedUTTypes,
                    delegate: SwiftDragSectionDropDelegate(
                        item: nil,
                        sectionID: section.id,
                        sections: $sections,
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
                .overlay(alignment: .bottom) {
                    if section.items.isEmpty && isDragging {
                        Color.clear
                            .frame(height: 60)
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                            .offset(y: 60)
                            .onDrop(
                                of: supportedUTTypes,
                                delegate: SwiftDragSectionDropDelegate(
                                    item: nil,
                                    sectionID: section.id,
                                    sections: $sections,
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
                    }
                }

            ForEach(section.items) { item in
                SwiftDragItemContent(
                    item: item,
                    draggedItems: $draggedItems,
                    draggedButNotMoving: $draggedButNotMoving,
                    card: card,
                    dropIndicator: dropView,
                    dropCompleted: dropCompleted,
                    onDragEnd: { refreshTrigger &+= 1 }
                )
                .id("\(item.id)-\(refreshTrigger)")
                .onDrop(
                    of: supportedUTTypes,
                    delegate: SwiftDragSectionDropDelegate(
                        item: item,
                        sectionID: section.id,
                        sections: $sections,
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
            }
        }
    }
}
