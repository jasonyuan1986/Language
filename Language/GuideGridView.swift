//
//  TianziGridView.swift
//  Language
//
//  Created by John Yuan on 8/15/25.
//

import UIKit

class GuideGridView: UIView {
    
    // Guiding Line Color
    var lineColor: UIColor = .lightGray {
        didSet { setNeedsDisplay() }
    }
    
    // Guide Line Width
    var lineWidth: CGFloat = 1.0 {
        didSet { setNeedsDisplay() }
    }
    
    // Whether Display Border
    var showBorder: Bool = true {
        didSet { setNeedsDisplay() }
    }
    
    // Whether Display Guide Straight Line（cross & vertical center line）
    var showStraightGuides: Bool = true {
        didSet { setNeedsDisplay() }
    }
    
    // Whether Display Guide Diagonal, if true the Grid will be "米字格"
    var showDiagonalGuides: Bool = true {
        didSet { setNeedsDisplay() }
    }
    
    // Whether Displayed as Dashed
    var isDashedLine: Bool = true {
        didSet { setNeedsDisplay() }
    }
    
    var dashPattern: [CGFloat] = [2, 2] { // 虚线模式（绘制2pt，间隔2pt）
        didSet { setNeedsDisplay() }
    }
        
    // MARK: - 绘制田字格
    override func draw(_ rect: CGRect) {
        super.draw(rect)
            
        guard let context = UIGraphicsGetCurrentContext() else { return }
            
        // 设置线条属性
        context.setStrokeColor(lineColor.cgColor)
        context.setLineWidth(lineWidth)
            
        // 绘制外边框
        if showBorder {
            let borderPath = UIBezierPath(rect: bounds)
            context.addPath(borderPath.cgPath)
            context.strokePath()
        }
            
        // 绘制辅助线（横竖中线）
        if showStraightGuides {
            // 配置虚线
            if isDashedLine {
                context.setLineDash(phase: 0, lengths: dashPattern)
            } else {
                context.setLineDash(phase: 0, lengths: []) // 空数组表示实线
            }
            
            // 竖中线
            let verticalPath = UIBezierPath()
            verticalPath.move(to: CGPoint(x: bounds.midX, y: bounds.minY))
            verticalPath.addLine(to: CGPoint(x: bounds.midX, y: bounds.maxY))
                
            // 横中线
            let horizontalPath = UIBezierPath()
            horizontalPath.move(to: CGPoint(x: bounds.minX, y: bounds.midY))
            horizontalPath.addLine(to: CGPoint(x: bounds.maxX, y: bounds.midY))
                
            context.addPath(verticalPath.cgPath)
            context.addPath(horizontalPath.cgPath)
            context.strokePath()
        }
        
        // Draw Guiding Diagonal Line
        if showDiagonalGuides {
            // Config Dashes
            if isDashedLine {
                context.setLineDash(phase: 0, lengths: dashPattern)
            } else {
                context.setLineDash(phase: 0, lengths: []) // empty array means solid
            }
            
            // upper left to low right line
            let diagonalPath = UIBezierPath()
            diagonalPath.move(to: CGPoint(x: 0.0, y: 0.0))
            diagonalPath.addLine(to: CGPoint(x: bounds.width, y: bounds.height))
            
            // low left to upper right line
            let diagonalPath2 = UIBezierPath()
            diagonalPath2.move(to: CGPoint(x: 0.0, y: bounds.height))
            diagonalPath2.addLine(to: CGPoint(x: bounds.width, y: 0.0))
            
            context.addPath(diagonalPath.cgPath)
            context.addPath(diagonalPath2.cgPath)
            context.strokePath()
        }
    }
        
    // 保证视图始终为正方形
    override var bounds: CGRect {
        didSet {
            if bounds.width != bounds.height {
                let side = min(bounds.width, bounds.height)
                self.bounds = CGRect(x: bounds.origin.x,
                                     y: bounds.origin.y,
                                     width: side,
                                     height: side)
            }
        }
    }
}
