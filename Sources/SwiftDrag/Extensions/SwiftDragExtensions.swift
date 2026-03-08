//
//  SwiftDragExtensions.swift
//  SwiftDrag
//
//  Extensions for environment values and view modifiers
//

import SwiftUI
import UniformTypeIdentifiers

// MARK: - Environment Keys

private struct DragPreviewCornerRadiusKey: EnvironmentKey {
    static let defaultValue: CGFloat = 12
}

private struct DragRestoreDelayKey: EnvironmentKey {
    static let defaultValue: TimeInterval = 0.2
}

private struct DragSupportedUTTypesKey: EnvironmentKey {
    static let defaultValue: [UTType] = [.data]
}

// MARK: - EnvironmentValues Extension

extension EnvironmentValues {
    /// The corner radius applied to drag preview content.
    /// Set using `.environment(\.dragPreviewCornerRadius, radius)`
    public var dragPreviewCornerRadius: CGFloat {
        get { self[DragPreviewCornerRadiusKey.self] }
        set { self[DragPreviewCornerRadiusKey.self] = newValue }
    }

    /// The delay before restoring the preview view after a drag lift animation.
    /// Set using `.environment(\.dragRestoreDelay, delay)`
    public var dragRestoreDelay: TimeInterval {
        get { self[DragRestoreDelayKey.self] }
        set { self[DragRestoreDelayKey.self] = newValue }
    }

    /// The UTTypes supported for drop operations.
    /// Set using `.environment(\.dragSupportedUTTypes, [.text, .url])`
    /// Defaults to `[.data]` which accepts any data-based drag.
    public var dragSupportedUTTypes: [UTType] {
        get { self[DragSupportedUTTypesKey.self] }
        set { self[DragSupportedUTTypesKey.self] = newValue }
    }
}

// MARK: - Haptic Feedback

import UIKit

/// Shared haptic feedback generator for drag operations
@MainActor
enum HapticFeedback {
    private static let generator = UIImpactFeedbackGenerator(style: .rigid)

    static func prepare() {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        generator.prepare()
    }

    static func play() {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        generator.impactOccurred()
    }
}

// MARK: - Accessibility

extension View {
    /// Adds accessibility support for draggable items
    public func draggableAccessibility(label: String, hint: String = "Double tap and hold to drag") -> some View {
        self
            .accessibilityLabel(label)
            .accessibilityHint(hint)
            .accessibilityAddTraits(.allowsDirectInteraction)
    }
}

// MARK: - View Extension

/// Internal view extension for conditional hiding
internal extension View {
    @ViewBuilder
    func hidden(_ isHidden: Bool) -> some View {
        if isHidden {
            self.hidden()
        } else {
            self
        }
    }
}

// MARK: - Shared Draggable Item Content

/// Internal view that encapsulates the shared drag interaction pattern
/// used by both SwiftDragView and SwiftDragSectionedView.
internal struct SwiftDragItemContent<Card: View, DropIndicator: View, Item: SwiftDragItem>: View {
    let item: Item
    @Binding var draggedItems: [Item]
    @Binding var draggedButNotMoving: [Item]
    let card: (Item) -> Card
    let dropIndicator: (Item) -> DropIndicator
    let dropCompleted: () -> Void
    let onDragEnd: (() -> Void)?

    var body: some View {
        let isBeingDragged = draggedItems.contains(where: { $0.id == item.id })

        ZStack {
            card(item)
                .hidden(item.isDraggable)
                .overlay {
                    if item.isDraggable {
                        DraggableView(
                            preview: { card(item) },
                            dropView: { dropIndicator(item) },
                            itemProvider: { item.getItemProvider() },
                            onDragWillBegin: {
                                // New drag session: clear any stale state
                                draggedItems.removeAll()
                                draggedButNotMoving.removeAll()
                            },
                            onDragDidLift: {
                                HapticFeedback.prepare()
                                // Multi-item: promote previously lifted items
                                if !draggedButNotMoving.isEmpty {
                                    for existing in draggedButNotMoving {
                                        if !draggedItems.contains(where: { $0.id == existing.id }) {
                                            draggedItems.append(existing)
                                        }
                                    }
                                    draggedButNotMoving.removeAll()
                                    if !draggedItems.contains(where: { $0.id == item.id }) {
                                        draggedItems.append(item)
                                    }
                                } else if !draggedItems.isEmpty {
                                    if !draggedItems.contains(where: { $0.id == item.id }) {
                                        draggedItems.append(item)
                                    }
                                } else {
                                    // First item lifted
                                    draggedButNotMoving.append(item)
                                }
                            },
                            onDragWillEnd: {
                                draggedItems.removeAll()
                                draggedButNotMoving.removeAll()
                                onDragEnd?()
                                DispatchQueue.main.async {
                                    dropCompleted()
                                }
                            },
                            onDragDidCancel: {
                                draggedItems.removeAll()
                                draggedButNotMoving.removeAll()
                                onDragEnd?()
                            }
                        )
                    }
                }
                .opacity(isBeingDragged ? 0 : 1)

            if isBeingDragged {
                dropIndicator(item)
                    .allowsHitTesting(false)
            }
        }
    }
}
