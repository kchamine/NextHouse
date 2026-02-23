import SwiftUI

struct PropertyIndicator: View {
    let position: PropertyPosition

    var body: some View {
        VStack(spacing: 4) {
            // Arrow pointing down to property
            Image(systemName: "arrowtriangle.down.fill")
                .font(.system(size: 20))
                .foregroundColor(.blue)
                .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)

            // Distance label
            Text(position.formattedDistance)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.ultraThinMaterial)
                .cornerRadius(8)
                .shadow(color: .black.opacity(0.2), radius: 3, x: 0, y: 2)

            // Price label
            Text(position.property.formattedValue)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(.ultraThinMaterial)
                .cornerRadius(6)
                .shadow(color: .black.opacity(0.2), radius: 3, x: 0, y: 2)
        }
        .scaleEffect(scaleForDistance(position.distance))
    }

    // Scale indicator based on distance - closer properties appear larger
    private func scaleForDistance(_ distance: Double) -> CGFloat {
        // Properties closer than 50m: scale 1.2
        // Properties at 200m: scale 1.0
        // Properties further than 500m: scale 0.7
        let minScale: CGFloat = 0.7
        let maxScale: CGFloat = 1.2
        let referenceDistance: Double = 200.0

        if distance <= 50 {
            return maxScale
        } else if distance >= 500 {
            return minScale
        } else {
            // Linear interpolation
            let factor = CGFloat(distance / referenceDistance)
            return max(minScale, min(maxScale, maxScale / factor))
        }
    }
}
