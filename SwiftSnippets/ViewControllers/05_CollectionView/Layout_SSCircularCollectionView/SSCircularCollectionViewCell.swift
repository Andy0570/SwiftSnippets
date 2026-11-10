//
//  SSCircularCollectionViewCell.swift
//  SwiftSnippets
//
//  Created by huqilin on 2026/11/9.
//

import UIKit
import SnapKit

final class SSCircularCollectionViewCell: UICollectionViewCell {
    // MARK: - Control

    private var imageView: UIImageView!

    // MARK: - Properties

    var imagePath: String? {
        didSet {
            imageView.image = imagePath.flatMap { UIImage(contentsOfFile: $0) }
        }
    }

    var imageContentMode: UIView.ContentMode = .scaleAspectFill {
        didSet {
            imageView.contentMode = imageContentMode
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imagePath = nil
    }
    
    override func apply(_ layoutAttributes: UICollectionViewLayoutAttributes) {
        super.apply(layoutAttributes)
        
        let circularlayoutAttributes = layoutAttributes as! SSCircularCollectionViewLayoutAttributes
        self.layer.anchorPoint = circularlayoutAttributes.anchorPoint
        self.center.y += (circularlayoutAttributes.anchorPoint.y - 0.5) * CGRectGetHeight(self.bounds)
    }

    // MARK: - Private

    private func setupView() {
        backgroundColor = .clear
        contentView.layer.cornerRadius = 5
        contentView.layer.borderColor = UIColor.black.cgColor
        contentView.layer.borderWidth = 1.0
        contentView.layer.shouldRasterize = true
        contentView.layer.rasterizationScale = UIScreen.main.scale
        contentView.clipsToBounds = true

        // imageView
        imageView = UIImageView(frame: .zero)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = imageContentMode
        contentView.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}
