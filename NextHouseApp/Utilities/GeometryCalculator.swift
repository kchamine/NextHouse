import CoreLocation
import Foundation

struct GeometryCalculator {

    // Calculate distance between two coordinates in meters
    func distance(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let fromLocation = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let toLocation = CLLocation(latitude: to.latitude, longitude: to.longitude)
        return fromLocation.distance(from: toLocation)
    }

    // Calculate bearing from one coordinate to another (0-360 degrees, 0 = north)
    func bearing(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let lat1 = from.latitude.degreesToRadians
        let lon1 = from.longitude.degreesToRadians
        let lat2 = to.latitude.degreesToRadians
        let lon2 = to.longitude.degreesToRadians

        let dLon = lon2 - lon1

        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)

        let radiansBearing = atan2(y, x)
        let degreesBearing = radiansBearing.radiansToDegrees

        // Normalize to 0-360
        return (degreesBearing + 360).truncatingRemainder(dividingBy: 360)
    }

    // Calculate relative bearing (property direction relative to user's heading)
    // Returns value between -180 and +180 degrees
    func relativeBearing(propertyBearing: Double, userHeading: Double) -> Double {
        var relative = propertyBearing - userHeading

        // Normalize to -180 to +180
        if relative > 180 {
            relative -= 360
        } else if relative < -180 {
            relative += 360
        }

        return relative
    }

    // Check if property is within camera's field of view
    // Using 90° to make it easier to discover properties
    func isInCameraView(relativeBearing: Double, cameraFOV: Double = 90) -> Bool {
        return abs(relativeBearing) <= cameraFOV / 2
    }

    // Calculate elevation angle to a property
    // Assumes properties are at ground level (same altitude as user)
    // Returns angle in degrees (0 = straight ahead, negative = below horizon, positive = above)
    func elevationAngle(distance: Double, heightDifference: Double = 0) -> Double {
        // For ground-level properties, assume they're roughly at eye level
        // This gives a slight downward angle for far properties due to Earth curvature effect
        if distance < 50 {
            return 0 // Very close properties are at eye level
        }

        // Simple elevation calculation: arctan(height / distance)
        // For now, assume minimal height difference (buildings at similar elevation)
        let angleRadians = atan2(heightDifference, distance)
        return angleRadians.radiansToDegrees
    }

    // Calculate all properties for a PropertyPosition
    func calculatePropertyPosition(
        property: Property,
        userLocation: CLLocationCoordinate2D,
        userHeading: Double
    ) -> PropertyPosition {
        let dist = distance(from: userLocation, to: property.coordinate)
        let bear = bearing(from: userLocation, to: property.coordinate)
        let relBear = relativeBearing(propertyBearing: bear, userHeading: userHeading)
        let elev = elevationAngle(distance: dist)
        let visible = isInCameraView(relativeBearing: relBear)

        return PropertyPosition(
            property: property,
            distance: dist,
            bearing: bear,
            relativeBearing: relBear,
            elevationAngle: elev,
            isVisible: visible
        )
    }
}

// Helper extensions for degree/radian conversion
extension Double {
    var degreesToRadians: Double { self * .pi / 180 }
    var radiansToDegrees: Double { self * 180 / .pi }
}
