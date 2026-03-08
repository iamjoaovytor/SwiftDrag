//
//  ReorderingTests.swift
//  SwiftDragTests
//

import Testing
import Foundation
@testable import SwiftDrag

// MARK: - Test Models

struct TestItem: SwiftDragItem {
    let id: UUID
    let title: String
    var isDraggable: Bool = true

    init(_ title: String, id: UUID = UUID()) {
        self.id = id
        self.title = title
    }
}

struct TestSection: SwiftDragSection {
    let id: UUID
    let title: String
    var items: [TestItem]

    init(_ title: String, items: [TestItem], id: UUID = UUID()) {
        self.id = id
        self.title = title
        self.items = items
    }
}

// MARK: - Flat List Reordering Tests

@Suite("Flat list reordering")
struct FlatListReorderingTests {

    @Test("Move single item forward")
    func moveSingleItemForward() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")
        let d = TestItem("D")

        var items = [a, b, c, d]

        // Drag B to D's position
        Reordering.reorderFlatList(target: d, items: &items, draggedItems: [b])

        #expect(items.map(\.title) == ["A", "C", "D", "B"])
    }

    @Test("Move single item backward")
    func moveSingleItemBackward() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")
        let d = TestItem("D")

        var items = [a, b, c, d]

        // Drag D to A's position
        Reordering.reorderFlatList(target: a, items: &items, draggedItems: [d])

        #expect(items.map(\.title) == ["D", "A", "B", "C"])
    }

    @Test("Move multiple items forward")
    func moveMultipleItemsForward() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")
        let d = TestItem("D")
        let e = TestItem("E")

        var items = [a, b, c, d, e]

        // Drag A, B to D's position
        Reordering.reorderFlatList(target: d, items: &items, draggedItems: [a, b])

        #expect(items.map(\.title) == ["C", "D", "A", "B", "E"])
    }

    @Test("Move to last position")
    func moveToLastPosition() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var items = [a, b, c]

        // Drag A to last item (C)
        Reordering.reorderFlatList(target: c, items: &items, draggedItems: [a])

        #expect(items.map(\.title) == ["B", "C", "A"])
    }

    @Test("No-op when already in position")
    func noOpWhenAlreadyInPosition() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var items = [a, b, c]

        let moved = Reordering.reorderFlatList(target: b, items: &items, draggedItems: [b])

        #expect(!moved)
        #expect(items.map(\.title) == ["A", "B", "C"])
    }

    @Test("Returns false for unknown target")
    func returnsFalseForUnknownTarget() {
        let a = TestItem("A")
        let unknown = TestItem("X")

        var items = [a]

        let moved = Reordering.reorderFlatList(target: unknown, items: &items, draggedItems: [a])

        #expect(!moved)
    }

    @Test("Returns false for empty dragged items")
    func returnsFalseForEmptyDraggedItems() {
        let a = TestItem("A")

        var items = [a]

        let moved = Reordering.reorderFlatList(target: a, items: &items, draggedItems: [])

        #expect(!moved)
    }

    @Test("Move to first position")
    func moveToFirstPosition() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var items = [a, b, c]

        Reordering.reorderFlatList(target: a, items: &items, draggedItems: [c])

        #expect(items.map(\.title) == ["C", "A", "B"])
    }

    @Test("Returns false when target is a dragged item")
    func returnsFalseWhenTargetIsDragged() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var items = [a, b, c]

        let moved = Reordering.reorderFlatList(target: b, items: &items, draggedItems: [b, c])

        #expect(!moved)
        #expect(items.map(\.title) == ["A", "B", "C"])
    }

    @Test("Move non-contiguous items forward")
    func moveNonContiguousItemsForward() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")
        let d = TestItem("D")
        let e = TestItem("E")

        var items = [a, b, c, d, e]

        // Drag A and C (non-contiguous) to E
        Reordering.reorderFlatList(target: e, items: &items, draggedItems: [a, c])

        #expect(items.map(\.title) == ["B", "D", "E", "A", "C"])
    }

    @Test("Move non-contiguous items backward")
    func moveNonContiguousItemsBackward() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")
        let d = TestItem("D")
        let e = TestItem("E")

        var items = [a, b, c, d, e]

        // Drag C and E (non-contiguous) to A
        Reordering.reorderFlatList(target: a, items: &items, draggedItems: [c, e])

        #expect(items.map(\.title) == ["C", "E", "A", "B", "D"])
    }

    @Test("Move single item to adjacent position forward")
    func moveSingleItemAdjacentForward() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var items = [a, b, c]

        Reordering.reorderFlatList(target: b, items: &items, draggedItems: [a])

        #expect(items.map(\.title) == ["B", "A", "C"])
    }

    @Test("Move single item to adjacent position backward")
    func moveSingleItemAdjacentBackward() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var items = [a, b, c]

        Reordering.reorderFlatList(target: b, items: &items, draggedItems: [c])

        #expect(items.map(\.title) == ["A", "C", "B"])
    }

    @Test("Two-item list swap")
    func twoItemListSwap() {
        let a = TestItem("A")
        let b = TestItem("B")

        var items = [a, b]

        Reordering.reorderFlatList(target: b, items: &items, draggedItems: [a])
        #expect(items.map(\.title) == ["B", "A"])

        Reordering.reorderFlatList(target: b, items: &items, draggedItems: [a])
        #expect(items.map(\.title) == ["A", "B"])
    }
}

