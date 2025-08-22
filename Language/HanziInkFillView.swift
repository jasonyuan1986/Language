//
//  HanziInkFillView.swift
//  Language
//
//  Created by John Yuan on 8/18/25.
//

import UIKit

class HanziInkFillView: UIView {

    private var strokePaths: [SVGBezierPath] = []
    private var strokeLayers: [CAShapeLayer] = []

    /// 加载汉字 JSON，逐笔墨水填充
    func loadCharacter(named jsonFile: String,
                       inkColor: UIColor = .black,
                       strokeWidth: CGFloat = 12,
                       totalDuration: CFTimeInterval = 8.0) {

        guard let url = Bundle.main.url(forResource: jsonFile, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let hanzi = try? JSONDecoder().decode(HanziCharacter.self, from: data) else {
            print("❌ Failed to load \(jsonFile).json")
            return
        }

        // 清理旧图层
        layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        strokeLayers.removeAll()

        // Compute bounding box
        var minX = CGFloat.infinity
        var maxX = -CGFloat.infinity
        var minY = CGFloat.infinity
        var maxY = -CGFloat.infinity
        
        // 创建每一笔图层
        for stroke in hanzi.medians {
            for point in stroke {
                let x = CGFloat(point[0])
                let y = CGFloat(point[1])
                minX = min(minX, x)
                maxX = max(maxX, x)
                minY = min(minY, y)
                maxY = max(maxY, y)
            }
        }
        let charWidth = maxX - minX
        let charHeight = maxY - minY
        
        // Scale & offset to center
        let padding: CGFloat = 40
        let scaleX = (bounds.width - padding * 2) / charWidth
        let scaleY = (bounds.height - padding * 2) / charHeight
        let scale = min(scaleX, scaleY)
        let offsetX = (bounds.width - charWidth * scale) / 2 - minX * scale
        let offsetY = (bounds.height - charHeight * scale) / 2 - minY * scale
        
        // Build stroke layers
        for stroke in hanzi.medians {
            let path = UIBezierPath()
            guard let first = stroke.first else { continue }
            path.move(to: CGPoint(x: CGFloat(first[0]) * scale + offsetX,
                                  y: CGFloat(first[1]) * scale + offsetY))
            for i in 1..<stroke.count {
                path.addLine(to: CGPoint(x: CGFloat(stroke[i][0]) * scale + offsetX,
                                         y: CGFloat(stroke[i][1]) * scale + offsetY))
            }
            
            let sLayer = CAShapeLayer()
            sLayer.path = path.cgPath
            sLayer.strokeColor = UIColor.black.cgColor
            sLayer.fillColor = UIColor.clear.cgColor
            sLayer.lineWidth = 2 // start thin
            sLayer.lineCap = .round
            sLayer.lineJoin = .round
            sLayer.strokeEnd = 0
            layer.addSublayer(sLayer)
            strokeLayers.append(sLayer)
        }
        

        fitPathsToView()
        startInkAnimation()
    }

    /// 缩放并翻转适配 View
    private func fitPathsToView() {
        guard !strokeLayers.isEmpty else { return }
        let unionBox = strokeLayers.reduce(CGRect.null) { $0.union($1.path?.boundingBoxOfPath ?? .zero) }
        let scale = min(bounds.width / unionBox.width, bounds.height / unionBox.height) * 0.8
        let viewCenter = CGPoint(x: bounds.midX, y: bounds.midY)

        var transform = CGAffineTransform.identity
        transform = transform.translatedBy(x: viewCenter.x, y: viewCenter.y)
        transform = transform.scaledBy(x: scale, y: -scale) // Y 翻转
        transform = transform.translatedBy(x: -unionBox.midX, y: -unionBox.midY)

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for layer in strokeLayers {
            if let oldPath = layer.path {
                layer.path = oldPath.copy(using: &transform)
            }
        }
        CATransaction.commit()
    }

    /// 逐笔墨水填充动画
    private func startInkAnimation() {
        for (i, layer) in strokeLayers.enumerated() {
            // StrokeEnd animation
            let strokeAnim = CABasicAnimation(keyPath: "strokeEnd")
            strokeAnim.fromValue = 0
            strokeAnim.toValue = 1
            strokeAnim.duration = 2.0
            strokeAnim.beginTime = CACurrentMediaTime() + Double(i) * 1.2
            strokeAnim.fillMode = .forwards
            strokeAnim.isRemovedOnCompletion = false
            
            // LineWidth animation (thin -> thick -> thin)
            let widthAnim = CAKeyframeAnimation(keyPath: "lineWidth")
            widthAnim.values = [2, 14, 8]
            widthAnim.keyTimes = [0, 1, 2]
            widthAnim.duration = 2.0
            widthAnim.beginTime = strokeAnim.beginTime
            widthAnim.fillMode = .forwards
            widthAnim.isRemovedOnCompletion = false
            
            layer.add(strokeAnim, forKey: "strokeEnd")
            layer.add(widthAnim, forKey: "lineWidth")
        }
     }
}
