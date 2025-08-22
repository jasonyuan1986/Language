//
//  HanziFillView.swift
//  Language
//
//  Created by John Yuan on 8/18/25.
//

import UIKit

class HanziFillView: UIView {

    private var strokePaths: [SVGBezierPath] = []
    private var fillLayers: [CAShapeLayer] = []

    func loadCharacter(named jsonFile: String, fillColor: UIColor = .black, totalDuration: CFTimeInterval = 5.0) {

        guard let url = Bundle.main.url(forResource: jsonFile, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let hanzi = try? JSONDecoder().decode(HanziCharacter.self, from: data) else {
            print("❌ Failed to load \(jsonFile).json")
            return
        }

        // 清理旧图层
        layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        strokePaths.removeAll()
        fillLayers.removeAll()

        // 创建每一笔的填充层
        for stroke in hanzi.strokes {
            let paths = SVGBezierPath.paths(fromSVGString: "<path d=\"\(stroke)\"/>")
            for path in paths {
                strokePaths.append(path)

                // 填充层
                let fillLayer = CAShapeLayer()
                fillLayer.path = path.cgPath
                fillLayer.fillColor = fillColor.cgColor
                fillLayer.opacity = 0   // 初始隐藏
                layer.addSublayer(fillLayer)
                fillLayers.append(fillLayer)
            }
        }

        fitPathsToView()
        startFillAnimation(totalDuration: totalDuration)
    }

    private func fitPathsToView() {
        guard !fillLayers.isEmpty else { return }

        let unionBox = fillLayers.reduce(CGRect.null) { $0.union($1.path?.boundingBoxOfPath ?? .zero) }
        let scale = min(bounds.width / unionBox.width, bounds.height / unionBox.height) * 0.8
        let viewCenter = CGPoint(x: bounds.midX, y: bounds.midY)

        var transform = CGAffineTransform.identity
        transform = transform.translatedBy(x: viewCenter.x, y: viewCenter.y)
        transform = transform.scaledBy(x: scale, y: -scale) // 翻转Y
        transform = transform.translatedBy(x: -unionBox.midX, y: -unionBox.midY)

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for layer in fillLayers {
            if let oldPath = layer.path {
                layer.path = oldPath.copy(using: &transform)
            }
        }
        CATransaction.commit()
    }

    private func startFillAnimation(totalDuration: CFTimeInterval) {
        let portion = totalDuration / Double(fillLayers.count)
        var begin = CACurrentMediaTime()

        for layer in fillLayers {
            let anim = CABasicAnimation(keyPath: "opacity")
            anim.fromValue = 0
            anim.toValue = 1
            anim.duration = portion
            anim.beginTime = begin
            anim.fillMode = .forwards
            anim.isRemovedOnCompletion = false
            layer.add(anim, forKey: "fill")
            begin += portion
        }
    }
}

