import SwiftUI
import AVFoundation

struct CameraPreview: UIViewRepresentable {

    class CameraView: UIView {
        var captureSession: AVCaptureSession?

        override class var layerClass: AnyClass {
            AVCaptureVideoPreviewLayer.self
        }

        var videoPreviewLayer: AVCaptureVideoPreviewLayer {
            return layer as! AVCaptureVideoPreviewLayer
        }

        func setupCamera() {
            let captureSession = AVCaptureSession()
            captureSession.sessionPreset = .high

            guard let backCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let input = try? AVCaptureDeviceInput(device: backCamera) else {
                print("Unable to access back camera")
                return
            }

            if captureSession.canAddInput(input) {
                captureSession.addInput(input)
            }

            videoPreviewLayer.session = captureSession
            videoPreviewLayer.videoGravity = .resizeAspectFill

            self.captureSession = captureSession

            DispatchQueue.global(qos: .userInitiated).async {
                captureSession.startRunning()
            }
        }

        func stopCamera() {
            captureSession?.stopRunning()
        }
    }

    func makeUIView(context: Context) -> CameraView {
        let view = CameraView()
        view.setupCamera()
        return view
    }

    func updateUIView(_ uiView: CameraView, context: Context) {
        // No updates needed for MVP
    }

    static func dismantleUIView(_ uiView: CameraView, coordinator: ()) {
        uiView.stopCamera()
    }
}
