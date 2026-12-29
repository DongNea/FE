import Flutter
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // 영수증 글자 인식. 애플 Vision 을 써서 API 키가 필요 없고 사진이 기기 밖으로 나가지 않는다.
    let channel = FlutterMethodChannel(
      name: "dongne/ocr",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "recognize", let path = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      ReceiptOCR.recognize(path: path, result: result)
    }
  }
}

enum ReceiptOCR {
  static func recognize(path: String, result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      func finish(_ value: Any?) {
        DispatchQueue.main.async { result(value) }
      }
      guard let image = UIImage(contentsOfFile: path), let cgImage = image.cgImage else {
        finish(FlutterError(code: "image", message: "사진을 열지 못했어요", details: nil))
        return
      }
      // 한글 인식은 iOS 16 부터 된다.
      guard #available(iOS 16.0, *) else {
        finish(FlutterError(code: "version", message: "iOS 16 이상이 필요해요", details: nil))
        return
      }
      let request = VNRecognizeTextRequest()
      request.recognitionLevel = .accurate
      request.recognitionLanguages = ["ko-KR", "en-US"]
      request.usesLanguageCorrection = true
      let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation(of: image), options: [:])
      do {
        try handler.perform([request])
      } catch {
        finish(FlutterError(code: "vision", message: "글자를 읽지 못했어요", details: nil))
        return
      }
      finish(rows(request.results ?? []))
    }
  }

  /// 영수증은 '합계'와 금액이 떨어져 있어서, 같은 높이의 글자를 한 줄로 합친다.
  private static func rows(_ observations: [VNRecognizedTextObservation]) -> [String] {
    var rows: [(y: CGFloat, height: CGFloat, parts: [(x: CGFloat, text: String)])] = []
    for item in observations.sorted(by: { $0.boundingBox.midY > $1.boundingBox.midY }) {
      guard let text = item.topCandidates(1).first?.string else { continue }
      let box = item.boundingBox
      if let last = rows.last, abs(last.y - box.midY) < min(last.height, box.height) * 0.6 {
        rows[rows.count - 1].parts.append((box.minX, text))
      } else {
        rows.append((box.midY, box.height, [(box.minX, text)]))
      }
    }
    return rows.map { row in row.parts.sorted { $0.x < $1.x }.map { $0.text }.joined(separator: " ") }
  }

  private static func orientation(of image: UIImage) -> CGImagePropertyOrientation {
    switch image.imageOrientation {
    case .up: return .up
    case .down: return .down
    case .left: return .left
    case .right: return .right
    case .upMirrored: return .upMirrored
    case .downMirrored: return .downMirrored
    case .leftMirrored: return .leftMirrored
    case .rightMirrored: return .rightMirrored
    @unknown default: return .up
    }
  }
}
