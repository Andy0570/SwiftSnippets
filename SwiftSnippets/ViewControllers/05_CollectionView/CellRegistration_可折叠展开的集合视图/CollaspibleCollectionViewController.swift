//
//  CollaspibleCollectionViewController.swift
//  SwiftSnippets
//
//  Created by huqilin on 2025/10/17.
//

import UIKit

// 支持父-子关系的数据模型
private struct Item: Hashable {
    let id = UUID()
    let title: String
    let subItems: [Item]
}

/// 可折叠展开的集合视图
///
/// Requirements: iOS 14.0
/// Reference: <https://www.swiftjectivec.com/collapsable-collectionview/>
final class CollaspibleCollectionViewController: UIViewController {
    private let data: [Item] = {
        return [
            Item(title: "Programming Languages", subItems: [Item(title: "Swift", subItems: []),
                                                            Item(title: "C++", subItems: []),
                                                            Item(title: "C#", subItems: [])])
        ]
    }()
    
    // 类型别名，建议把任何可区别的数据源类型化，以保证可读性。
    private typealias DataSource = UICollectionViewDiffableDataSource<Int, Item>

    private lazy var dataSource: DataSource = makeDataSource()

    private lazy var collectionView: UICollectionView = {
        let listConfiguration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
        let layout = UICollectionViewCompositionalLayout.list(using: listConfiguration)
        let collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: layout)
        collectionView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        collectionView.backgroundColor = .systemGroupedBackground
        return collectionView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        view.addSubview(collectionView)
        collectionView.frame = view.bounds
        applySnapshot(animatingDifferences: false)
    }

    private func makeDataSource() -> DataSource {
        // 注册重用 cell：header cell
        let parentItemCellRegistration = UICollectionView.CellRegistration<UICollectionViewListCell, Item> {
            cell, _, model in
            var contentConfiguration = cell.defaultContentConfiguration()
            contentConfiguration.text = model.title
            contentConfiguration.textProperties.font = .preferredFont(forTextStyle: .headline)
            cell.contentConfiguration = contentConfiguration

            let disclosureOptions = UICellAccessory.OutlineDisclosureOptions(style: .header)
            cell.accessories = [.outlineDisclosure(options: disclosureOptions)]
        }

        // 注册重用 cell：item cell
        let subItemsCellRegistration = UICollectionView.CellRegistration<UICollectionViewListCell, Item> {
            cell, _, model in
            var contentConfiguration = cell.defaultContentConfiguration()
            contentConfiguration.text = model.title
            contentConfiguration.textProperties.font = .preferredFont(forTextStyle: .subheadline)
            contentConfiguration.textProperties.color = .label
            cell.contentConfiguration = contentConfiguration

            // 箭头指示器
            let disclosureOptions = UICellAccessory.disclosureIndicator()
            cell.accessories = [disclosureOptions]
        }

        // 创建 diffable 数据源，我们检查 model，以确定它是一个父类还是一个子类。根据结果返回正确的 cell 配置并创建 cell。
        let dataSource = DataSource(collectionView: collectionView) { collectionView, indexPath, model in
            let configType = model.subItems.isEmpty ? subItemsCellRegistration : parentItemCellRegistration
            return collectionView.dequeueConfiguredReusableCell(using: configType, for: indexPath, item: model)
        }
        return dataSource
    }

    private func applySnapshot(animatingDifferences: Bool = true) {
        let firstParentItem = data.first!
        let subItems = data.first!.subItems

        // 创建数据源
        var snapshot = NSDiffableDataSourceSectionSnapshot<Item>()
        // 添加第一段 section
        snapshot.append([firstParentItem], to: nil)
        // 填充该 section 部分内容
        snapshot.append(subItems, to: firstParentItem)
        // 应用快照
        dataSource.apply(snapshot, to: 0, animatingDifferences: animatingDifferences)
    }
}
