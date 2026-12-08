//
//  NewSongTableViewCell.swift
//  SwiftSnippets
//
//  Created by huqilin on 2026/12/7.
//

import UIKit

final class NewSongTableViewCell: UITableViewCell {
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
        self.accessoryType = .disclosureIndicator
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with song: SongItem) {
        // iOS 14 新特性，通过配置一个 `UIContentConfiguration` 对象来描述单元格的内容。
        var content = self.defaultContentConfiguration()
        content.text = song.name
        content.secondaryText = song.artist
        content.image = UIImage(systemName: "music.mic")
        content.imageProperties.tintColor = .red
        self.contentConfiguration = content
    }
}
