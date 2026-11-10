//
//  SSCircularCollectionViewLayout.swift
//  SwiftSnippets
//
//  Created by huqilin on 2026/11/9.
//

import UIKit

class SSCircularCollectionViewLayoutAttributes: UICollectionViewLayoutAttributes {

    // 旋转锚点
    var anchorPoint = CGPoint(x: 0.5, y: 0.5)
    var angle: CGFloat = 0 {
        didSet {
            // 在设置 angle 时，在内部将 transform 设置为与 angle 弧度对应的旋转量
            zIndex = Int(angle * 1000000)
            transform = CGAffineTransformMakeRotation(angle)
        }
    }

    override func copy(with zone: NSZone? = nil) -> Any {
        let copiedAttributes: SSCircularCollectionViewLayoutAttributes =
            super.copy(with: zone) as! SSCircularCollectionViewLayoutAttributes
        copiedAttributes.anchorPoint = self.anchorPoint
        copiedAttributes.angle = self.angle
        return copiedAttributes
    }
}

class SSCircularCollectionViewLayout: UICollectionViewLayout {

    let itemSize = CGSize(width: 133, height: 173)

    var angleAtExtreme: CGFloat {
        guard let collectionView = collectionView, collectionView.numberOfSections > 0 else {
            return 0
        }
        let itemCount = collectionView.numberOfItems(inSection: 0)
        return itemCount > 0 ? -CGFloat(itemCount - 1) * anglePerItem : 0
    }
    var angle: CGFloat {
        guard let collectionView = collectionView else { return 0 }
        let scrollableWidth = collectionViewContentSize.width - collectionView.bounds.width
        guard scrollableWidth > 0 else { return 0 }
        return angleAtExtreme * collectionView.contentOffset.x / scrollableWidth
    }

    var radius: CGFloat = 500 {
        didSet {
            invalidateLayout()
        }
    }

    var anglePerItem: CGFloat {
        return atan(itemSize.width / radius)
    }

    var attributesList = [SSCircularCollectionViewLayoutAttributes]()

    override var collectionViewContentSize: CGSize {
        guard let collectionView = collectionView, collectionView.numberOfSections > 0 else {
            return .zero
        }
        return CGSize(
            width: CGFloat(collectionView.numberOfItems(inSection: 0)) * itemSize.width,
            height: CGRectGetHeight(collectionView.bounds)
        )
    }

    override class var layoutAttributesClass: AnyClass {
        return SSCircularCollectionViewLayoutAttributes.self
    }

    override func prepare() {
        super.prepare()

        guard let collectionView = collectionView,
              collectionView.numberOfSections > 0,
              collectionView.numberOfItems(inSection: 0) > 0 else {
            attributesList = []
            return
        }

        // 当滚动时，contentOffset.x 的值从 0 ～ collectionViewContentSize().width - CGRectGetWidth(collectionView!.bounds)
        // 当为 0 时，您希望第 0 个 item 位于中心，而在极端情况下，您希望最后一个 item 位于屏幕中心，这意味着最后一个项目的角度位置为零。
        // Reference: wheel_structure_theory_3.png
        let currentAngle = angle

        // 在prepareLayout()中，您为每个项目创建CircularCollectionViewLayoutAttributes实例，但并非所有项目都会立即出现在屏幕上。
        // 对于这些屏幕外的项目，您可以完全跳过计算，根本不创建布局属性。
        // 您需要确定哪些项目在屏幕内，哪些项目在屏幕外。在下图中，任何位于 (-θ, θ) 范围之外的项目都将在屏幕外。
        // Reference: wheel_structure_theory_4.png
        let theta = atan2(CGRectGetWidth(collectionView.bounds) / 2.0,
                          radius + (itemSize.height / 2.0) - (CGRectGetHeight(collectionView.bounds) / 2.0))
        // 将 startIndex 和 endIndex 分别初始化为 0 和最后一项索引
        var startIndex = 0
        var endIndex = collectionView.numberOfItems(inSection: 0) - 1
        // 如果第 0 个项目的角位置小于 -theta，则它位于屏幕之外。在这种情况下，屏幕上的第一项将是 -θ 和角度之间的差值除以 anglePerItem
        if (currentAngle < -theta) {
            startIndex = Int(floor((-theta - currentAngle) / anglePerItem))
        }
        // 类似地，屏幕上的最后一个元素将是 θ 和角度之间的差值除以 anglePerItem，而 min 用作额外检查以确保 endIndex 不会超出项目总数
        endIndex = min(endIndex, Int(ceil((theta - currentAngle) / anglePerItem)))
        // 快速滚动或回弹时，可能没有可见项目，此时清空缓存。
        guard startIndex <= endIndex else {
            attributesList = []
            return
        }

        // 初始化并缓存布局属性
        attributesList = (startIndex...endIndex).map { i in
            makeLayoutAttributes(for: IndexPath(item: i, section: 0), in: collectionView)
        }
    }

    private func makeLayoutAttributes(for indexPath: IndexPath, in collectionView: UICollectionView) -> SSCircularCollectionViewLayoutAttributes {
        let attributes = SSCircularCollectionViewLayoutAttributes(forCellWith: indexPath)
        attributes.size = itemSize
        attributes.center = CGPoint(x: collectionView.contentOffset.x + collectionView.bounds.width / 2.0,
                                    y: collectionView.bounds.midY)
        attributes.angle = angle + anglePerItem * CGFloat(indexPath.item)
        attributes.anchorPoint = CGPoint(x: 0.5, y: ((itemSize.height / 2.0) + radius) / itemSize.height)
        return attributes
    }

    // 返回给定 rect 中的布局属性
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        return attributesList
    }

    // 返回给定 indexPath 中的布局属性
    override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        guard let collectionView = collectionView,
              indexPath.section == 0,
              collectionView.numberOfSections > 0,
              (0..<collectionView.numberOfItems(inSection: 0)).contains(indexPath.item) else {
            return nil
        }

        // 缓存仅包含可见项目，数组下标并不等于数据源中的 item 索引。
        if let attributes = attributesList.first(where: { $0.indexPath == indexPath }) {
            return attributes
        }
        // UIKit 也可能查询屏幕外项目，使用相同的计算方式按需生成属性。
        return makeLayoutAttributes(for: indexPath, in: collectionView)
    }

    // 此方法返回 true 告诉集合视图在滚动时使其布局无效，这反过来又调用 prepareLayout()
    override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        return true
    }

}
