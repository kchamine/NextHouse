import Foundation
import CoreLocation

struct Property: Identifiable, Equatable {
    let id: UUID
    let address: String
    let coordinate: CLLocationCoordinate2D
    let estimatedValue: Double
    let bedrooms: Int
    let bathrooms: Double
    let squareFootage: Int

    // Equatable conformance
    static func == (lhs: Property, rhs: Property) -> Bool {
        lhs.id == rhs.id
    }

    var formattedValue: String {
        if estimatedValue >= 1_000_000 {
            return String(format: "$%.1fM", estimatedValue / 1_000_000)
        } else {
            return String(format: "$%.0fK", estimatedValue / 1_000)
        }
    }

    var formattedSquareFootage: String {
        return "\(squareFootage) sqft"
    }

    var formattedBedBath: String {
        return "\(bedrooms) bed • \(bathrooms) bath"
    }
}
