//
//  Previewsource.swift
//  SplitPay
//
//  Created by Kush Patel on 4/2/26.
//

import AVFoundation
import UIKit

protocol Previewsource: AnyObject{
    func connect(to previewView: PreviewView)
}

final class PreviewView: UIView{
    override class var layerClass: AnyClass {AVCaptureVideoPreviewLayer.self}
    var previewLayer: AVCaptureVideoPreviewLayer {layer as! AVCaptureVideoPreviewLayer }
}
