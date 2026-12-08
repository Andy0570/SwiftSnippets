//
//  SwitchableSongTableViewCell.swift
//  SwiftSnippets
//
//  Created by huqilin on 2026/12/7.
//

import UIKit

// 1. 定义代理协议
protocol SwitchableSongTableViewCellDelegate: AnyObject {
    func didChangeSwitchValue(for cell: SwitchableSongTableViewCell, isOn: Bool)
}

final class SwitchableSongTableViewCell: UITableViewCell {
    // 💡 弱引用代理：`weak var delegate` 避免了 ViewController 和 cell 之间的循环引用。
    weak var delegate: SwitchableSongTableViewCellDelegate?
    
    private let songSwitch = UISwitch()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
        setupSwitch()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // 2. 在初始化时设置 accessoryView 和 target
    private func setupSwitch() {
        accessoryView = songSwitch
        songSwitch.addTarget(self, action: #selector(switchValueChanged), for: .valueChanged)
    }
    
    // 3. 在 configure 中同步开关状态
    func configure(with song: SongItem) {
        var content = defaultContentConfiguration()
        content.text = song.name
        content.secondaryText = song.artist
        content.image = UIImage(systemName: song.image)
        contentConfiguration = content
        
        songSwitch.isOn = song.isFavorite
    }
    
    // 4. 状态变化时通知代理
    @objc private func switchValueChanged() {
        delegate?.didChangeSwitchValue(for: self, isOn: songSwitch.isOn)
    }
}
