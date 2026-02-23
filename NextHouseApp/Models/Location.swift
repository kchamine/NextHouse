import CoreLocation

struct UserLocation {
    let coordinate: CLLocationCoordinate2D
    let heading: Double // Compass direction in degrees (0-360, 0 = north)
}

struct PropertyPosition: Identifiable {
    let id: UUID
    let property: Property
    let distance: Double // Distance in meters
    let bearing: Double // Degrees from north (0-360)
    let relativeBearing: Double // Degrees relative to user's heading (-180 to +180)
    let elevationAngle: Double // Vertical angle in degrees (negative = below, positive = above)
    let isVisible: Bool // Within camera field of view

    init(property: Property, distance: Double, bearing: Double, relativeBearing: Double, elevationAngle: Double, isVisible: Bool) {
        self.id = property.id
        self.property = property
        self.distance = distance
        self.bearing = bearing
        self.relativeBearing = relativeBearing
        self.elevationAngle = elevationAngle
        self.isVisible = isVisible
    }

    var formattedDistance: String {
        if distance < 1000 {
            return "\(Int(distance))m"
        } else {
            return String(format: "%.1fkm", distance / 1000)
        }
    }
}
