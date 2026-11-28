# Executable

`GroceryList.app` is a **Release** build for the **iOS Simulator** (universal arm64 + x86_64).

## How it was produced

```bash
xcodebuild -project GroceryList/GroceryList.xcodeproj \
  -scheme GroceryList \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.2' \
  -configuration Release \
  build
```

Then copy Products/`GroceryList.app` here.

## How to open / demo

Preferred: open `GroceryList/GroceryList.xcodeproj` in Xcode → Run (⌘R).

Optional: install this `.app` onto a booted Simulator with `xcrun simctl install booted Executable/GroceryList.app`.

Bundle ID: `com.humber.bus4006.GroceryList`
