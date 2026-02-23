# NextHouse

An iOS AR app that uses GPS, compass, and device motion to display nearby real estate properties in an augmented reality camera overlay.

## Features

- **AR Camera View**: Real-time camera feed with property overlays
- **GPS-Based Property Discovery**: Automatically shows properties within 90° field of view
- **Motion-Responsive**: Property indicators move naturally with device rotation and tilt
- **Distance-Based Positioning**: Properties positioned based on actual GPS distance
- **Property Details**: Tap properties to view address, price, beds/baths, and square footage
- **Deterministic Positioning**: Properties stay in consistent GPS locations across app restarts

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Physical iPhone device (simulator doesn't support compass/motion sensors)

## Permissions Required

- **Camera**: For AR camera preview
- **Location (When In Use)**: For GPS positioning
- **Motion**: For device pitch/tilt tracking

## Architecture

### MVVM Pattern
- **Models**: `Property`, `PropertyPosition`, `Location`
- **ViewModels**: `ARCameraViewModel`
- **Views**: `HomeView`, `ARCameraView`, `PropertyOverlay`, `PropertyIndicator`, `PropertyDetailView`
- **Services**: `LocationService`, `CameraService`, `PropertyService`
- **Utilities**: `GeometryCalculator`

### Key Technologies
- **SwiftUI**: Modern declarative UI framework
- **CoreLocation**: GPS and compass heading
- **CoreMotion**: Device pitch/tilt for Y-axis positioning
- **AVFoundation**: Camera preview
- **Combine**: Reactive data flow

## How It Works

1. **Location Tracking**: Uses CLLocationManager for GPS coordinates and magnetic heading
2. **Motion Tracking**: Uses CMMotionManager for device pitch (tilt angle)
3. **Geometry Calculations**:
   - Haversine formula for distance between coordinates
   - Bearing calculation for compass direction to each property
   - Relative bearing (property direction - user heading) for X-axis positioning
4. **AR Overlay Rendering**:
   - X-axis: Maps relative bearing (-45° to +45°) to screen width
   - Y-axis: Combines distance-based base position with pitch offset
   - Properties within 90° horizontal FOV are shown
5. **Interactive Details**: Tap any property to see full details in a modal sheet

## Project Structure

```
NextHouse/
├── NextHouseApp/
│   ├── NextHouseApp.swift          # App entry point
│   ├── Models/
│   │   ├── Property.swift          # Property data model
│   │   ├── Location.swift          # Location & PropertyPosition models
│   │   └── MockData.swift          # Test data generation
│   ├── Views/
│   │   ├── HomeView.swift          # Landing screen
│   │   ├── ARCameraView.swift      # Main AR view
│   │   ├── CameraPreview.swift     # AVFoundation camera bridge
│   │   ├── PropertyOverlay.swift   # AR positioning logic
│   │   ├── PropertyIndicator.swift # Individual property UI
│   │   └── PropertyDetailView.swift# Property detail sheet
│   ├── ViewModels/
│   │   └── ARCameraViewModel.swift # Business logic coordinator
│   ├── Services/
│   │   ├── LocationService.swift   # GPS + Compass + Motion
│   │   ├── CameraService.swift     # Camera permissions
│   │   └── PropertyService.swift   # Property data provider
│   ├── Utilities/
│   │   └── GeometryCalculator.swift# Distance/bearing calculations
│   └── Info.plist
└── README.md
```

## Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/kchamine/NextHouse.git
   cd NextHouse
   ```

2. Open `NextHouse.xcodeproj` in Xcode

3. Select your development team in Signing & Capabilities

4. Build and run on a physical device (required for compass/motion sensors)

## Future Enhancements

- Real estate API integration (replace mock data)
- ML-based building recognition using Vision framework
- List view and map view
- Property filtering (price, beds/baths, etc.)
- Favorites and sharing
- Property photos and details
- Search by address

## Current State

This is an MVP with mock/generated property data. The architecture is designed to easily integrate:
- Real estate APIs (change `PropertyService.fetchNearbyProperties()`)
- ML building detection (add `VisionService` to match buildings to properties)

## License

MIT

## Author

Kian Chamine
