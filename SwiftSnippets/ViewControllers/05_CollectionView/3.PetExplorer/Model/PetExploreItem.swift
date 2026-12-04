//
//  PetExploreItem.swift
//  SwiftSnippets
//
//  Created by huqilin on 2026/12/3.
//

import Foundation

struct PetExploreItem: Hashable {
    let title: String
    let pet: Pet?
    private let id = UUID()
    
    init(pet: Pet? = nil, title: String) {
        self.pet = pet
        self.title = title
    }
}
