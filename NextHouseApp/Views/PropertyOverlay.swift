import SwiftUI

struct PropertyOverlay: View {
    let propertyPositions: [PropertyPosition]
    let devicePitch: Double? // Device tilt in degrees
    let onTap: (Property) -> Void

    // Camera field of view
    private let cameraFOV: Double = 90.0 // Horizontal FOV (wider to show edge properties)
    private let verticalFOV: Double = 45.0 // Vertical FOV (approximate for iPhone camera)

    var body: some View {
        GeometryReader { geometry in
            ForEach(propertyPositions.filter(\.isVisible)) { position in
                PropertyIndicator(position: position)
                    .position(
                        x: calculateXPosition(position, geometry),
                        y: calculateYPosition(position, geometry)
                    )
                    .onTapGesture {
                        onTap(position.property)
                    }
            }
        }
    }

    // Map relative bearing to horizontal screen position
    private func calculateXPosition(_ position: PropertyPosition, _ geometry: GeometryProxy) -> CGFloat {
        let screenWidth = geometry.size.width
        let halfFOV = cameraFOV / 2.0

        // relativeBearing ranges from -45° to +45° (within 90° FOV)
        // Map to 0 to screenWidth
        // -45° → 0, 0° → center, +45° → screenWidth
        let normalizedBearing = (position.relativeBearing + halfFOV) / cameraFOV
        let clampedBearing = max(0.0, min(1.0, normalizedBearing))
        return CGFloat(clampedBearing) * screenWidth
    }

    // Map device pitch and property distance to vertical screen position
    private func calculateYPosition(_ position: PropertyPosition, _ geometry: GeometryProxy) -> CGFloat {
        let screenHeight = geometry.size.height

        // If pitch is not available yet, use distance-based positioning
        guard let rawPitch = devicePitch else {
            // Closer properties lower, farther properties higher (toward horizon)
            let distanceFactor = min(position.distance / 600.0, 1.0)
            return screenHeight * (0.7 - CGFloat(distanceFactor) * 0.4) // Range: 0.3 to 0.7
        }

        // CoreMotion pitch in portrait mode:
        // 0° = looking straight up (sky)
        // 90° = looking straight ahead (horizon)
        // 180° or -180° = looking straight down (ground)

        // Base Y position from distance (closer = lower, farther = higher/horizon)
        let distanceFactor = min(position.distance / 600.0, 1.0)
        let baseY = 0.6 - (distanceFactor * 0.4) // Range: 0.2 (far) to 0.6 (close)

        // Calculate pitch offset based on how far from horizontal (90°) we are
        // Normalize pitch to handle wrap-around at ±180°
        var normalizedPitch = rawPitch

        // Handle wrap-around: if pitch is near ±180°, it's looking down
        // We want the continuous range: 0° (up) -> 90° (forward) -> 180° (down)
        if normalizedPitch < 0 {
            normalizedPitch += 360.0 // Convert -180° to 180°, -90° to 270°, etc.
        }

        // Now normalize around 90° (horizontal looking forward)
        // 0°-180° becomes -90° to +90° offset from horizon
        let pitchFromHorizon = normalizedPitch - 90.0

        // Clamp to reasonable viewing range (±60° from horizon)
        let clampedPitchOffset = max(-60.0, min(60.0, pitchFromHorizon))

        let pitchOffset = clampedPitchOffset / 200.0 // ±60° → ±0.3 shift

        let yFactor = baseY + pitchOffset
        let clampedY = max(0.1, min(0.9, yFactor)) // Keep within visible bounds

        return screenHeight * CGFloat(clampedY)
    }
}
