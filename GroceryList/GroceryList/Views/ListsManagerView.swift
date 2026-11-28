import SwiftUI

struct ListsManagerView: View {
    @Environment(GroceryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var newName = ""
    @State private var renameId: UUID?
    @State private var renameText = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(store.lists) { list in
                        Button {
                            store.selectList(list.id)
                            dismiss()
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(list.name)
                                        .font(.headline)
                                        .foregroundStyle(AppTheme.ink)
                                    Text("\(list.outstandingCount) outstanding · \(list.items.count) total")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                                Spacer()
                                if list.id == store.activeListId {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(AppTheme.accent)
                                }
                            }
                        }
                        .swipeActions {
                            Button("Rename") {
                                renameId = list.id
                                renameText = list.name
                            }
                            .tint(AppTheme.accent)
                            if store.lists.count > 1 {
                                Button("Delete", role: .destructive) {
                                    store.deleteList(id: list.id)
                                }
                            }
                        }
                    }
                }

                Section("New list") {
                    HStack {
                        TextField("Costco, Party, Weekly…", text: $newName)
                        Button("Add") {
                            store.addList(named: newName)
                            newName = ""
                        }
                        .disabled(newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .fontWeight(.bold)
                        .foregroundStyle(AppTheme.accent)
                    }
                }
            }
            .navigationTitle("Your lists")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Rename list", isPresented: Binding(
                get: { renameId != nil },
                set: { if !$0 { renameId = nil } }
            )) {
                TextField("Name", text: $renameText)
                Button("Save") {
                    if let id = renameId {
                        store.renameList(id: id, to: renameText)
                    }
                    renameId = nil
                }
                Button("Cancel", role: .cancel) { renameId = nil }
            }
        }
    }
}