// MARK: - Sectioned List Reordering Tests

@Suite("Sectioned list reordering")
struct SectionedListReorderingTests {

    @Test("Move item within same section")
    func moveWithinSameSection() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var sections = [
            TestSection("S1", items: [a, b, c]),
        ]

        // Drag A to C's position
        Reordering.reorderSectionedList(
            target: c,
            toSectionIndex: 0,
            sections: &sections,
            draggedItems: [a]
        )

        #expect(sections[0].items.map(\.title) == ["B", "C", "A"])
    }

    @Test("Move item to different section")
    func moveToDifferentSection() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var sections = [
            TestSection("S1", items: [a, b]),
            TestSection("S2", items: [c]),
        ]

        // Drag A to C's position in S2 — inserts at target's index
        Reordering.reorderSectionedList(
            target: c,
            toSectionIndex: 1,
            sections: &sections,
            draggedItems: [a]
        )

        #expect(sections[0].items.map(\.title) == ["B"])
        #expect(sections[1].items.map(\.title) == ["C", "A"])
    }

    @Test("Move item to section header (nil target)")
    func moveToSectionHeader() {
        let a = TestItem("A")
        let b = TestItem("B")

        var sections = [
            TestSection("S1", items: [a]),
            TestSection("S2", items: [b]),
        ]

        // Drag A to S2 header (nil target = insert at beginning)
        Reordering.reorderSectionedList(
            target: nil,
            toSectionIndex: 1,
            sections: &sections,
            draggedItems: [a]
        )

        #expect(sections[0].items.isEmpty)
        #expect(sections[1].items.map(\.title) == ["A", "B"])
    }

    @Test("Move to empty section via header")
    func moveToEmptySection() {
        let a = TestItem("A")

        var sections = [
            TestSection("S1", items: [a]),
            TestSection("S2", items: []),
        ]

        Reordering.reorderSectionedList(
            target: nil,
            toSectionIndex: 1,
            sections: &sections,
            draggedItems: [a]
        )

        #expect(sections[0].items.isEmpty)
        #expect(sections[1].items.map(\.title) == ["A"])
    }

    @Test("Move multiple items across sections")
    func moveMultipleItemsAcrossSections() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var sections = [
            TestSection("S1", items: [a, b]),
            TestSection("S2", items: [c]),
        ]

        // Target C is the last item in S2, so items insert after it
        Reordering.reorderSectionedList(
            target: c,
            toSectionIndex: 1,
            sections: &sections,
            draggedItems: [a, b]
        )

        #expect(sections[0].items.isEmpty)
        #expect(sections[1].items.map(\.title) == ["C", "A", "B"])
    }

    @Test("No-op when already in correct position")
    func noOpWhenAlreadyInPosition() {
        let a = TestItem("A")
        let b = TestItem("B")

        var sections = [
            TestSection("S1", items: [a, b]),
        ]

        let moved = Reordering.reorderSectionedList(
            target: a,
            toSectionIndex: 0,
            sections: &sections,
            draggedItems: [a]
        )

        #expect(!moved)
        #expect(sections[0].items.map(\.title) == ["A", "B"])
    }

    @Test("Move item to last position within same section")
    func moveToLastPositionInSection() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var sections = [
            TestSection("S1", items: [a, b, c]),
        ]

        Reordering.reorderSectionedList(
            target: c,
            toSectionIndex: 0,
            sections: &sections,
            draggedItems: [a]
        )

        #expect(sections[0].items.map(\.title) == ["B", "C", "A"])
    }

    @Test("Move items from different sections to a third section")
    func moveFromDifferentSectionsToThird() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var sections = [
            TestSection("S1", items: [a]),
            TestSection("S2", items: [b]),
            TestSection("S3", items: [c]),
        ]

        Reordering.reorderSectionedList(
            target: c,
            toSectionIndex: 2,
            sections: &sections,
            draggedItems: [a, b]
        )

        #expect(sections[0].items.isEmpty)
        #expect(sections[1].items.isEmpty)
        #expect(sections[2].items.map(\.title) == ["C", "A", "B"])
    }

    @Test("Move item backward within same section")
    func moveBackwardWithinSection() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var sections = [
            TestSection("S1", items: [a, b, c]),
        ]

        Reordering.reorderSectionedList(
            target: a,
            toSectionIndex: 0,
            sections: &sections,
            draggedItems: [c]
        )

        #expect(sections[0].items.map(\.title) == ["C", "A", "B"])
    }

    @Test("Move to empty section via nil target")
    func moveToEmptySectionNilTarget() {
        let a = TestItem("A")
        let b = TestItem("B")

        var sections = [
            TestSection("S1", items: [a, b]),
            TestSection("S2", items: []),
        ]

        Reordering.reorderSectionedList(
            target: nil,
            toSectionIndex: 1,
            sections: &sections,
            draggedItems: [a, b]
        )

        #expect(sections[0].items.isEmpty)
        #expect(sections[1].items.map(\.title) == ["A", "B"])
    }

    @Test("Move multiple items within section preserves relative order")
    func moveMultiplePreservesOrder() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")
        let d = TestItem("D")
        let e = TestItem("E")

        var sections = [
            TestSection("S1", items: [a, b, c, d, e]),
        ]

        // Drag A and B to D's position
        Reordering.reorderSectionedList(
            target: d,
            toSectionIndex: 0,
            sections: &sections,
            draggedItems: [a, b]
        )

        #expect(sections[0].items.map(\.title) == ["C", "D", "A", "B", "E"])
    }

    @Test("Section helper finds correct section index")
    func sectionIndexHelper() {
        let a = TestItem("A")
        let b = TestItem("B")

        let sections = [
            TestSection("S1", items: [a]),
            TestSection("S2", items: [b]),
        ]

        #expect(Reordering.sectionIndex(for: a, in: sections) == 0)
        #expect(Reordering.sectionIndex(for: b, in: sections) == 1)

        let unknown = TestItem("X")
        #expect(Reordering.sectionIndex(for: unknown, in: sections) == nil)
    }

    @Test("Returns false when target is a dragged item in section")
    func returnsFalseWhenTargetIsDraggedInSection() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        var sections = [
            TestSection("S1", items: [a, b, c]),
        ]

        let moved = Reordering.reorderSectionedList(
            target: b,
            toSectionIndex: 0,
            sections: &sections,
            draggedItems: [b, c]
        )

        #expect(!moved)
        #expect(sections[0].items.map(\.title) == ["A", "B", "C"])
    }

    @Test("Item index helper finds correct index within section")
    func itemIndexHelper() {
        let a = TestItem("A")
        let b = TestItem("B")
        let c = TestItem("C")

        let sections = [
            TestSection("S1", items: [a, b]),
            TestSection("S2", items: [c]),
        ]

        #expect(Reordering.itemIndex(for: a, in: sections) == 0)
        #expect(Reordering.itemIndex(for: b, in: sections) == 1)
        #expect(Reordering.itemIndex(for: c, in: sections) == 0)

        let unknown = TestItem("X")
        #expect(Reordering.itemIndex(for: unknown, in: sections) == nil)
    }
}
