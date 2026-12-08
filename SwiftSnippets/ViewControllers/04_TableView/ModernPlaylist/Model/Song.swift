//
//  Song.swift
//  SwiftSnippets
//
//  Created by huqilin on 2026/12/4.
//

import Foundation

enum SongSection: String, CaseIterable {
    case favorites = "Favorites"
    case disney = "Disney"
    case pop = "Pop"
}

/**
 SongItem 是一个结构体，用于表示播放列表中的一首歌曲。
 
 我们特意重写了 `hash(into:)` 和 `==` 方法，仅基于歌曲的固有属性（name, artist, image）来判断其唯一性。
 这意味着，即使 `isFavorite` 这样的状态属性发生变化，DiffableDataSource 仍然认为这是同一个对象。
 这个精妙的设计是实现“原地刷新”（reconfigure）而非“删除+插入”动画的关键。
 */
struct SongItem: Hashable {
    var name: String
    let artist: String
    let image: String
    var isFavorite: Bool = false
        
    // 自定义 Hashable 实现
    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(artist)
        hasher.combine(image)
    }
    
    // 自定义 Equatable 实现
    static func == (lhs: SongItem, rhs: SongItem) -> Bool {
        return lhs.name == rhs.name && lhs.artist == rhs.artist && lhs.image == rhs.image
    }
}
