//
//  ScanView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/1/26.
//

import SwiftUI
import AVFoundation


struct CameraView: UIViewRepresentable {
    
    private let source: Previewsource
    
    init(source: Previewsource){
        self.source = source
    }
    
    func makeUIView(context: Context) -> PreviewView {
        let preview = PreviewView()
        source.connect(to: preview)
        return preview
    }
    
    func updateUIView(_ uiView: PreviewView, context: Context) {}
    
}


struct ScanView: View {
    
//    @Environment(\.dismiss) private var dismiss
    @State private var camera: CameraViewModel = CameraViewModel()
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(ReceiptVerificationManager.self) private var receiptManager
    
    var body: some View {
        ZStack{
            CameraView(source: camera)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
            
            if let captured = camera.capturedImage {
                Image(uiImage: captured)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
           
            VStack {
                Spacer()
                if camera.capturedImage != nil{
                    ImageVerificationView(camera: camera)
                } else {
                    Button {
                        camera.takePhoto()
                    } label: {
                        Circle()
                            .fill(ConstantValues.primaryColor)
                            .frame(width: 70, height: 70)
                            .overlay(
                                Circle()
                                    .stroke(.white.opacity(0.4), lineWidth: 4)
                            )
                    }
                    .padding(.bottom, 30)
                    .disabled(camera.isProcessing)
                }
            }
            
            if camera.isProcessing {
               ProgressView("Processing receipt")
                   .padding()
                   .background(.ultraThinMaterial)
                   .cornerRadius(12)
           }
            
          
            
        }
        .onAppear {
            camera.navigationManager = navigationManager
            camera.receiptManager = receiptManager
            camera.startCaptureSession()
        }
        .onDisappear {
            camera.stopCaptureSession()
        }
        
        
    }
            
}



struct ImageVerificationView: View {

    let camera: CameraViewModel

    var body: some View {
        HStack(spacing: 20) {
            RoundedRectangle(cornerRadius: 20)
                .fill(ConstantValues.textBlackColor)
                .frame(width: 120, height: 50)
                .overlay {
                    Button {
                        camera.retakeImage()
                    } label: {
                        Text("Retake")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(ConstantValues.whiteColor)
                    }
                }

            RoundedRectangle(cornerRadius: 20)
                .fill(ConstantValues.primaryColor)
                .frame(width: 120, height: 50)
                .overlay {
                    Button {
                        camera.verifyImage()
                    } label: {
                        Text("Use Photo")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(ConstantValues.whiteColor)
                    }
                }
                
        }
        .disabled(camera.isProcessing)
        .padding(.bottom, 40)
    }
}
