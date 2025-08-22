//
//  ViewController.swift
//  Language
//
//  Created by John Yuan on 8/15/25.
//

import UIKit
import SnapKit

class ViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // GridView
        let guideGridView = GuideGridView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        let writer = HanziWritingView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        guideGridView.center = view.center
        guideGridView.backgroundColor = UIColor.clear
        guideGridView.addSubview(writer)
        view.addSubview(guideGridView)
        
        // Character Color
        let colorSelLable = UILabel()
        colorSelLable.text = "选择汉字颜色"
        view.addSubview(colorSelLable)
        colorSelLable.snp.makeConstraints { make in
            make.width.equalTo(120)
            make.height.equalTo(30)
            make.left.equalTo(guideGridView.snp.left)
            make.bottom.equalTo(guideGridView.snp.top).offset(-10)
        }
        
        let blackButton = UIButton()
        blackButton.backgroundColor = UIColor.black
        view.addSubview(blackButton)
        blackButton.snp.makeConstraints { make in
            make.width.equalTo(50)
            make.height.equalTo(30)
            make.left.equalTo(colorSelLable.snp.right).offset(10)
            make.top.equalTo(colorSelLable.snp.top)
        }
        
        let redButton = UIButton()
        redButton.backgroundColor = UIColor.red
        view.addSubview(redButton)
        redButton.snp.makeConstraints { make in
            make.width.equalTo(50)
            make.height.equalTo(30)
            make.left.equalTo(blackButton.snp.right).offset(10)
            make.top.equalTo(colorSelLable.snp.top)
        }
        
        // Input Text
        let inputTextLable = UILabel()
        inputTextLable.text = "输入你要的汉字:"
        view.addSubview(inputTextLable)
        inputTextLable.snp.makeConstraints { make in
            make.width.equalTo(130)
            make.height.equalTo(30)
            make.left.equalTo(guideGridView.snp.left)
            make.bottom.equalTo(guideGridView.snp.top).offset(-50)
        }
        
        let textField = UITextField()
        textField.borderStyle = .roundedRect
        textField.layer.borderWidth = 1.0
        textField.layer.borderColor = UIColor.gray.cgColor
        textField.layer.cornerRadius = 8.0
        textField.layer.masksToBounds = true
        view.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.height.equalTo(30)
            make.left.equalTo(inputTextLable.snp.right).offset(20)
            make.right.equalTo(guideGridView.snp.right)
            make.top.equalTo(inputTextLable.snp.top)
            
        }
        // 加载并播放 "永" 字
        writer.loadCharacter(named: "永")
    }
}

