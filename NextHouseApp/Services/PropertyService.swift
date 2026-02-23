import CoreLocation

class PropertyService {

    // MVP: Returns mock data
    // Future: Replace with async API call
    func fetchNearbyProperties(around coordinate: CLLocationCoordinate2D, radius: Double = 1000) -> [Property] {
        // For MVP, return all mock properties
        // In production, would filter by radius and make API call
        return MockData.properties
    }

    // Alternative: Generate random properties around user location for testing
    func fetchGeneratedProperties(around coordinate: CLLocationCoordinate2D, count: Int = 8) -> [Property] {
        return MockData.generatePropertiesAround(coordinate, count: count)
    }
}
