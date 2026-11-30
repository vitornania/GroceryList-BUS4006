import SwiftUI
import UIKit

struct GroceryItemRow: View {
    let item: GroceryItem
    var index: Int = 0
    var tripMode: Bool = false
    var onToggle: () -> Void
    var onEdit: () -> Void
    var onDelete: () -> Void
    var onFavorite: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var flip: Double = 0
    @State private var press = false
    @State private var appeared = false
    @State private var offsetX: CGFloat = 0
    @State private var tilt: Double = 0

    var body: some View {
        ZStack {
            // Swipe-right complete lane
            HStack {
                Label(item.isCompleted ? "Undo" : "Got it", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.leading, 22)
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppTheme.accent.opacity(offsetX > 20 ? 0.95 : 0))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous))
            .opacity(offsetX > 12 ? 1 : 0)

            // Swipe-left actions
            HStack(spacing: 10) {
                Spacer()
                actionPill("star.fill", AppTheme.accent, onFavorite)
                actionPill("pencil", Color(hex: 0x0EA5E9), onEdit)
                actionPill("trash.fill", AppTheme.danger, onDelete)
            }
            .padding(.trailing, 8)
            .opacity(offsetX < -20 ? 1 : 0)

            rowContent
                .offset(x: offsetX)
                .rotation3DEffect(
                    .degrees(reduceMotion ? 0 : tilt),
                    axis: (x: 0.15, y: 1, z: 0.05),
                    perspective: 0.65
                )
                .gesture(swipeGesture)
        }
        .offset(y: appeared ? 0 : 20)
        .opacity(appeared ? (item.isCompleted && tripMode ? 0.45 : 1) : 0)
        .rotation3DEffect(.degrees(appeared ? 0 : 14), axis: (x: 1, y: 0.2, z: 0), perspective: 0.5)
        .scaleEffect(press ? 0.975 : (tripMode ? 1.02 : 1))
        .onAppear {
            let delay = reduceMotion ? 0 : Double(min(index, 10)) * 0.045
            withAnimation(AppTheme.listSpring.delay(delay)) { appeared = true }
        }
    }

    private var rowContent: some View {
        HStack(spacing: tripMode ? 16 : 14) {
            checkControl
                .frame(width: tripMode ? 40 : 30, height: tripMode ? 40 : 30)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    ZStack(alignment: .leading) {
                        Text(item.name)
                            .font(tripMode ? .title3.weight(.bold) : .body.weight(.semibold))
                            .foregroundStyle(item.isCompleted ? AppTheme.secondaryText : AppTheme.ink)
                        GeometryReader { geo in
                            Rectangle()
                                .fill(AppTheme.secondaryText.opacity(0.5))
                                .frame(width: item.isCompleted ? geo.size.width : 0, height: 1.5)
                                .position(x: (item.isCompleted ? geo.size.width : 0) / 2, y: geo.size.height / 2)
                        }
                        .allowsHitTesting(false)
                    }
                    .frame(height: tripMode ? 28 : 22)

                    if item.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(Color(hex: 0xF59E0B))
                    }
                }

                HStack(spacing: 8) {
                    Label(item.category.rawValue, systemImage: item.category.symbolName)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.categoryTint(item.category))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(AppTheme.categoryTint(item.category).opacity(0.12), in: Capsule())

                    if item.quantity > 1 {
                        Text("×\(item.quantity)")
                            .font(.caption.monospacedDigit().weight(.bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(AppTheme.secondaryText.opacity(0.1), in: Capsule())
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }

                if !item.notes.isEmpty {
                    Text(item.notes)
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, tripMode ? 18 : 14)
        .background { PremiumCardBackground(material: false) }
        .onTapGesture { flipThenToggle() }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in press = true }
                .onEnded { _ in press = false }
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(rowAccessibilityLabel)
        .accessibilityValue(item.isCompleted ? "Completed" : "Outstanding")
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Double tap to toggle. Swipe right to complete, left for favorite, edit, or delete.")
    }

    private var rowAccessibilityLabel: String {
        var parts = [item.name, item.category.rawValue]
        if item.quantity > 1 { parts.append("quantity \(item.quantity)") }
        if item.isFavorite { parts.append("favorite") }
        if !item.notes.isEmpty { parts.append("note \(item.notes)") }
        if tripMode { parts.append("trip mode") }
        return parts.joined(separator: ", ")
    }

    private var checkControl: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(item.isCompleted ? AppTheme.accent : AppTheme.elevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .strokeBorder(item.isCompleted ? AppTheme.accent : AppTheme.secondaryText.opacity(0.25), lineWidth: 1.5)
                )
                .shadow(color: item.isCompleted ? AppTheme.accent.opacity(0.4) : .clear, radius: 10, y: 3)
            Image(systemName: "checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .opacity(item.isCompleted ? 1 : 0)
                .scaleEffect(item.isCompleted ? 1 : 0.4)
        }
        .rotation3DEffect(.degrees(flip), axis: (x: 0, y: 1, z: 0), perspective: 0.75)
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 24)
            .onChanged { value in
                offsetX = max(min(value.translation.width, 120), -132)
                if !reduceMotion {
                    tilt = Double(offsetX / 18)
                }
            }
            .onEnded { value in
                if value.translation.width > 80 {
                    withAnimation(AppTheme.listSpring) {
                        offsetX = 0
                        tilt = 0
                    }
                    flipThenToggle()
                } else if value.translation.width < -70 {
                    withAnimation(AppTheme.listSpring) {
                        offsetX = -132
                        tilt = -4
                    }
                } else {
                    withAnimation(AppTheme.listSpring) {
                        offsetX = 0
                        tilt = 0
                    }
                }
            }
    }

    private func actionPill(_ symbol: String, _ color: Color, _ action: @escaping () -> Void) -> some View {
        let a11yName: String = {
            switch symbol {
            case "star.fill": return "Favorite"
            case "pencil": return "Edit"
            case "trash.fill": return "Delete"
            default: return "Action"
            }
        }()
        return Button {
            withAnimation(AppTheme.listSpring) {
                offsetX = 0
                tilt = 0
            }
            action()
        } label: {
            Image(systemName: symbol)
                .font(.body.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(color, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(a11yName)
    }

    private func flipThenToggle() {
        if reduceMotion {
            onToggle()
            return
        }
        withAnimation(AppTheme.flipSpring) { flip = 95 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            onToggle()
            flip = -95
            withAnimation(AppTheme.flipSpring) { flip = 0 }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }
}
