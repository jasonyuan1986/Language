import UIKit

class ChineseCharacterAnimationView: UIView {
    
    private var characterLayers = [CAShapeLayer]()
    
    func animateCharacterSequentially(svgPaths: [String], strokeColor: UIColor = .black, strokeWidth: CGFloat = 2.0, durationPerStroke: TimeInterval = 1.0) {
        // 清除之前的图层
        characterLayers.forEach { $0.removeFromSuperlayer() }
        characterLayers.removeAll()
        
        for (index, pathData) in svgPaths.enumerated() {
            let path = UIBezierPath.fromSVGPath(pathData)
            
            let shapeLayer = CAShapeLayer()
            shapeLayer.frame = self.bounds
            shapeLayer.path = path.cgPath
            shapeLayer.fillColor = UIColor.clear.cgColor
            shapeLayer.strokeColor = strokeColor.cgColor
            shapeLayer.lineWidth = strokeWidth
            shapeLayer.lineCap = .round
            shapeLayer.lineJoin = .round
            shapeLayer.strokeEnd = 0.0
            
            self.layer.addSublayer(shapeLayer)
            characterLayers.append(shapeLayer)
            
            // 添加延迟动画
            let animation = CABasicAnimation(keyPath: "strokeEnd")
            animation.fromValue = 0.0
            animation.toValue = 1.0
            animation.duration = durationPerStroke
            animation.beginTime = CACurrentMediaTime() + Double(index) * durationPerStroke
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            animation.fillMode = .forwards
            animation.isRemovedOnCompletion = false
            
            shapeLayer.add(animation, forKey: "strokeAnimation")
        }
    }
}

// UIBezierPath扩展，用于解析SVG路径
extension UIBezierPath {
    static func fromSVGPath(_ path: String) -> UIBezierPath {
        let bezierPath = UIBezierPath()
        let elements = path.components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
        
        var currentPoint = CGPoint.zero
        var i = 0
        
        while i < elements.count {
            let command = elements[i]
            i += 1
            
            switch command {
            case "M": // 移动到
                currentPoint = CGPoint(x: Double(elements[i])!, y: Double(elements[i+1])!)
                bezierPath.move(to: currentPoint)
                i += 2
            case "L": // 直线到
                let point = CGPoint(x: Double(elements[i])!, y: Double(elements[i+1])!)
                bezierPath.addLine(to: point)
                currentPoint = point
                i += 2
            case "Q": // 二次贝塞尔曲线
                let controlPoint = CGPoint(x: Double(elements[i])!, y: Double(elements[i+1])!)
                let endPoint = CGPoint(x: Double(elements[i+2])!, y: Double(elements[i+3])!)
                bezierPath.addQuadCurve(to: endPoint, controlPoint: controlPoint)
                currentPoint = endPoint
                i += 4
            case "C": // 三次贝塞尔曲线
                let controlPoint1 = CGPoint(x: Double(elements[i])!, y: Double(elements[i+1])!)
                let controlPoint2 = CGPoint(x: Double(elements[i+2])!, y: Double(elements[i+3])!)
                let endPoint = CGPoint(x: Double(elements[i+4])!, y: Double(elements[i+5])!)
                bezierPath.addCurve(to: endPoint, controlPoint1: controlPoint1, controlPoint2: controlPoint2)
                currentPoint = endPoint
                i += 6
            case "Z", "z": // 闭合路径
                bezierPath.close()
            default:
                // 处理隐含命令（如果前一个命令是M/L/Q/C等，后续数字对使用相同命令）
                if let number = Double(command) {
                    // 这里简化处理，实际SVG解析更复杂
                    i -= 1 // 回退以便重新处理
                    let point = CGPoint(x: Double(elements[i])!, y: Double(elements[i+1])!)
                    bezierPath.addLine(to: point)
                    currentPoint = point
                    i += 2
                }
            }
        }
        
        return bezierPath
    }
}
