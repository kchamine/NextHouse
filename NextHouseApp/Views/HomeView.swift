import SwiftUI

struct HomeView: View {
    @State private var showARView = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [.blue.opacity(0.8), .blue.opacity(0.95)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 40) {
                    Spacer()

                    // App Icon/Logo
                    VStack(spacing: 16) {
                        Image(systemName: "house.circle.fill")
                            .font(.system(size: 100))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)

                        Text("NextHouse")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }

                    // Description
                    VStack(spacing: 12) {
                        Text("Discover Properties Around You")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white.opacity(0.95))

                        Text("Point your camera to see nearby properties with real-time information")
                            .font(.body)
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }

                    Spacer()

                    // Features
                    VStack(spacing: 20) {
                        FeatureRow(icon: "camera.fill", title: "AR Camera View", description: "See properties in augmented reality")
                        FeatureRow(icon: "location.fill", title: "GPS Tracking", description: "Find properties near your location")
                        FeatureRow(icon: "info.circle.fill", title: "Property Details", description: "View pricing, size, and more")
                    }
                    .padding(.horizontal, 30)

                    Spacer()

                    // Start Button
                    Button(action: {
                        showARView = true
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "camera.viewfinder")
                                .font(.title2)
                            Text("Start AR View")
                                .font(.title3)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(.white)
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 50)
                }
            }
            .navigationDestination(isPresented: $showARView) {
                ARCameraView()
                    .navigationBarBackButtonHidden(true)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button(action: {
                                showARView = false
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "chevron.left")
                                    Text("Home")
                                }
                                .foregroundColor(.white)
                            }
                        }
                    }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 50, height: 50)
                .background(.white.opacity(0.2))
                .cornerRadius(12)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)

                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }

            Spacer()
        }
    }
}

#Preview {
    HomeView()
}
