// AddEditItemView.swift
// Shared Add/Edit Form. AI-assisted form layout; human added edit preload + Save validation.

import SwiftUI

struct AddEditItemView: View {
    enum Mode {
        case add
        case edit(GroceryItem)

        var navigationTitle: String {
            switch self {
            case .add: return "Add Item"
            case .edit: return "Edit Item"
            }
        }
    }

    @Environment(GroceryStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let mode: Mode

    @State private var name: String = ""
    @State private var category: GroceryCategory = .produce
    @State private var quantity: Int = 1

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Item name", text: $name)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled(false)
                        .accessibilityLabel("Item name")

                    Picker("Category", selection: $category) {
                        ForEach(GroceryCategory.allCases) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }

                    Stepper(value: $quantity, in: 1...99) {
                        Text("Quantity: \(quantity)")
                    }
                    .accessibilityLabel("Quantity")
                    .accessibilityValue("\(quantity)")
                }
            }
            .navigationTitle(mode.navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                        .fontWeight(.semibold)
                }
            }
            .onAppear(perform: preloadIfEditing)
        }
    }

    private func preloadIfEditing() {
        if case .edit(let item) = mode {
            name = item.name
            category = item.category
            quantity = item.quantity
        }
    }

    private func save() {
        guard canSave else { return }
        switch mode {
        case .add:
            store.addItem(name: name, category: category, quantity: quantity)
        case .edit(let existing):
            var updated = existing
            updated.name = name
            updated.category = category
            updated.quantity = quantity
            store.updateItem(updated)
        }
        dismiss()
    }
}
