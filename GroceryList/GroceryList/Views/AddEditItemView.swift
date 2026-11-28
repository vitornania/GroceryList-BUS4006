// AddEditItemView.swift
// Shared Add/Edit Form with taste polish — label-above fields, accent Save, soft intro.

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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let mode: Mode

    @State private var name: String = ""
    @State private var category: GroceryCategory = .produce
    @State private var quantity: Int = 1
    @State private var appeared = false

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Item name")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.secondaryText)
                        TextField("e.g. Avocados", text: $name)
                            .textInputAutocapitalization(.words)
                            .font(.body.weight(.medium))
                            .accessibilityLabel("Item name")
                    }
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                } footer: {
                    if !canSave {
                        Text("Enter a name to enable Save.")
                            .foregroundStyle(AppTheme.danger.opacity(0.85))
                    }
                }

                Section("Details") {
                    Picker(selection: $category) {
                        ForEach(GroceryCategory.allCases) { category in
                            Label(category.rawValue, systemImage: category.symbolName)
                                .tag(category)
                        }
                    } label: {
                        Text("Category")
                    }

                    Stepper(value: $quantity, in: 1...99) {
                        HStack {
                            Text("Quantity")
                            Spacer()
                            Text("\(quantity)")
                                .font(.body.monospacedDigit().weight(.semibold))
                                .foregroundStyle(AppTheme.accent)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(AppTheme.accentSoft, in: Capsule())
                        }
                    }
                    .accessibilityLabel("Quantity")
                    .accessibilityValue("\(quantity)")
                }

                Section {
                    HStack(spacing: 12) {
                        Image(systemName: category.symbolName)
                            .font(.title2)
                            .foregroundStyle(AppTheme.categoryTint(category))
                            .frame(width: 44, height: 44)
                            .background(AppTheme.accentSoft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .rotation3DEffect(
                                .degrees(appeared && !reduceMotion ? 6 : 0),
                                axis: (x: 0.2, y: 1, z: 0),
                                perspective: 0.5
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            Text(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "New item" : name)
                                .font(.headline)
                                .foregroundStyle(AppTheme.ink)
                            Text("\(category.rawValue) · Qty \(quantity)")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Preview")
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.canvas.ignoresSafeArea())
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
                        .foregroundStyle(canSave ? AppTheme.accent : AppTheme.secondaryText)
                }
            }
            .onAppear {
                preloadIfEditing()
                withAnimation(reduceMotion ? .easeOut(duration: 0.2) : AppTheme.listSpring) {
                    appeared = true
                }
            }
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
