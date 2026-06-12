//
//  CameraViewModel.swift
//  SplitPay
//
//  Created by Kush Patel on 4/2/26.
//

import AVFoundation
import UIKit
import Vision

@Observable
final class CameraViewModel: NSObject, AVCapturePhotoCaptureDelegate, Previewsource {
    
    
    let captureSession = AVCaptureSession()
    private let sessionQueue =  DispatchQueue(label: "com.apple.camera.session")
    private let capturePhotoOutput = AVCapturePhotoOutput()
    private var deviceInput: AVCaptureDeviceInput?
    private let geminiAPI = GeminiAPI()
    
    
    
    var isProcessing = false
    var errorMessage: String?
    var parsedRecipets: Receipts?
    
    
    var capturedImage: UIImage?
    var OCRString: [String]?
    var runningOCR: Bool = false
    
    var navigationManager: NavigationManager?
    var receiptManager: ReceiptVerificationManager?

    
    func configureSession() {
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .photo
        let VideoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
        
        guard
            let input = try? AVCaptureDeviceInput(device: VideoDevice!),
            captureSession.canAddInput(input)
        else {
            return
        }
        
        captureSession.addInput(input)
        self.deviceInput = input
        
        guard captureSession.canAddOutput(capturePhotoOutput) else { return }
        captureSession.addOutput(capturePhotoOutput)
        capturePhotoOutput.maxPhotoQualityPrioritization = .quality
        
        captureSession.commitConfiguration()
        captureSession.startRunning()
    }
    
    func startCaptureSession() {
        
        Task {
            guard await isAuthorized else { return }
            sessionQueue.async{ self.configureSession() }
        }
    }
    
    func stopCaptureSession() {
        sessionQueue.async {
            if self.captureSession.isRunning {
                self.captureSession.stopRunning()
            }
        }
    }
    
    func takePhoto(){
        
        sessionQueue.async {
            var photoSettings = AVCapturePhotoSettings()
            
            if self.capturePhotoOutput.availablePhotoCodecTypes.contains(.jpeg) {
                photoSettings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
            }
            
            let isFlashAvailable = self.deviceInput?.device.isFlashAvailable ?? false
            photoSettings.flashMode = isFlashAvailable ? .auto : .off
            if let previewPhotoPixelFormatType = photoSettings.availablePreviewPhotoPixelFormatTypes.first {
                photoSettings.previewPhotoFormat = [kCVPixelBufferPixelFormatTypeKey as String: previewPhotoPixelFormatType]
            }
            photoSettings.photoQualityPrioritization = .quality
            
            self.capturePhotoOutput.capturePhoto(with: photoSettings, delegate: self )
        }
        
    }
    
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?){
        guard let data = photo.fileDataRepresentation() else {return}
        
        guard let image = UIImage(data: data) else { return }
        guard let rawImage = image.cgImage else {return }
        
        
        stopCaptureSession()
        
        DispatchQueue.main.async {
               self.capturedImage = image
               self.runningOCR = true
               self.OCRString = nil
           }
        sessionQueue.async {
            
            let requestHandler = VNImageRequestHandler(cgImage: rawImage)
            
            let request = VNRecognizeTextRequest(completionHandler: self.recognizeTextHandler)
            request.recognitionLevel = .accurate
            
            do {
                try requestHandler.perform([request])
            } catch {
                print("Unable to perform the requests: \(error).")
                DispatchQueue.main.async {
                    self.runningOCR = false
                }
            }
        }
        
    }
    
    func recognizeTextHandler(request: VNRequest, error: Error?)  {
        guard let observations = request.results as? [VNRecognizedTextObservation]
        else {
            DispatchQueue.main.async { self.runningOCR = false }
            return
        }
        let recognizedStrings = observations.compactMap { observation in
            return observation.topCandidates(1).first?.string
        }
        
        DispatchQueue.main.async {
            self.OCRString = recognizedStrings
            self.runningOCR = false
        }
    }
   
    func verifyImage() {
        Task {
            
            isProcessing = true
            while runningOCR {
                try? await Task.sleep(nanoseconds: 100_000_000)
            }

            let result = OCRString
            guard let result else {
                isProcessing = false
                return
            }
            await processResults(result)
        }
    }
    
    func retakeImage() {
        capturedImage = nil
        OCRString = nil
        runningOCR = false
        isProcessing = false
        errorMessage = nil

       sessionQueue.async {
           if !self.captureSession.isRunning {
               self.captureSession.startRunning()
           }
       }
   }

    
    
    func processResults(_ imageDataString: [String]) async {
        errorMessage = nil
        isProcessing = true
        do {
           
            let receiptdata = try await geminiAPI.getReceiptData(receiptString: imageDataString)
            parsedRecipets = receiptdata
            receiptManager?.loadReceipt(receiptdata)
            navigationManager?.goVerificationScreen(receipt: receiptdata)
            
        }
        catch let error as AIErrors {
            errorMessage = error.errorDescription
            navigationManager?.goHomeError(errorMessage ?? "Something went wrong")
        } catch {
            errorMessage = error.localizedDescription
            navigationManager?.goHomeError(errorMessage ?? "Something went wrong")
        }
                
        isProcessing = false
        capturedImage = nil
        
    }
    
    func connect(to previewView: PreviewView) {
        previewView.previewLayer.session = captureSession
        previewView.previewLayer.videoGravity = .resizeAspectFill
    }
}


