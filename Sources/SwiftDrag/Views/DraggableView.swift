//
//  DraggableView.swift
//  SwiftDrag
//
//  Created by iamjoaovytor on 06/03/26.
//

import SwiftUI
import UIKit

/// A SwiftUI-compatible wrapper for a `UIView` that supports UIDragInteraction.
///
/// Allows injecting drag preview and drop views with drag lifecycle callbacks.
///
/// - Parameters:
///   - Preview: The view used as the visual representation during drag.
///   - DropView: The view displayed when the item is being dragged.
///   - itemProvider: Provides the data for the drag session.
///   - onDragWillBegin: Called when a drag is about to begin.
///   - onDragWillEnd: Called when the drag session ends.
struct DraggableView<Preview: View, DropView: View>: UIViewRepresentable {

    @Environment(\.dragPreviewCornerRadius) private var dragPreviewCornerRadius
    @Environment(\.dragRestoreDelay) private var dragRestoreDelay

    private let itemProvider: () -> NSItemProvider
    private let onDragWillBegin: (() -> Void)?
    private let onDragDidLift: (() -> Void)?
    private let onDragWillEnd: (() -> Void)?
    private let onDragDidCancel: (() -> Void)?
    private let preview: () -> Preview
    private let dropView: () -> DropView

    /// Initializes a draggable view.
    /// - Parameters:
    ///   - preview: The drag preview view.
    ///   - dropView: The drop indicator view.
    ///   - itemProvider: Closure to provide the drag item.
    ///   - onDragWillBegin: Called before drag starts.
    ///   - onDragDidLift: Called when item is lifted (animation starts).
    ///   - onDragWillEnd: Called when drag ends.
    ///   - onDragDidCancel: Called when drag is cancelled.
    init(
        @ViewBuilder preview: @escaping () -> Preview,
        @ViewBuilder dropView: @escaping () -> DropView,
        itemProvider: @escaping () -> NSItemProvider,
        onDragWillBegin: (() -> Void)?,
        onDragDidLift: (() -> Void)? = nil,
        onDragWillEnd: (() -> Void)?,
        onDragDidCancel: (() -> Void)? = nil
    ) {
        self.preview = preview
        self.dropView = dropView
        self.itemProvider = itemProvider
        self.onDragWillBegin = onDragWillBegin
        self.onDragDidLift = onDragDidLift
        self.onDragWillEnd = onDragWillEnd
        self.onDragDidCancel = onDragDidCancel
    }

    func makeUIView(context: Context) -> DraggableUIView {
        let previewHC = UIHostingController(rootView: preview())
        guard let uiPreview = previewHC.view else {
            assertionFailure("Failed to create preview view")
            return DraggableUIView(preview: UIView(), dropView: UIView(), itemProvider: itemProvider)
        }
        uiPreview.backgroundColor = .clear

        let dropViewHC = UIHostingController(rootView: dropView())
        guard let uiDropView = dropViewHC.view else {
            assertionFailure("Failed to create drop view")
            return DraggableUIView(preview: uiPreview, dropView: UIView(), itemProvider: itemProvider)
        }
        uiDropView.backgroundColor = .clear

        let draggableView = DraggableUIView(
            preview: uiPreview,
            dropView: uiDropView,
            previewHostingController: previewHC,
            dropViewHostingController: dropViewHC,
            itemProvider: itemProvider,
            onDragWillBegin: onDragWillBegin,
            onDragDidLift: onDragDidLift,
            onDragWillEnd: onDragWillEnd,
            onDragDidCancel: onDragDidCancel
        )
        draggableView.dragPreviewCornerRadius = dragPreviewCornerRadius
        draggableView.dragRestoreDelay = dragRestoreDelay
        return draggableView
    }

