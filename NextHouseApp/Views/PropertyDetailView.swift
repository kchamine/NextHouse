import SwiftUI

struct PropertyDetailView: View {
    let property: Property
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Address
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Address")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)

                        Text(property.address)
                            .font(.title3)
                            .fontWeight(.semibold)
                    }

                    Divider()

                    // Price
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Estimated Value")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)

                        Text(property.formattedValue)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }

                    Divider()

                    // Property Details
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Property Details")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)

                        HStack(spacing: 24) {
                            DetailItem(
                                icon: "bed.double.fill",
                                value: "\(property.bedrooms)",
                                label: "Bedrooms"
                            )

                            DetailItem(
                                icon: "shower.fill",
                                value: String(format: "%.1f", property.bathrooms),
                                label: "Bathrooms"
                            )

                            DetailItem(
                                icon: "square.fill",
                                value: "\(property.squareFootage)",
                                label: "Sq Ft"
                            )
                        }
                    }

                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Property Info")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct DetailItem: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)

            Text(value)
                .font(.headline)
                .fontWeight(.semibold)

            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
