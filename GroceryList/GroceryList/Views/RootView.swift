import SwiftUI

struct RootView: View {
    @Environment(GroceryStore.self) private var store
    @State private var showIndoorMap = false

    var body: some View {
        Group {
            if store.hasSeenOnboarding {
                ContentView(showFloorMap: $showIndoorMap)
            } else {
                OnboardingView()
            }
        }
        .animation(AppTheme.listSpring, value: store.hasSeenOnboarding)
        .fullScreenCover(isPresented: $showIndoorMap) {
            IndoorNavMapView()
                .environment(store)
        }
        .onAppear {
            // Present after the root hierarchy is ready (covers DEBUG screenshot launches).
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                #if DEBUG
                let args = ProcessInfo.processInfo.arguments
                let flag = UserDefaults.standard.bool(forKey: "debug_open_floor_map")
                    || args.contains("-debugOpenIndoorMap")
                if flag {
                    UserDefaults.standard.set(false, forKey: "debug_open_floor_map")
                    showIndoorMap = true
                }
                #endif
            }
        }
    }
}
