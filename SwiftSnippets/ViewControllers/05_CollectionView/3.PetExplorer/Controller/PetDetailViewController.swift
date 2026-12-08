//
//  PetDetailViewController.swift
//  SwiftSnippets
//
//  Created by huqilin on 2026/12/3.
//

import UIKit
import SnapKit

// 定义代理协议
protocol PetDetailViewControllerDelegate: AnyObject {
    func petDetailViewController(_ petDetailViewController: PetDetailViewController, didAdoptPet pet: Pet)
}

final class PetDetailViewController: UIViewController {
    // MARK: - Controls
    private var imageView: UIImageView!
    private var name: UILabel!
    private var age: UILabel!
    private var adoptButton: UIButton!
    
    // MARK: - Properties
    var pet: Pet
    var isAdopted = false
    weak var delegate: PetDetailViewControllerDelegate?
    
    // MARK: - Life Cycle
    init(pet: Pet) {
        self.pet = pet
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }
    
    private func setupView() {
        view.backgroundColor = .systemBackground
        navigationItem.title = pet.name
        
        // imageView
        imageView = UIImageView(frame: .zero)
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: pet.imageName)
        view.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.height.equalTo(240)
        }
        
        // name
        name = UILabel(frame: .zero)
        name.textColor = .label
        name.font = .systemFont(ofSize: 17)
        name.textAlignment = .center
        name.lineBreakMode = .byTruncatingTail
        name.text = isAdopted ? "Your pet: \(pet.name)" : pet.name
        view.addSubview(name)
        name.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.top.equalTo(imageView.snp.bottom).offset(40)
        }
        
        // age
        age = UILabel(frame: .zero)
        age.textColor = .secondaryLabel
        age.font = .systemFont(ofSize: 17)
        age.textAlignment = .center
        age.lineBreakMode = .byTruncatingTail
        age.text = "\(pet.age) years old"
        view.addSubview(age)
        age.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(name.snp.bottom).offset(40)
        }
        
        // adoptButton
        adoptButton = UIButton(type: .system)
        adoptButton.setTitle("Adopt", for: .normal)
        adoptButton.addTarget(self, action: #selector(didTapAdoptButton(_:)), for: .touchUpInside)
        view.addSubview(adoptButton)
        adoptButton.isHidden = isAdopted
        adoptButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(age.snp.bottom).offset(40)
        }
    }
    
    // MARK: - Actions
    @objc private func didTapAdoptButton(_ sender: UIButton) {
        // 状态变化时通知代理
        delegate?.petDetailViewController(self, didAdoptPet: pet)
        navigationController?.popViewController(animated: true)
    }
}
