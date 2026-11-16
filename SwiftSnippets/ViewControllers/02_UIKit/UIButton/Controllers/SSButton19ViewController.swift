//
//  SSButton19ViewController.swift
//  SwiftSnippets
//
//  Created by huqilin on 2026/11/16.
//

import SnapKit

final class SSButton19ViewController: UIViewController {
    private var resetButton: UIButton!
    private var doneButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }
    
    private func setupView() {
        view.backgroundColor = .systemBackground
        
        // titleLabel
        let titleLabel = UILabel.makeForTitle()
        titleLabel.text = "19.工厂方法"
        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.equalTo(view.snp_leadingMargin)
        }
        
        resetButton = createButton(title: "Reset", isPrimary: false)
        resetButton.addTarget(self, action: #selector(resetTapped), for: .touchUpInside)
        
        doneButton = createButton(title: "Done", isPrimary: true)
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
        
        let buttonStack = UIStackView(arrangedSubviews: [resetButton, doneButton])
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        buttonStack.axis = .horizontal
        buttonStack.spacing = 12
        buttonStack.distribution = .fillEqually
        view.addSubview(buttonStack)
        buttonStack.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(48)
        }
    }
    
    // 使用工厂方法创建按钮实例
    private func createButton(title: String, isPrimary: Bool) -> UIButton {
        let button = UIButton(type: .custom)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        button.layer.cornerRadius = 10
        if isPrimary {
            button.backgroundColor = UIColor(hex: 0x4589FF)
            button.setTitleColor(UIColor(hex: 0xFFFFFF), for: .normal)
        } else {
            button.backgroundColor = UIColor(hex: 0x4589FF, transparency: 0.16)
            button.setTitleColor(UIColor(hex: 0x4589FF), for: .normal)
        }
        return button
    }
    
    @objc private func resetTapped() {
        showSwiftMessageWithInfo("Reset Tapped")
    }
    
    @objc private func doneTapped() {
        showSwiftMessageWithInfo("Done Tapped")
    }
}

// MARK: - FoxScrollStackContainableController
extension SSButton19ViewController: FoxScrollStackContainableController {
    // 固定高度
    func scrollStackRowSizeForAxis(_ axis: NSLayoutConstraint.Axis, row: FoxScrollStackRow, in stackView: FoxScrollStack) -> FoxScrollStack.ControllerSize? {
        return .fixed(80)
    }

    func reloadContentFormStackView(stackView: FoxScrollStack, row: FoxScrollStackRow, animated: Bool) {
    }
}
