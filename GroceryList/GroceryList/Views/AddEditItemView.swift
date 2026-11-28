import SwiftUI

struct AddEditItemView: View {
    enum Mode {
        case add
        case edit(GroceryItem)

        var title: String {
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

    @State private var name = ""
    @State private var category: GroceryCategory = .produce
    @State private var quantity = 1
    @State private var notes = ""
    @State private var isFavorite = false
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
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AppTheme.secondaryText)
                        TextField("Avocados, oat milk…", text: $name)
                            .font(.title3.weight(.semibold))
                            .textInputAutocapitalization(.words)
                    }
                } footer: {
                    if !canSave {
                        Text("Name required to save.")
                            .foregroundStyle(AppTheme.danger)
                    }
                }

                Section("Details") {
                    Picker("Category", selection: $category) {
                        ForEach(GroceryCategory.allCases) { cat in
                            Label(cat.rawValue, systemImage: cat.symbolName).tag(cat)
                        }
                    }
                    Stepper(value: $quantity, in: 1...99) {
                        HStack {
                            Text("Quantity")
                            Spacer()
                            Text("\(quantity)")
                                .font(.body.monospacedDigit().weight(.bold))
                                .foregroundStyle(AppTheme.accent)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(AppTheme.accentSoft, in: Capsule())
                        }
                    }
                    HStack(spacing: 8) {
                        Text("Quick")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AppTheme.secondaryText)
                        ForEach([1, 2, 3, 6, 12], id: \.self) { q in
                            Button {
                                quantity = q
                            } label: {
                                Text("\(q)")
                                    .font(.caption.monospacedDigit().weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(
                                        quantity == q ? AppTheme.accent : AppTheme.accentSoft,
                                        in: Capsule()
                                    )
                                    .foregroundStyle(quantity == q ? Color.white : AppTheme.accent)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Toggle(isOn: $isFavorite) {
                        Label("Favorite / frequent", systemImage: "star.fill")
                    }
                    .tint(AppTheme.accent)
                }

                Section("Notes") {
                    TextField("Brand, aisle hint, organic…", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Preview") {
                    HStack(spacing: 14) {
                        Image(systemName: category.symbolName)
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(AppTheme.categoryTint(category))
                            .frame(width: 52, height: 52)
                            .background(AppTheme.accentSoft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .rotation3DEffect(.degrees(appeared && !reduceMotion ? 8 : 0), axis: (x: 0.2, y: 1, z: 0), perspective: 0.5)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(name.isEmpty ? "New item" : name)
                                .font(.headline)
                            Text("\(category.rawValue) · Qty \(quantity)")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.canvas.ignoresSafeArea())
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                        .fontWeight(.bold)
                        .foregroundStyle(canSave ? AppTheme.accent : AppTheme.secondaryText)
                }
            }
            .onAppear {
                if case .edit(let item) = mode {
                    name = item.name
                    category = item.category
                    quantity = item.quantity
                    notes = item.notes
                    isFavorite = item.isFavorite
                } else {
                    category = store.lastCategory
                }
                withAnimation(AppTheme.listSpring) { appeared = true }
            }
        }
    }

    private func save() {
        guard canSave else { return }
        switch mode {
        case .add:
            store.addItem(name: name, category: category, quantity: quantity, notes: notes, isFavorite: isFavorite)
        case .edit(let existing):
            var updated = existing
            updated.name = name
            updated.category = category
            updated.quantity = quantity
            updated.notes = notes
            updated.isFavorite = isFavorite
            store.updateItem(updated)
        }
        dismiss()
    }
}

extension AddEditItemView.Mode: Identifiable {
    var id: String {
        switch self {
        case .add: return "add"
        case .edit(let item): return item.id.uuidString
        }
    }
}
