import UIKit
import Firebase
import Flutter
import Vision
import CoreImage
import CoreImage.CIFilterBuiltins
import UserNotifications
import flutter_local_notifications
import FirebaseMessaging

@main
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // ✅ Initialize Firebase
        FirebaseApp.configure()

        // ✅ Set the delegate for UNUserNotificationCenter
        UNUserNotificationCenter.current().delegate = self

        // ✅ Register for remote notifications
        application.registerForRemoteNotifications()

        // ✅ Setup flutter_local_notifications plugin
        FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
            GeneratedPluginRegistrant.register(with: registry)
        }

        // ✅ Setup FlutterMethodChannel for background removal
        if let controller = window?.rootViewController as? FlutterViewController {
            let channel = FlutterMethodChannel(name: "bg_removal", binaryMessenger: controller.binaryMessenger)
            channel.setMethodCallHandler { call, result in
                if call.method == "removeBackground" {
                    guard let args = call.arguments as? [String: Any],
                          let imagePath = args["imagePath"] as? String,
                          let image = UIImage(contentsOfFile: imagePath) else {
                        result(FlutterError(code: "INVALID_ARGS", message: "Missing or invalid image", details: nil))
                        return
                    }

                    if #available(iOS 17.0, *) {
                        self.removeBackground(image: image) { processed in
                            guard let finalImage = processed, let data = finalImage.pngData() else {
                                result(nil)
                                return
                            }
                            let tmpDir = NSTemporaryDirectory()
                            let outPath = tmpDir + "/output_image.png"
                            FileManager.default.createFile(atPath: outPath, contents: data, attributes: nil)
                            print("✅ Saved masked image at \(outPath)")
                            result(outPath)
                        }
                    } else {
                        result(FlutterError(code: "UNSUPPORTED_IOS", message: "Requires iOS 17+", details: nil))
                    }
                }
            }
        }

        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    // ✅ Show notifications while app is in foreground
    override func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        if #available(iOS 14.0, *) {
            completionHandler([.banner, .sound, .badge])
        } else {
            completionHandler([.alert, .sound, .badge])
        }
    }

    // ✅ Handle successful APNs registration and forward to Firebase
    override func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        print("✅ Registered for remote notifications")
        Messaging.messaging().apnsToken = deviceToken
    }

    // ✅ Handle APNs registration failure
    override func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        print("❌ Failed to register for remote notifications: \(error.localizedDescription)")
    }

    // ✅ iOS 17+ Background removal logic
    @available(iOS 17.0, *)
    func removeBackground(image: UIImage, completion: @escaping (UIImage?) -> Void) {
        guard let ciImage = CIImage(image: image) else {
            print("❌ Couldn't create CIImage")
            completion(nil)
            return
        }

        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(ciImage: ciImage, options: [:])

        DispatchQueue.global().async {
            do {
                try handler.perform([request])
                guard let result = request.results?.first else {
                    print("❌ No mask results")
                    completion(nil)
                    return
                }

                let maskPixelBuffer = try result.generateScaledMaskForImage(forInstances: result.allInstances, from: handler)
                let maskCI = CIImage(cvPixelBuffer: maskPixelBuffer)
                let filter = CIFilter.blendWithMask()
                filter.inputImage = ciImage
                filter.maskImage = maskCI
                filter.backgroundImage = CIImage.empty()

                guard let output = filter.outputImage,
                      let cgImage = CIContext().createCGImage(output, from: output.extent) else {
                    print("❌ Failed to apply mask")
                    completion(nil)
                    return
                }

                completion(UIImage(cgImage: cgImage))
            } catch {
                print("❌ Vision Error: \(error)")
                completion(nil)
            }
        }
    }
}
