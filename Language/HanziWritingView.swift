import UIKit



/// 笔画渲染模式
enum HanziRenderMode {
    case stroke     // 空心描边
    case brush      // 毛笔实心（粗描边）
}

class HanziWritingView: UIView {
    
    private var strokeLayers: [CAShapeLayer] = []
    private var renderMode: HanziRenderMode = .stroke
    
    /// 加载 JSON 文件并播放动画
    func loadCharacter(named jsonFile: String,
                       strokeColor: UIColor = .black,
                       strokeWidth: CGFloat = 6) {
        
        guard let url = Bundle.main.url(forResource: jsonFile, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let medians = json["medians"] as? [[[Int]]] else {
            print("❌ Failed to load \(jsonFile).json")
            return
        }
        
        // 清理旧图层
        layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        strokeLayers.removeAll()
        
        // Scale into center of screen
        let scale: CGFloat = 0.6
        let offset = CGPoint(x: -50, y: 100)
        
        // 每个笔画 -> CAShapeLayer
        for stroke in medians {
            let path = UIBezierPath()
            guard let first = stroke.first else { continue }
            path.move(to: CGPoint(x: CGFloat(first[0]) * scale + offset.x,
                                  y: CGFloat(first[1]) * scale + offset.y))
            
            for i in 1..<stroke.count {
                path.addLine(to: CGPoint(x: CGFloat(stroke[i][0]) * scale + offset.x,
                                         y: CGFloat(stroke[i][1]) * scale + offset.y))
            }
            
            let fillLayer = CAShapeLayer()
            fillLayer.path = path.cgPath
            fillLayer.strokeColor = UIColor.black.cgColor
            fillLayer.fillColor = UIColor.clear.cgColor
            fillLayer.lineWidth = 12
            fillLayer.lineCap = .round
            fillLayer.lineJoin = .round
            fillLayer.strokeEnd = 0
            layer.addSublayer(fillLayer)
            strokeLayers.append(fillLayer)
        }
        
        // 缩放适配到 view
        fitPathsToView()
        
        // 播放书写动画
        startAnimation()
    }
    
    /// 缩放所有路径，适配 view
    private func fitPathsToView() {
        guard !strokeLayers.isEmpty else { return }
        
        let unionBox = strokeLayers.reduce(CGRect.null) {
            $0.union($1.path?.boundingBoxOfPath ?? .zero)
        }
        
        let scale = min(bounds.width / unionBox.width,
                        bounds.height / unionBox.height) * 0.8
        
        // 中心点
        let viewCenter = CGPoint(x: bounds.midX, y: bounds.midY)
        
//        let offset = CGPoint(x: bounds.midX - unionBox.midX * scale,
//                             y: bounds.midY - unionBox.midY * scale)
        
        // 注意：这里加了 y 轴翻转（scale.y = -scale）
        var transform = CGAffineTransform.identity
        transform = transform.translatedBy(x: viewCenter.x, y: viewCenter.y)
        transform = transform.scaledBy(x: scale, y: -scale) // y 轴翻转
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
    
    /// 顺序逐笔动画
    private func startAnimation() {
        let portion = Double(strokeLayers.count) * 0.3
        var begin = CACurrentMediaTime()
        
        for layer in strokeLayers {
            let strokeAnim = CABasicAnimation(keyPath: "strokeEnd")
            strokeAnim.fromValue = 0
            strokeAnim.toValue = 1
            strokeAnim.duration = portion
            strokeAnim.beginTime = begin
            strokeAnim.fillMode = .forwards
            strokeAnim.isRemovedOnCompletion = false
            begin += portion
            layer.add(strokeAnim, forKey: "strokeEnd")
        }
    }
}

