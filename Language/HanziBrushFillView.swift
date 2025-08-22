//
//  HanziBrushFillView.swift
//  Language
//
//  Created by John Yuan on 8/18/25.
//

import UIKit

class HanziBrushFillView: UIView {

    private var character: HanziCharacter?
    private var currentStrokeIndex = 0
    private var strokeLayers: [CAShapeLayer] = []
    private var maskLayers: [CAShapeLayer] = []

    /// 加载汉字 JSON，逐笔动画
    func loadCharacter(_ character: HanziCharacter) {
        self.character = character
        self.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        currentStrokeIndex = 0
        animateNextStoke()
    }
    
    private func animateNextStoke() {
        guard let character = character, currentStrokeIndex < character.strokes.count else { return }
        
        let scale: CGFloat = 0.6
        let offset = CGPoint(x: -50, y: 100)
        
        let stroke = character.medians[currentStrokeIndex]
        let path = UIBezierPath()
        let first = stroke.first
        path.move(to: CGPoint(x: CGFloat(first![0]) * scale + offset.x,
                              y: CGFloat(first![1]) * scale + offset.y))
        
        for i in 1..<stroke.count {
            path.addLine(to: CGPoint(x: CGFloat(stroke[i][0]) * scale + offset.x,
                                     y: CGFloat(stroke[i][1]) * scale + offset.y))
        }
        
        let unionBox = path.cgPath.boundingBoxOfPath
        let scale2 = min(bounds.width / unionBox.width, bounds.height / unionBox.height) * 0.8
        let viewCenter = CGPoint(x: bounds.midX, y: bounds.midY)
        var transform = CGAffineTransform.identity
        transform = transform.translatedBy(x: viewCenter.x, y: viewCenter.y)
        transform = transform.scaledBy(x: scale2, y: -scale2) // Y 翻转
        transform = transform.translatedBy(x: -unionBox.midX, y: -unionBox.midY)
        
//        CATransaction.begin()
//        CATransaction.setDisableActions(true)
//        var transform = CGAffineTransform.identity
//            .translatedBy(x: bounds.minX, y: bounds.minY)
//            .scaledBy(x: scale2, y: -scale2)
//            .translatedBy(x: -box.midX, y: -box.midY)
        let finalPath = path.cgPath.copy(using: &transform)
        
        let fillLayer = CAShapeLayer()
        fillLayer.path = finalPath
        fillLayer.fillColor = UIColor.black.cgColor
        fillLayer.opacity = 1.0
        self.layer.addSublayer(fillLayer)
        
        let strokeAnim = CABasicAnimation(keyPath: "strokeEnd")
        strokeAnim.fromValue = 0
        strokeAnim.toValue = 1
        strokeAnim.duration = 2.0
        strokeAnim.fillMode = .forwards
        strokeAnim.isRemovedOnCompletion = false
        
        let widthAnim = CAKeyframeAnimation(keyPath: "lineWidth")
        widthAnim.values = [12, 4, 12]
        widthAnim.keyTimes = [0, 0.5, 1]
        widthAnim.duration = 2.0
        widthAnim.fillMode = .forwards
        widthAnim.isRemovedOnCompletion = false
        
        let group = CAAnimationGroup()
        group.animations = [strokeAnim, widthAnim]
        group.duration = 2.0
        group.fillMode = .forwards
        group.isRemovedOnCompletion = false
        group.delegate = AnimationDelegate { [weak self] in
            self?.currentStrokeIndex += 1
            self?.animateNextStoke()
        }
        fillLayer.add(group, forKey: "brush")


        // 清理旧图层
//        layer.sublayers?.forEach { $0.removeFromSuperlayer() }
//        strokeLayers.removeAll()

        

        
    }

    /// 缩放并翻转适配 View
//    private func fitPathsToView() {
//        guard !strokeLayers.isEmpty else { return }
//        let unionBox = strokeLayers.reduce(CGRect.null) { $0.union($1.path?.boundingBoxOfPath ?? .zero) }
//        let scale = min(bounds.width / unionBox.width, bounds.height / unionBox.height) * 0.8
//        let viewCenter = CGPoint(x: bounds.midX, y: bounds.midY)
//
//        var transform = CGAffineTransform.identity
//        transform = transform.translatedBy(x: viewCenter.x, y: viewCenter.y)
//        transform = transform.scaledBy(x: scale, y: -scale) // Y 翻转
//        transform = transform.translatedBy(x: -unionBox.midX, y: -unionBox.midY)
//
//        CATransaction.begin()
//        CATransaction.setDisableActions(true)
//        for layer in strokeLayers {
//            if let oldPath = layer.path {
//                layer.path = oldPath.copy(using: &transform)
//            }
//        }
//        for layer in maskLayers {
//            if let oldPath = layer.path {
//                layer.path = oldPath.copy(using: &transform)
//            }
//        }
//        CATransaction.commit()
//    }

    /// 逐笔描出动画
//    private func startBrushAnimation(totalDuration: CFTimeInterval) {
//        let portion = totalDuration / Double(strokeLayers.count)
//        var beginTime = CACurrentMediaTime()
//
//        for layer in strokeLayers {
//            let anim = CABasicAnimation(keyPath: "strokeEnd")
//            anim.fromValue = 0
//            anim.toValue = 1
//            anim.duration = portion
//            anim.beginTime = beginTime
//            anim.fillMode = .forwards
//            anim.isRemovedOnCompletion = false
////            layer.add(anim, forKey: "strokeEnd")
//            beginTime += portion
//            
//            let widthAnim = CABasicAnimation(keyPath: "lineWidth")
//            widthAnim.fromValue = 1
//            widthAnim.toValue = 12
//            widthAnim.duration = portion
//            widthAnim.fillMode = .forwards
//            widthAnim.isRemovedOnCompletion = false
//            
//            let group = CAAnimationGroup()
//            group.animations = [anim, widthAnim]
//            group.duration = portion
//            group.fillMode = .forwards
//            group.isRemovedOnCompletion = false
//            
//            
//        }
//    }
}

class AnimationDelegate: NSObject, CAAnimationDelegate {
    private let onComplete: () -> Void
    init(_ onComplete: @escaping () -> Void) {
        self.onComplete = onComplete
    }
    func animationDidStop(_ anim: CAAnimation, finished flag: Bool) {
        if flag { onComplete() }
    }
}