    func updateUIView(_ uiView: DraggableUIView, context: Context) {
        uiView.dragPreviewCornerRadius = dragPreviewCornerRadius
        uiView.dragRestoreDelay = dragRestoreDelay
        uiView.update(
            preview: preview(),
            dropView: dropView(),
            itemProvider: itemProvider,
            onDragWillBegin: onDragWillBegin,
            onDragDidLift: onDragDidLift,
            onDragWillEnd: onDragWillEnd,
            onDragDidCancel: onDragDidCancel
        )
    }
}

extension DraggableView {
    final class DraggableUIView: UIView, UIDragInteractionDelegate {
        var dragPreviewCornerRadius: CGFloat = .zero
        var dragRestoreDelay: TimeInterval = 0.2
        private let previewView: UIView
        private let dropIndicatorView: UIView
        let previewHostingController: UIHostingController<Preview>?
        let dropViewHostingController: UIHostingController<DropView>?
        private var itemProvider: () -> NSItemProvider
        private var onDragWillBegin: (() -> Void)?
        private var onDragDidLift: (() -> Void)?
        private var onDragWillEnd: (() -> Void)?
        private var onDragDidCancel: (() -> Void)?
        private var hasRestored = false

        init(
            preview: UIView,
            dropView: UIView,
            previewHostingController: UIHostingController<Preview>? = nil,
            dropViewHostingController: UIHostingController<DropView>? = nil,
            itemProvider: @escaping () -> NSItemProvider,
            onDragWillBegin: (() -> Void)? = nil,
            onDragDidLift: (() -> Void)? = nil,
            onDragWillEnd: (() -> Void)? = nil,
            onDragDidCancel: (() -> Void)? = nil
        ) {
            self.previewView = preview
            self.dropIndicatorView = dropView
            self.previewHostingController = previewHostingController
            self.dropViewHostingController = dropViewHostingController
            self.itemProvider = itemProvider
            self.onDragWillBegin = onDragWillBegin
            self.onDragDidLift = onDragDidLift
            self.onDragWillEnd = onDragWillEnd
            self.onDragDidCancel = onDragDidCancel

            super.init(frame: .zero)
            backgroundColor = .clear
            isUserInteractionEnabled = true
            let dragInteraction = UIDragInteraction(delegate: self)
            previewView.addInteraction(dragInteraction)

            self.addSubview(previewView)
            self.addSubview(dropIndicatorView)
            self.dropIndicatorView.alpha = .zero
            self.previewView.translatesAutoresizingMaskIntoConstraints = false
            self.dropIndicatorView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                self.previewView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
                self.previewView.topAnchor.constraint(equalTo: self.topAnchor),
                self.previewView.trailingAnchor.constraint(equalTo: self.trailingAnchor),
                self.previewView.bottomAnchor.constraint(equalTo: self.bottomAnchor),

                self.dropIndicatorView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
                self.dropIndicatorView.topAnchor.constraint(equalTo: self.topAnchor),
                self.dropIndicatorView.trailingAnchor.constraint(equalTo: self.trailingAnchor),
                self.dropIndicatorView.bottomAnchor.constraint(equalTo: self.bottomAnchor),
            ])
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        func update(
            preview: Preview,
            dropView: DropView,
            itemProvider: @escaping () -> NSItemProvider,
            onDragWillBegin: (() -> Void)?,
            onDragDidLift: (() -> Void)?,
            onDragWillEnd: (() -> Void)?,
            onDragDidCancel: (() -> Void)?
        ) {
            previewHostingController?.rootView = preview
            dropViewHostingController?.rootView = dropView
            self.itemProvider = itemProvider
            self.onDragWillBegin = onDragWillBegin
            self.onDragDidLift = onDragDidLift
            self.onDragWillEnd = onDragWillEnd
            self.onDragDidCancel = onDragDidCancel
        }

        func dragInteraction(
            _ interaction: UIDragInteraction,
            itemsForBeginning session: UIDragSession
        ) -> [UIDragItem] {
            hasRestored = false
            onDragWillBegin?()
            let itemProvider = self.itemProvider()
            return [UIDragItem(itemProvider: itemProvider)]
        }

