import Foundation
import CoreLocation

struct MockData {
    // San Francisco test location properties
    // Using coordinates around the Marina District for testing
    static let properties: [Property] = [
        Property(
            id: UUID(),
            address: "2301 Lombard St, San Francisco, CA",
            coordinate: CLLocationCoordinate2D(latitude: 37.8010, longitude: -122.4382),
            estimatedValue: 2_450_000,
            bedrooms: 3,
            bathrooms: 2.5,
            squareFootage: 2100
        ),
        Property(
            id: UUID(),
            address: "3245 Scott St, San Francisco, CA",
            coordinate: CLLocationCoordinate2D(latitude: 37.8020, longitude: -122.4395),
            estimatedValue: 1_875_000,
            bedrooms: 2,
            bathrooms: 2,
            squareFootage: 1650
        ),
        Property(
            id: UUID(),
            address: "2150 Beach St, San Francisco, CA",
            coordinate: CLLocationCoordinate2D(latitude: 37.8068, longitude: -122.4350),
            estimatedValue: 3_200_000,
            bedrooms: 4,
            bathrooms: 3,
            squareFootage: 2800
        ),
        Property(
            id: UUID(),
            address: "1950 Jefferson St, San Francisco, CA",
            coordinate: CLLocationCoordinate2D(latitude: 37.8080, longitude: -122.4310),
            estimatedValue: 1_650_000,
            bedrooms: 2,
            bathrooms: 1.5,
            squareFootage: 1400
        ),
        Property(
            id: UUID(),
            address: "2875 Divisadero St, San Francisco, CA",
            coordinate: CLLocationCoordinate2D(latitude: 37.7995, longitude: -122.4405),
            estimatedValue: 2_100_000,
            bedrooms: 3,
            bathrooms: 2,
            squareFootage: 1900
        ),
        Property(
            id: UUID(),
            address: "3401 Fillmore St, San Francisco, CA",
            coordinate: CLLocationCoordinate2D(latitude: 37.8030, longitude: -122.4365),
            estimatedValue: 2_750_000,
            bedrooms: 4,
            bathrooms: 2.5,
            squareFootage: 2400
        ),
        Property(
            id: UUID(),
            address: "2650 Marina Blvd, San Francisco, CA",
            coordinate: CLLocationCoordinate2D(latitude: 37.8050, longitude: -122.4420),
            estimatedValue: 4_500_000,
            bedrooms: 5,
            bathrooms: 4,
            squareFootage: 3500
        ),
        Property(
            id: UUID(),
            address: "1845 Union St, San Francisco, CA",
            coordinate: CLLocationCoordinate2D(latitude: 37.7985, longitude: -122.4290),
            estimatedValue: 1_450_000,
            bedrooms: 2,
            bathrooms: 1,
            squareFootage: 1200
        )
    ]

    // Helper function to generate test properties around any coordinate
    // Uses deterministic "random" values based on location so properties stay in same place
    static func generatePropertiesAround(_ center: CLLocationCoordinate2D, count: Int = 8) -> [Property] {
        var properties: [Property] = []
        let addressTemplates = ["Main St", "Oak Ave", "Pine St", "Maple Dr", "Cedar Ln", "Elm St", "Park Ave", "Lake Dr"]

        // Create deterministic offsets based on index (same every time for same location)
        let predefinedOffsets: [(lat: Double, lon: Double)] = [
            (0.003, 0.002),   // North-East
            (-0.002, 0.004),  // South-East
            (0.004, -0.001),  // North-West
            (-0.003, -0.003), // South-West
            (0.001, 0.004),   // East
            (-0.004, 0.001),  // South
            (0.002, -0.004),  // North-West
            (0.004, 0.003)    // North-East
        ]

        let predefinedValues: [Double] = [2_100_000, 1_450_000, 3_200_000, 1_850_000, 2_650_000, 1_200_000, 3_800_000, 2_300_000]
        let predefinedBeds = [3, 2, 4, 2, 3, 2, 4, 3]
        let predefinedBaths = [2.0, 1.5, 3.0, 2.0, 2.5, 1.0, 3.5, 2.5]
        let predefinedSqft = [2000, 1300, 2800, 1600, 2200, 1100, 3200, 2100]

        for i in 0..<count {
            let offset = predefinedOffsets[i % predefinedOffsets.count]

            properties.append(Property(
                id: UUID(),
                address: "\((i + 1) * 100) \(addressTemplates[i % addressTemplates.count])",
                coordinate: CLLocationCoordinate2D(
                    latitude: center.latitude + offset.lat,
                    longitude: center.longitude + offset.lon
                ),
                estimatedValue: predefinedValues[i % predefinedValues.count],
                bedrooms: predefinedBeds[i % predefinedBeds.count],
                bathrooms: predefinedBaths[i % predefinedBaths.count],
                squareFootage: predefinedSqft[i % predefinedSqft.count]
            ))
        }

        return properties
    }
}
