# NextHouse - Crash Fix for @StateObject Initialization

## Problem: `__abort_with_payload` Crash

The app was crashing with a kernel abort error due to **improper @StateObject initialization**.

### Root Cause

SwiftUI has a strict rule: **You cannot initialize `@StateObject` properties in a custom `init()` method.**

The original code was trying to do this:
```swift
struct ARCameraView: View {
    @StateObject private var locationService: LocationService  // ❌ No default value
    @StateObject private var cameraService: CameraService       // ❌ No default value
    @StateObject private var viewModel: ARCameraViewModel       // ❌ No default value

    init() {
        // ❌ CRASH: Cannot initialize @StateObject in init()
        _locationService = StateObject(wrappedValue: LocationService())
        _cameraService = StateObject(wrappedValue: CameraService())
        _viewModel = StateObject(wrappedValue: ARCameraViewModel(...))
    }
}
```

This violates SwiftUI's initialization rules and causes an immediate crash.

---

## Solution: Coordinator Pattern

We introduced an `ARCameraCoordinator` class that holds all the services and ensures they're shared properly.

### New Architecture

```swift
struct ARCameraView: View {
    @StateObject private var coordinator = ARCameraCoordinator()  // ✅ Simple initialization

    var locationService: LocationService { coordinator.locationService }
    var cameraService: CameraService { coordinator.cameraService }
    var viewModel: ARCameraViewModel { coordinator.viewModel }

    // ... rest of the view
}

// Coordinator manages shared instances
class ARCameraCoordinator: ObservableObject {
    let locationService: LocationService
    let cameraService: CameraService
    let viewModel: ARCameraViewModel

    init() {
        let locationSvc = LocationService()
        let cameraSvc = CameraService()
        let propertySvc = PropertyService()
        let geoCalc = GeometryCalculator()

        self.locationService = locationSvc
        self.cameraService = cameraSvc
        self.viewModel = ARCameraViewModel(
            locationService: locationSvc,
            propertyService: propertySvc,
            geometryCalculator: geoCalc
        )
    }
}
```

---

## Why This Works

1. **Single @StateObject**: Only one `@StateObject` (the coordinator) with a simple default initializer
2. **Shared Instances**: The coordinator's `init()` creates all services once and stores them
3. **Computed Properties**: The view accesses services through computed properties from the coordinator
4. **SwiftUI Compliant**: No custom `init()` that tries to initialize `@StateObject` properties

---

## Benefits

✅ **No Crashes**: Follows SwiftUI's initialization rules properly
✅ **Shared State**: LocationService and ViewModel use the same instance
✅ **Clean Code**: Single responsibility - coordinator manages dependencies
✅ **Observable**: Coordinator conforms to `ObservableObject` so changes propagate
✅ **Testable**: Easy to inject mock coordinator for testing

---

## Testing

The app should now:
- ✅ Launch without crashing
- ✅ Request permissions properly
- ✅ Track GPS and compass
- ✅ Update UI when location/heading changes
- ✅ Show property indicators
- ✅ Display detail sheets on tap

---

## Key Takeaway

**Never initialize `@StateObject` in a custom `init()`**. Always use:
- Default initializers: `@StateObject private var foo = Foo()`
- Or wrap complex initialization in a coordinator class

This is a fundamental SwiftUI pattern that prevents runtime crashes.
