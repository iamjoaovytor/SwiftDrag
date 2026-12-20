//
//  DraggableViewUpdateTests.swift
//  SwiftDragTests
//

import SwiftUI
import Testing
import UIKit
@testable import SwiftDrag

private struct TaggedContent: View, Equatable {
    let label: String
    var body: some View { Text(label) }
}

@Suite("DraggableView hosted rootView updates")
@MainActor
struct DraggableViewUpdateTests {

    @Test("update refreshes preview and dropView hosting controllers")
    func updateRefreshesHostedRootViews() {
        let previewHC = UIHostingController(rootView: TaggedContent(label: "initial-preview"))
        let dropHC = UIHostingController(rootView: TaggedContent(label: "initial-drop"))

        let uiView = DraggableView<TaggedContent, TaggedContent>.DraggableUIView(
            preview: previewHC.view,
            dropView: dropHC.view,
            previewHostingController: previewHC,
            dropViewHostingController: dropHC,
            itemProvider: { NSItemProvider(object: "v1" as NSString) }
        )

        #expect(uiView.previewHostingController?.rootView == TaggedContent(label: "initial-preview"))
        #expect(uiView.dropViewHostingController?.rootView == TaggedContent(label: "initial-drop"))

        uiView.update(
            preview: TaggedContent(label: "updated-preview"),
            dropView: TaggedContent(label: "updated-drop"),
            itemProvider: { NSItemProvider(object: "v2" as NSString) },
            onDragWillBegin: nil,
            onDragDidLift: nil,
            onDragWillEnd: nil,
            onDragDidCancel: nil
        )

        #expect(uiView.previewHostingController?.rootView == TaggedContent(label: "updated-preview"))
        #expect(uiView.dropViewHostingController?.rootView == TaggedContent(label: "updated-drop"))
    }
}
