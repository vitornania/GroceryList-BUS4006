import SwiftUI

/// Google-Maps-style indoor navigation: zoom/pan floor, blue route, walking puck, turn-by-turn.
struct IndoorNavMapView: View {
    @Environment(GroceryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var scale: CGFloat = 1
    @State private var walkerProgress: CGFloat = 0
    @State private var isNavigating = false
    @State private var showOutdoorMap = false

    private let mapW: CGFloat = 1000
    private let mapH: CGFloat = 1400

    private var route: [IndoorNode] {
        IndoorMapGraph.route(for: store.items)
    }

    private var steps: [IndoorStep] {
        IndoorMapGraph.steps(along: route)
    }

    private var nextDestination: IndoorNode? {
        route.first(where: { node in
            guard let category = node.category else { return false }
            return store.items.contains { !$0.isCompleted && $0.category == category }
        })
    }

    private var totalMeters: Int {
        steps.reduce(0) { $0 + $1.distanceMeters }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color(red: 0.91, green: 0.92, blue: 0.93).ignoresSafeArea()

                ScrollView([.horizontal, .vertical], showsIndicators: false) {
                    ZStack(alignment: .topLeading) {
                        floorLayer
                            .frame(width: mapW, height: mapH)

                        corridorLayer
                            .frame(width: mapW, height: mapH)

                        routeLayer
                            .frame(width: mapW, height: mapH)

                        pinsLayer
                            .frame(width: mapW, height: mapH)

                        walkerLayer
                            .frame(width: mapW, height: mapH)
                    }
                    .scaleEffect(scale, anchor: .center)
                    .frame(width: mapW * scale, height: mapH * scale)
                    .padding(40)
                }
                .simultaneousGesture(
                    MagnificationGesture()
                        .onChanged { value in
                            scale = min(2.2, max(0.55, value))
                        }
                )

                VStack(spacing: 0) {
                    topBar
                    Spacer(minLength: 0)
                    bottomSheet
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showOutdoorMap) {
                MarketMapView()
            }
            .onAppear {
                walkerProgress = 0
            }
        }
    }

    // MARK: - Layers

