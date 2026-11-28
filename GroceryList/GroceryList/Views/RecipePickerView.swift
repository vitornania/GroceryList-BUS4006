import SwiftUI

struct RecipePickerView: View {
    @Environment(GroceryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var addedId: String?

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()
                ScrollView {
                    LazyVStack(spacing: 14) {
                        Text("Tap a recipe to pour its ingredients into \(store.activeList.name). Duplicates you already have outstanding are skipped.")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 4)

                        ForEach(RecipeCatalog.all) { recipe in
                            Button {
                                store.addRecipe(recipe)
                                withAnimation(AppTheme.listSpring) { addedId = recipe.id }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                                    dismiss()
                                }
                            } label: {
                                recipeCard(recipe)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Recipes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func recipeCard(_ recipe: Recipe) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: recipe.symbolName)
                .font(.title2.weight(.semibold))
                .foregroundStyle(AppTheme.accent)
                .frame(width: 52, height: 52)
                .background(AppTheme.accentSoft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(recipe.title)
                        .font(.headline)
                        .foregroundStyle(AppTheme.ink)
                    Spacer()
                    if addedId == recipe.id {
                        Label("Added", systemImage: "checkmark.circle.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AppTheme.accent)
                    }
                }
                Text(recipe.blurb)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                Text(recipe.ingredients.map(\.name).joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(2)
            }
        }
        .padding(16)
        .background { PremiumCardBackground() }
        .scaleEffect(addedId == recipe.id ? 0.98 : 1)
    }
}