        func dragInteraction(
            _ interaction: UIDragInteraction,
            itemsForAddingTo session: any UIDragSession,
            withTouchAt point: CGPoint
        ) -> [UIDragItem] {
            hasRestored = false
            let itemProvider = self.itemProvider()
            return [UIDragItem(itemProvider: itemProvider)]
        }

        func dragInteraction(
            _ interaction: UIDragInteraction,
            previewForLifting item: UIDragItem,
            session: UIDragSession
        ) -> UITargetedDragPreview? {
            guard let sourceView = interaction.view else {
                return nil
            }

            let previewView = UIImageView(image: sourceView.snapshot())
            previewView.bounds = sourceView.bounds

            let parameters = UIDragPreviewParameters()
            parameters.visiblePath = UIBezierPath(
                roundedRect: previewView.bounds,
                cornerRadius: dragPreviewCornerRadius
            )

            guard let superview = sourceView.superview else {
                assertionFailure("Source view has no superview")
                return nil
            }
            let target = UIDragPreviewTarget(container: superview, center: sourceView.center)

            return UITargetedDragPreview(view: previewView, parameters: parameters, target: target)
        }

        func dragInteraction(
            _ interaction: UIDragInteraction,
            willAnimateLiftWith animator: any UIDragAnimating,
            session: any UIDragSession
        ) {
            onDragDidLift?()

            self.previewView.alpha = .zero
            self.dropIndicatorView.alpha = 1
            self.dropIndicatorView.isHidden = false

            DispatchQueue.main.asyncAfter(deadline: .now() + dragRestoreDelay) { [weak self] in
                guard let self = self else { return }

                if !self.hasRestored && self.previewView.alpha < 0.1 {
                    self.previewView.alpha = 1
                    self.dropIndicatorView.alpha = .zero
                    self.dropIndicatorView.isHidden = true
                    self.hasRestored = true
                }
            }
        }

        func dragInteraction(
            _ interaction: UIDragInteraction,
            previewForCancelling item: UIDragItem,
            withDefault defaultPreview: UITargetedDragPreview
        ) -> UITargetedDragPreview? {
            guard let view = interaction.view,
                  let superview = view.superview else {
                return defaultPreview
            }

            let target = UIDragPreviewTarget(container: superview, center: view.center)

            return UITargetedDragPreview(
                view: defaultPreview.view,
                parameters: UIDragPreviewParameters(),
                target: target
            )
        }

        func dragInteraction(
            _ interaction: UIDragInteraction,
            prefersFullSizePreviewsFor session: any UIDragSession
        ) -> Bool {
            true
        }

        func dragInteraction(
            _ interaction: UIDragInteraction,
            item: UIDragItem,
            willAnimateCancelWith animator: UIDragAnimating
        ) {
            self.dropIndicatorView.alpha = .zero
            self.dropIndicatorView.isHidden = true
            self.previewView.alpha = 1
            self.hasRestored = true

            onDragDidCancel?()
        }

        func dragInteraction(
            _ interaction: UIDragInteraction,
            session: UIDragSession,
            willEndWith operation: UIDropOperation
        ) {
            self.dropIndicatorView.alpha = .zero
            self.dropIndicatorView.isHidden = true

            self.previewView.alpha = 1
            self.hasRestored = true

            onDragWillEnd?()
        }

        func dragInteraction(
            _ interaction: UIDragInteraction,
            session: UIDragSession,
            didEndWith operation: UIDropOperation
        ) {
            if !self.hasRestored {
                self.dropIndicatorView.alpha = .zero
                self.dropIndicatorView.isHidden = true

                self.previewView.alpha = 1
                self.hasRestored = true
            }
        }

        func dragInteraction(
            _ interaction: UIDragInteraction,
            sessionIsRestrictedToDraggingApplication session: any UIDragSession
        ) -> Bool {
            true
        }
    }
}

fileprivate extension UIView {
    func snapshot() -> UIImage {
        let renderer = UIGraphicsImageRenderer(bounds: bounds)
        return renderer.image { context in
            layer.render(in: context.cgContext)
        }
    }
}