    private var floorLayer: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 48, style: .continuous)
                .fill(Color(red: 0.97, green: 0.98, blue: 0.98))
                .overlay(
                    RoundedRectangle(cornerRadius: 48, style: .continuous)
                        .stroke(Color(red: 0.85, green: 0.86, blue: 0.87), lineWidth: 6)
                )

            ForEach(Array(IndoorMapGraph.shelves.enumerated()), id: \.offset) { _, shelf in
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(red: 0.87, green: 0.89, blue: 0.91))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color(red: 0.77, green: 0.79, blue: 0.82), lineWidth: 2)
                    )
                    .frame(width: shelf.width, height: shelf.height)
                    .position(x: shelf.midX, y: shelf.midY)
            }
        }
    }

    private var corridorLayer: some View {
        ZStack {
            ForEach(Array(IndoorMapGraph.edges.enumerated()), id: \.offset) { _, edge in
                if let a = IndoorMapGraph.nodeById[edge.a],
                   let b = IndoorMapGraph.nodeById[edge.b] {
                    Path { path in
                        path.move(to: a.point)
                        path.addLine(to: b.point)
                    }
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 36, lineCap: .round))

                    Path { path in
                        path.move(to: a.point)
                        path.addLine(to: b.point)
                    }
                    .stroke(
                        Color(red: 0.91, green: 0.92, blue: 0.93),
                        style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [10, 10])
                    )
                }
            }

            ForEach(IndoorMapGraph.layoutNodes) { node in
                if let label = node.label {
                    Text(label)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Color(red: 0.24, green: 0.25, blue: 0.26))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.white.opacity(0.95), in: Capsule())
                        .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                        .position(
                            x: node.point.x,
                            y: node.point.y + (node.category == nil ? 36 : -42)
                        )
                }
            }
        }
    }

    private var routeLayer: some View {
        Group {
            if route.count >= 2 {
                ZStack {
                    Path { path in
                        path.move(to: route[0].point)
                        for node in route.dropFirst() {
                            path.addLine(to: node.point)
                        }
                    }
                    .stroke(
                        Color(red: 0.10, green: 0.45, blue: 0.91).opacity(0.22),
                        style: StrokeStyle(lineWidth: 26, lineCap: .round, lineJoin: .round)
                    )

                    Path { path in
                        path.move(to: route[0].point)
                        for node in route.dropFirst() {
                            path.addLine(to: node.point)
                        }
                    }
                    .stroke(
                        Color(red: 0.10, green: 0.45, blue: 0.91),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round, lineJoin: .round)
                    )
                }
            }
        }
    }

    private var pinsLayer: some View {
        ZStack {
            ForEach(IndoorMapGraph.layoutNodes) { node in
                if let category = node.category {
                    let count = store.items.filter { !$0.isCompleted && $0.category == category }.count
                    if count > 0 {
                        pinView(
                            count: count,
                            emphasized: nextDestination?.id == node.id
                        )
                        .position(x: node.point.x, y: node.point.y)
                    }
                }
            }
        }
    }

    private func pinView(count: Int, emphasized: Bool) -> some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(emphasized ? Color(red: 0.92, green: 0.26, blue: 0.21) : Color(red: 0.10, green: 0.45, blue: 0.91))
                    .frame(width: emphasized ? 44 : 36, height: emphasized ? 44 : 36)
                Text("\(count)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
            }
            Triangle()
                .fill(emphasized ? Color(red: 0.92, green: 0.26, blue: 0.21) : Color(red: 0.10, green: 0.45, blue: 0.91))
                .frame(width: 16, height: 12)
                .offset(y: -3)
        }
        .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
    }

    private var walkerLayer: some View {
        Group {
            if let point = pointAlongRoute(progress: walkerProgress) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.10, green: 0.45, blue: 0.91).opacity(0.18))
                        .frame(width: 56, height: 56)
                    Circle()
                        .fill(.white)
                        .frame(width: 30, height: 30)
                    Circle()
                        .fill(Color(red: 0.10, green: 0.45, blue: 0.91))
                        .frame(width: 20, height: 20)
                }
                .position(x: point.x, y: point.y)
            }
        }
    }

    // MARK: - Chrome

    private var topBar: some View {
        HStack(spacing: 10) {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.bold))
                    .foregroundStyle(Color(red: 0.24, green: 0.25, blue: 0.26))
                    .frame(width: 42, height: 42)
                    .background(.white, in: Circle())
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close indoor map")

            HStack(spacing: 8) {
                Image(systemName: "building.2.fill")
                    .foregroundStyle(Color(red: 0.10, green: 0.45, blue: 0.91))
                Text(store.preferredMarket?.name ?? "Inside the store")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(red: 0.13, green: 0.13, blue: 0.14))
                    .lineLimit(1)
                Spacer(minLength: 0)
                Text("Indoor")
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(red: 0.91, green: 0.94, blue: 1.0), in: Capsule())
                    .foregroundStyle(Color(red: 0.10, green: 0.45, blue: 0.91))
            }
            .padding(.horizontal, 14)
            .frame(height: 42)
            .background(.white, in: Capsule())
            .shadow(color: .black.opacity(0.12), radius: 8, y: 3)

            Button { showOutdoorMap = true } label: {
                Image(systemName: "map")
                    .font(.body.weight(.bold))
                    .foregroundStyle(Color(red: 0.24, green: 0.25, blue: 0.26))
                    .frame(width: 42, height: 42)
                    .background(.white, in: Circle())
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Outdoor directions to a market")
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var bottomSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            Capsule()
                .fill(Color(red: 0.85, green: 0.86, blue: 0.87))
                .frame(width: 40, height: 4)
                .frame(maxWidth: .infinity)

            if let next = nextDestination, let category = next.category {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                        .font(.title2)
                        .foregroundStyle(Color(red: 0.10, green: 0.45, blue: 0.91))
                        .frame(width: 44, height: 44)
                        .background(Color(red: 0.91, green: 0.94, blue: 1.0), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Navigate to \(next.label ?? category.rawValue)")
                            .font(.headline)
                            .foregroundStyle(Color(red: 0.13, green: 0.13, blue: 0.14))
                        Text(steps.first?.instruction ?? "Follow the blue path through the store")
                            .font(.subheadline)
                            .foregroundStyle(Color(red: 0.37, green: 0.39, blue: 0.41))
                        Text("\(store.items.filter { !$0.isCompleted && $0.category == category }.count) items here · \(totalMeters) m")
                            .font(.caption)
                            .foregroundStyle(Color(red: 0.50, green: 0.53, blue: 0.55))
                    }
                    Spacer(minLength: 0)
                }

                ForEach(store.items.filter { !$0.isCompleted && $0.category == category }.prefix(3)) { item in
                    Button {
                        store.toggleCompletion(id: item.id)
                    } label: {
                        HStack {
                            Image(systemName: "circle")
                                .foregroundStyle(Color(red: 0.10, green: 0.45, blue: 0.91))
                            Text(item.name)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color(red: 0.13, green: 0.13, blue: 0.14))
                            Spacer()
                            if item.quantity > 1 {
                                Text("×\(item.quantity)")
                                    .font(.caption.monospacedDigit().weight(.bold))
                                    .foregroundStyle(Color(red: 0.37, green: 0.39, blue: 0.41))
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }

                HStack(spacing: 10) {
                    Button(action: startNavigation) {
                        Label(isNavigating ? "Navigating…" : "Start", systemImage: "location.fill")
                            .font(.headline.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(red: 0.10, green: 0.45, blue: 0.91), in: Capsule())
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isNavigating ? "Navigation in progress" : "Start indoor navigation")
                    .accessibilityHint("Animates the blue walker along the corridor route")

                    Button {
                        for item in store.items where !item.isCompleted && item.category == category {
                            store.toggleCompletion(id: item.id)
                        }
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.headline.weight(.bold))
                            .frame(width: 48, height: 48)
                            .background(Color(red: 0.90, green: 0.96, blue: 0.91), in: Circle())
                            .foregroundStyle(Color(red: 0.09, green: 0.50, blue: 0.22))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Mark all items in this aisle complete")
                }
            } else {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.title)
                        .foregroundStyle(Color(red: 0.09, green: 0.50, blue: 0.22))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Route complete")
                            .font(.headline)
                        Text("Every aisle on this list is clear. Head to checkout.")
                            .font(.subheadline)
                            .foregroundStyle(Color(red: 0.37, green: 0.39, blue: 0.41))
                    }
                }
            }

            if !steps.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(steps.prefix(6)) { step in
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Step \(step.index)")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(Color(red: 0.10, green: 0.45, blue: 0.91))
                                Text(step.instruction)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Color(red: 0.13, green: 0.13, blue: 0.14))
                                    .lineLimit(2)
                                Text("\(step.distanceMeters) m")
                                    .font(.caption2)
                                    .foregroundStyle(Color(red: 0.50, green: 0.53, blue: 0.55))
                            }
                            .padding(12)
                            .frame(width: 150, alignment: .leading)
                            .background(Color(red: 0.97, green: 0.98, blue: 0.98), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                }
            }
        }
        .padding(16)
        .padding(.bottom, 8)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.white)
                .shadow(color: .black.opacity(0.16), radius: 20, y: -2)
        )
    }

    // MARK: - Nav helpers

    private func startNavigation() {
        isNavigating = true
        walkerProgress = 0
        guard !reduceMotion else {
            walkerProgress = 1
            return
        }
        withAnimation(.easeInOut(duration: Double(max(5, totalMeters / 10)))) {
            walkerProgress = 1
        }
    }

    private func pointAlongRoute(progress: CGFloat) -> CGPoint? {
        let points = route.map(\.point)
        guard points.count >= 2 else { return points.first }
        var lengths: [CGFloat] = [0]
        var total: CGFloat = 0
        for i in 1..<points.count {
            let d = hypot(points[i].x - points[i - 1].x, points[i].y - points[i - 1].y)
            total += d
            lengths.append(total)
        }
        guard total > 0 else { return points.first }
        let target = min(max(progress, 0), 1) * total
        for i in 1..<lengths.count {
            if target <= lengths[i] {
                let segStart = lengths[i - 1]
                let segLen = max(lengths[i] - segStart, 0.0001)
                let t = (target - segStart) / segLen
                let a = points[i - 1]
                let b = points[i]
                return CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
            }
        }
        return points.last
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}
