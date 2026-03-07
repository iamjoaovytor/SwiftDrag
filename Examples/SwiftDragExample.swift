// SwiftDragExample.swift
//
// Copy this file into your project to test SwiftDrag.
// Make sure to add the SwiftDrag package dependency first.

import SwiftUI
import SwiftDrag

// MARK: - Models

struct Todo: SwiftDragItem {
    let id: UUID
    var title: String
    var isDraggable: Bool = true
}

struct TodoSection: SwiftDragSection {
    let id: UUID
    var title: String
    var items: [Todo]
}

// MARK: - Flat List Demo

struct FlatListDemo: View {
    @State private var todos: [Todo] = [
        Todo(id: UUID(), title: "Comprar leite"),
        Todo(id: UUID(), title: "Estudar Swift"),
        Todo(id: UUID(), title: "Fazer exercicio"),
        Todo(id: UUID(), title: "Ler um livro"),
        Todo(id: UUID(), title: "Item fixo", isDraggable: false),
    ]

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                SwiftDragView(items: $todos) { todo in
                    HStack {
                        if todo.isDraggable {
                            Image(systemName: "line.3.horizontal")
                                .foregroundStyle(.tertiary)
                        } else {
                            Image(systemName: "lock.fill")
                                .foregroundStyle(.orange)
                        }
                        Text(todo.title)
                            .fontWeight(.medium)
                        Spacer()
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                } dropView: { _ in
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.accentColor.opacity(0.15))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                                .foregroundStyle(Color.accentColor)
                        )
                        .frame(height: 50)
                } dropCompleted: {
                    print("Flat list reordered")
                }
                .environment(\.dragPreviewCornerRadius, 10)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Flat List")
    }
}

// MARK: - Sectioned List Demo

struct SectionedListDemo: View {
    @State private var sections: [TodoSection] = [
        TodoSection(id: UUID(), title: "To Do", items: [
            Todo(id: UUID(), title: "Create login screen"),
            Todo(id: UUID(), title: "Setup CI/CD"),
            Todo(id: UUID(), title: "Write tests"),
        ]),
        TodoSection(id: UUID(), title: "In Progress", items: [
            Todo(id: UUID(), title: "Implement drag & drop"),
        ]),
        TodoSection(id: UUID(), title: "Done", items: [
            Todo(id: UUID(), title: "Project setup"),
            Todo(id: UUID(), title: "Define architecture"),
        ]),
    ]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                SwiftDragSectionedView(sections: $sections) { section in
                    HStack {
                        Text(section.title)
                            .font(.headline)
                        Spacer()
                        Text("\(section.items.count)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(.tertiary.opacity(0.3))
                            .clipShape(Capsule())
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                } card: { todo in
                    HStack {
                        Image(systemName: "line.3.horizontal")
                            .foregroundStyle(.tertiary)
                        Text(todo.title)
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .padding(.horizontal)
                    .padding(.bottom, 6)
                } dropView: { _ in
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.accentColor.opacity(0.15))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                                .foregroundStyle(Color.accentColor)
                        )
                        .frame(height: 40)
                        .padding(.horizontal)
                        .padding(.bottom, 6)
                } dropCompleted: {
                    print("Sections reordered")
                }
                .environment(\.dragPreviewCornerRadius, 8)
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Sectioned List")
    }
}

// MARK: - Root View

struct SwiftDragExampleView: View {
    var body: some View {
        TabView {
            NavigationStack {
                FlatListDemo()
            }
            .tabItem {
                Label("Flat List", systemImage: "list.bullet")
            }

            NavigationStack {
                SectionedListDemo()
            }
            .tabItem {
                Label("Sections", systemImage: "square.grid.2x2")
            }
        }
    }
}

#Preview {
    SwiftDragExampleView()
}
