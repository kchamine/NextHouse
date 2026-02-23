import CoreLocation
import Combine
import SwiftUI

class ARCameraViewModel: ObservableObject {
    @Published var propertyPositions: [PropertyPosition] = []
    @Published var selectedProperty: Property?

    private let locationService: LocationService
    private let propertyService: PropertyService
    private let geometryCalculator: GeometryCalculator

    private var cancellables = Set<AnyCancellable>()
    private var properties: [Property] = []

    init(
        locationService: LocationService,
        propertyService: PropertyService,
        geometryCalculator: GeometryCalculator
    ) {
        self.locationService = locationService
        self.propertyService = propertyService
        self.geometryCalculator = geometryCalculator

        setupSubscriptions()
    }

    private func setupSubscriptions() {
        print("🔄 Setting up Combine subscriptions...")

        // Combine only location and heading (pitch is optional and passed separately)
        Publishers.CombineLatest(
            locationService.$userLocation,
            locationService.$heading
        )
        .debounce(for: .milliseconds(100), scheduler: DispatchQueue.main)
        .sink { [weak self] location, heading in
            guard let self = self else { return }
            print("📡 Combine fired - Location: \(location != nil), Heading: \(heading != nil)")
            self.updatePropertyPositions(userLocation: location, userHeading: heading, userPitch: self.locationService.pitch)
        }
        .store(in: &cancellables)

        print("✅ Subscriptions ready")
    }

    func startTracking() {
        locationService.requestPermissions()
        locationService.startUpdating()

        // Properties will be loaded when location updates in updatePropertyPositions
    }

    func stopTracking() {
        locationService.stopUpdating()
    }

    func selectProperty(_ property: Property) {
        selectedProperty = property
    }

    private func updatePropertyPositions(userLocation: CLLocationCoordinate2D?, userHeading: Double?, userPitch: Double?) {
        guard let userLocation = userLocation, let userHeading = userHeading else {
            propertyPositions = []
            return
        }

        // Load properties around user's current location if not already loaded
        if properties.isEmpty {
            // Generate test properties around your current location
            properties = propertyService.fetchGeneratedProperties(around: userLocation, count: 8)
            print("🏠 Generated \(properties.count) properties around location: \(userLocation.latitude), \(userLocation.longitude)")
            for (i, prop) in properties.enumerated() {
                print("   Property \(i): \(prop.address) at (\(prop.coordinate.latitude), \(prop.coordinate.longitude))")
            }
        }

        // Calculate positions for all properties
        let allPositions = properties.map { property in
            geometryCalculator.calculatePropertyPosition(
                property: property,
                userLocation: userLocation,
                userHeading: userHeading
            )
        }

        print("\n🧭 Heading: \(userHeading)°")
        print("📍 Checking \(allPositions.count) properties:")
        for (i, pos) in allPositions.enumerated() {
            print("   [\(i)] bearing: \(String(format: "%.1f", pos.bearing))°, relative: \(String(format: "%.1f", pos.relativeBearing))°, visible: \(pos.isVisible), distance: \(Int(pos.distance))m")
        }

        propertyPositions = allPositions
            .filter { $0.isVisible } // Only show properties in camera FOV
            .sorted { $0.distance < $1.distance } // Sort by distance (closest first)

        print("✅ VISIBLE PROPERTIES: \(propertyPositions.count)\n")
    }
}
