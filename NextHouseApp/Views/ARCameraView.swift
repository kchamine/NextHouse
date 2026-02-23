import SwiftUI
import CoreLocation
import Combine

struct ARCameraView: View {
    @StateObject private var services = Services()

    private var locationService: LocationService { services.locationService }
    private var cameraService: CameraService { services.cameraService }
    private var viewModel: ARCameraViewModel { services.viewModel }

    var body: some View {
        ZStack {
            // Background: Camera feed
            if cameraService.checkPermissions() {
                CameraPreview()
                    .ignoresSafeArea()
            } else {
                Color.black
                    .ignoresSafeArea()
            }

            // AR Overlay: Property indicators
            PropertyOverlay(
                propertyPositions: viewModel.propertyPositions,
                devicePitch: locationService.pitch,
                onTap: viewModel.selectProperty
            )
            .ignoresSafeArea()

            // Permission prompts
            if !permissionsGranted {
                PermissionPromptView(
                    locationService: locationService,
                    cameraService: cameraService
                )
            }

            // Debug info (optional, can remove for production)
            VStack {
                Spacer()
                debugInfoView
                    .padding()
            }
        }
        .sheet(item: $services.viewModel.selectedProperty) { property in
            PropertyDetailView(property: property)
        }
        .onAppear {
            Task {
                await cameraService.requestPermissions()
            }
            viewModel.startTracking()
        }
        .onDisappear {
            viewModel.stopTracking()
        }
    }

    private var permissionsGranted: Bool {
        cameraService.checkPermissions() &&
        (locationService.authorizationStatus == .authorizedWhenInUse ||
         locationService.authorizationStatus == .authorizedAlways)
    }

    private var debugInfoView: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let location = locationService.userLocation {
                Text("Lat: \(location.latitude, specifier: "%.4f"), Lon: \(location.longitude, specifier: "%.4f")")
            }
            if let heading = locationService.heading {
                Text("Heading: \(heading, specifier: "%.1f")°")
            }
            if let pitch = locationService.pitch {
                Text("Pitch: \(pitch, specifier: "%.1f")°")
            } else {
                Text("Pitch: waiting...")
            }
            Text("Properties visible: \(viewModel.propertyPositions.count)")
        }
        .font(.caption2)
        .padding(8)
        .background(.ultraThinMaterial)
        .cornerRadius(8)
    }
}

// Simple container for shared service instances
class Services: ObservableObject {
    @Published var locationService: LocationService
    @Published var cameraService: CameraService
    @Published var viewModel: ARCameraViewModel

    private var cancellables = Set<AnyCancellable>()

    init() {
        let locationSvc = LocationService()
        let cameraSvc = CameraService()

        self.locationService = locationSvc
        self.cameraService = cameraSvc
        self.viewModel = ARCameraViewModel(
            locationService: locationSvc,
            propertyService: PropertyService(),
            geometryCalculator: GeometryCalculator()
        )

        // Forward changes from nested ObservableObjects to trigger view updates
        locationSvc.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
        .store(in: &cancellables)

        cameraSvc.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
        .store(in: &cancellables)

        viewModel.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
        .store(in: &cancellables)
    }
}

struct PermissionPromptView: View {
    @ObservedObject var locationService: LocationService
    @ObservedObject var cameraService: CameraService

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "location.viewfinder")
                .font(.system(size: 60))
                .foregroundColor(.blue)

            VStack(spacing: 12) {
                Text("Welcome to NextHouse")
                    .font(.title)
                    .fontWeight(.bold)

                Text("To show you nearby properties, we need access to your camera and location.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
            }

            Button(action: {
                locationService.requestPermissions()
                Task {
                    await cameraService.requestPermissions()
                }
            }) {
                Text("Enable Permissions")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .padding(32)
        .background(Color(uiColor: .systemBackground))
        .cornerRadius(20)
        .shadow(radius: 20)
        .padding(40)
    }
}
