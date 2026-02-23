import AVFoundation
import Combine

class CameraService: ObservableObject {
    @Published var authorizationStatus: AVAuthorizationStatus

    init() {
        self.authorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
    }

    func requestPermissions() async {
        let status = await AVCaptureDevice.requestAccess(for: .video)
        await MainActor.run {
            self.authorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
        }
    }

    func checkPermissions() -> Bool {
        return authorizationStatus == .authorized
    }
}
