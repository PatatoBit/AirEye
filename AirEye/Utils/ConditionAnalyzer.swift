//
//  ConditionAnalyzer.swift
//  AirEye
//
//  Created by Patato on 9/1/26.
//

import AVFoundation
import Combine
import CoreML
import SwiftUI
import UIKit
import Vision

// 1. Define the possible guidance states
enum GuidanceState {
  case ideal
  case lookUp  // Not enough sky
  case tooBlurry  // Camera moving too fast
  case obstructed  // Center of view is blocked (optional refined logic)

  var message: String {
    switch self {
    case .ideal: return "Perfect Conditions"
    case .lookUp: return "Point camera at the sky"
    case .tooBlurry: return "Hold steady"
    case .obstructed: return "Find a wider view"
    }
  }

  var icon: String {
    switch self {
    case .ideal: return "checkmark.circle.fill"
    case .lookUp: return "arrow.up.circle.fill"
    case .tooBlurry: return "hand.raised.fill"
    case .obstructed: return "rectangle.dashed"
    }
  }

  var color: Color {
    switch self {
    case .ideal: return .green
    case .lookUp: return .orange
    case .tooBlurry: return .red
    case .obstructed: return .yellow
    }
  }
}

// 2. The Analyzer Class
class ConditionAnalyzer: ObservableObject {
  @Published var state: GuidanceState = .lookUp
  @Published var confidenceScore: Double = 0.0  // 0.0 to 1.0
  @Published var skyRatio: Double = 0.0

  // Load a lightweight segmentation model (e.g. DeepLabV3Int8LUT.mlmodel from Apple)
  // You can download this from Apple's CoreML model gallery
  private var skyRequest: VNCoreMLRequest?

  init() {
    setupVision()
  }

  private func setupVision() {
    guard let modelURL = Bundle.main.url(forResource: "DeepLabV3", withExtension: "mlmodelc") else {
      print("❌ Model file NOT FOUND in bundle!")
      return
    }

    do {
      let model = try MLModel(contentsOf: modelURL)
      let visionModel = try VNCoreMLModel(for: model)
      skyRequest = VNCoreMLRequest(model: visionModel) { [weak self] request, error in
        if let error = error {
          print("❌ Vision request failed: \(error)")
          return
        }
        self?.processSegmentation(request: request)
      }
      skyRequest?.imageCropAndScaleOption = .scaleFill
      print("✅ DeepLabV3 model loaded successfully")
    } catch {
      print("❌ Model loading failed: \(error)")
    }
  }

  // Called by CameraManager on every ~10th frame
  func analyze(pixelBuffer: CVPixelBuffer) {
    // A. Check Blur (Laplacian Variance - simplified via Vision FeaturePrint or simple edge detection)
    // For speed, we will assume stability is handled, or implement a simple lightweight check here.

    // B. Check Sky (Segmentation)
    if let request = skyRequest {
      let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up)
      try? handler.perform([request])
    } else {
      // Fallback: Simple heuristic (check top 30% of image for brightness/blue)
      runFallbackHeuristic(pixelBuffer)
    }
  }

  private func processSegmentation(request: VNRequest) {
    guard let observations = request.results as? [VNCoreMLFeatureValueObservation],
      let multiArray = observations.first?.featureValue.multiArrayValue
    else {
      print("❌ No segmentation results")
      return
    }

    // Calculate ratio using updated logic (Class 0 for Background/Sky)
    let (skyRatio, dominantClass) = calculateSkyRatio(from: multiArray)

    print("Model output shape: \(multiArray.shape)")
    print("Dominant Class: \(dominantClass), Sky Ratio: \(skyRatio)")

    DispatchQueue.main.async {
      self.updateState(skyRatio: skyRatio)
    }
  }

  // Heuristic if no model is present: Check if top region is bright/blue
  private func runFallbackHeuristic(_ buffer: CVPixelBuffer) {
    // Implement simple color analysis here
    // For now, let's simulate a result
    let simulatedSkyRatio = 0.6
    DispatchQueue.main.async {
      self.updateState(skyRatio: simulatedSkyRatio)
    }
  }

  private func updateState(skyRatio: Double) {
    // Calculate Confidence based on Sky Amount
    // If 60% of screen is sky -> 100% confidence
    // If 10% of screen is sky -> 20% confidence
    self.skyRatio = skyRatio

    let normalizedScore = min(skyRatio / 0.6, 1.0)  // Cap at 1.0
    self.confidenceScore = normalizedScore

    if normalizedScore > 0.8 {
      self.state = .ideal
    } else if normalizedScore < 0.3 {
      self.state = .lookUp
    } else {
      self.state = .obstructed
    }
  }

  private func calculateSkyRatio(from array: MLMultiArray) -> (Double, Int) {
    let count = array.count
    var targetPixels = 0
    var classCounts = [Int: Int]()

    // Standard DeepLabV3 is usually Int32.
    // If using the standard Apple model (Pascal VOC), classes are:
    // 0=Background, 1=Aeroplane, ... 11=DiningTable.
    // There is NO 'Sky' class. We use 'Background' (0) as a proxy for Sky/Open Space.

    if array.dataType == .int32 {
      let ptr = array.dataPointer.bindMemory(to: Int32.self, capacity: count)
      for i in 0..<count {
        let classId = Int(ptr[i])
        classCounts[classId, default: 0] += 1

        if classId == 0 {  // Background ~ Sky
          targetPixels += 1
        }
      }
    } else {
      // Fallback for non-Int32 models (slower)
      // Using a simple loop over the total count if the layout allows
      // Note: Accessing by index requires [Int] as index, even for 1-D arrays
      for i in 0..<count {
        let classId = array[[NSNumber(value: i)]].intValue
        classCounts[classId, default: 0] += 1
        if classId == 0 {
          targetPixels += 1
        }
      }
    }

    let totalPixels = Double(count)
    let ratio = totalPixels > 0 ? Double(targetPixels) / totalPixels : 0.0
    let dominantClass = classCounts.max(by: { $0.value < $1.value })?.key ?? -1

    return (ratio, dominantClass)
  }

}
