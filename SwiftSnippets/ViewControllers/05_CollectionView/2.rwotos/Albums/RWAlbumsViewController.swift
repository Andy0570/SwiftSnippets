//
//  RWAlbumsViewController.swift
//  SwiftSnippets
//
//  Created by huqilin on 2026/3/4.
//

import UIKit

/// Modern Collection Views with Compositional Layouts
///
/// Requirements: iOS 13.0
/// Reference: <https://www.raywenderlich.com/5436806-modern-collection-views-with-compositional-layouts>
class RWAlbumsViewController: UIViewController {
    static let sectionHeaderElementKind = "rwotos-section-header-element-kind"

    enum Section: String, CaseIterable {
        case featuredAlbums = "Featured Albums"
        case sharedAlbums = "Shared Albums"
        case myAlbums = "My Albums"
    }

    var dataSource: UICollectionViewDiffableDataSource<Section, RWAlbumItem>! = nil
    var albumsCollectionView: UICollectionView! = nil

    var baseURL: URL?

    convenience init(withAlbumsFromDirectory directory: URL) {
        self.init()
        baseURL = directory
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.title = "Your Albums"
        configureCollectionView()
        configureDataSource()
    }
}

extension RWAlbumsViewController {
    private func configureCollectionView() {
        let collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: generateLayout())
        view.addSubview(collectionView)
        collectionView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        collectionView.backgroundColor = .systemBackground
        collectionView.delegate = self
        collectionView.register(
            RWAlbumItemCell.self,
            forCellWithReuseIdentifier: RWAlbumItemCell.reuseIdentifer
        )
        collectionView.register(
            RWFeaturedAlbumItemCell.self,
            forCellWithReuseIdentifier: RWFeaturedAlbumItemCell.reuseIdentifer
        )
        collectionView.register(
            RWSharedAlbumItemCell.self,
            forCellWithReuseIdentifier: RWSharedAlbumItemCell.reuseIdentifer
        )
        collectionView.register(
            RWHeaderView.self,
            forSupplementaryViewOfKind: RWAlbumsViewController.sectionHeaderElementKind,
            withReuseIdentifier: RWHeaderView.reuseIdentifier
        )
        albumsCollectionView = collectionView
    }

    private func configureDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Section, RWAlbumItem>(collectionView: albumsCollectionView, cellProvider: {
            collectionView, indexPath, albumItem in

            let sectionType = Section.allCases[indexPath.section]
            switch sectionType {
                case .featuredAlbums:
                    guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: RWFeaturedAlbumItemCell.reuseIdentifer, for: indexPath) as? RWFeaturedAlbumItemCell else {
                        fatalError("Could not create new cell")
                    }

                    cell.featuredPhotoURL = albumItem.imageItems[0].thumbnailURL
                    cell.title = albumItem.albumTitle
                    cell.totalNumberOfImages = albumItem.imageItems.count
                    return cell
                case .sharedAlbums:
                    guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: RWSharedAlbumItemCell.reuseIdentifer, for: indexPath) as? RWSharedAlbumItemCell else {
                        fatalError("Could not create new cell")
                    }

                    cell.featuredPhotoURL = albumItem.imageItems[0].thumbnailURL
                    cell.title = albumItem.albumTitle
                    return cell
                case .myAlbums:
                    guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: RWAlbumItemCell.reuseIdentifer, for: indexPath) as? RWAlbumItemCell else {
                        fatalError("Could not create new cell")
                    }

                    cell.featuredPhotoURL = albumItem.imageItems[0].thumbnailURL
                    cell.title = albumItem.albumTitle
                    return cell
            }
        })

        dataSource.supplementaryViewProvider = { (collectionView: UICollectionView, kind: String, indexPath: IndexPath) -> UICollectionReusableView? in
            guard let supplementaryView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: RWHeaderView.reuseIdentifier, for: indexPath) as? RWHeaderView else {
                fatalError("Cannot create header view")
            }

            supplementaryView.label.text = Section.allCases[indexPath.section].rawValue
            return supplementaryView
        }

        let snapshot = snapshotForCurrentState()
        dataSource.apply(snapshot, animatingDifferences: false)
    }

    private func generateLayout() -> UICollectionViewLayout {
        let layout = UICollectionViewCompositionalLayout { (sectinIndex: Int, layoutEnvironment: NSCollectionLayoutEnvironment) -> NSCollectionLayoutSection? in
            let isWideView = layoutEnvironment.container.effectiveContentSize.width > 500

            let sectionLayoutKind = Section.allCases[sectinIndex]
            switch sectionLayoutKind {
                case .featuredAlbums:
                    return self.generateFeaturedAlbumsLayout(isWide: isWideView)
                case .sharedAlbums:
                    return self.generateSharedAlbumsLayout()
                case .myAlbums:
                    return self.generateMyAlbumsLayout(isWide: isWideView)
            }
        }
        return layout
    }

    // My Albums Layout
    private func generateMyAlbumsLayout(isWide: Bool) -> NSCollectionLayoutSection {
        // Item
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        item.contentInsets = NSDirectionalEdgeInsets(top: 2, leading: 2, bottom: 2, trailing: 2)

        // Group
        let groupHeight = NSCollectionLayoutDimension.fractionalWidth(isWide ? 0.25 : 0.5)
        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: groupHeight)
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitem: item, count: isWide ? 4 : 2)

        // Section Header
        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(44))
        let sectionHeader = NSCollectionLayoutBoundarySupplementaryItem(
            layoutSize: headerSize,
            elementKind: RWAlbumsViewController.sectionHeaderElementKind,
            alignment: .top
        )

        // Section
        let section = NSCollectionLayoutSection(group: group)
        section.boundarySupplementaryItems = [sectionHeader]

        return section
    }

    // Featured Albums Layout
    private func generateFeaturedAlbumsLayout(isWide: Bool) -> NSCollectionLayoutSection {
        // Item
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalWidth(2 / 3))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        // Show one item plus peek on narrow screens,
        // two items plus peek on wider screens
        let groupFractionalWidth = isWide ? 0.475 : 0.95
        let groupFractionalHeight: Float = isWide ? 1 / 3 : 2 / 3
        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(CGFloat(groupFractionalWidth)),
            heightDimension: .fractionalWidth(CGFloat(groupFractionalHeight))
        )
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitem: item, count: 1)
        group.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 5, bottom: 5, trailing: 5)

        // Section Header
        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(44))
        let sectionHeader = NSCollectionLayoutBoundarySupplementaryItem(
            layoutSize: headerSize,
            elementKind: RWAlbumsViewController.sectionHeaderElementKind,
            alignment: .top
        )

        // Section
        let section = NSCollectionLayoutSection(group: group)
        section.boundarySupplementaryItems = [sectionHeader]
        section.orthogonalScrollingBehavior = .groupPaging

        return section
    }

    // Shared Albums Layout
    private func generateSharedAlbumsLayout() -> NSCollectionLayoutSection {
        // Item
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalWidth(1.0))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        // Group
        let groupSize = NSCollectionLayoutSize(widthDimension: .absolute(140), heightDimension: .absolute(186))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitem: item, count: 1)
        group.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 5, bottom: 5, trailing: 5)

        // Section Header
        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(44))
        let sectionHeader = NSCollectionLayoutBoundarySupplementaryItem(
            layoutSize: headerSize,
            elementKind: RWAlbumsViewController.sectionHeaderElementKind,
            alignment: .top
        )

        // Section
        let section = NSCollectionLayoutSection(group: group)
        section.boundarySupplementaryItems = [sectionHeader]
        section.orthogonalScrollingBehavior = .groupPaging

        return section
    }

    private func snapshotForCurrentState() -> NSDiffableDataSourceSnapshot<Section, RWAlbumItem> {
        let allAlbums = albumsInBaseDirectory()
        let sharingSuggestions = Array(albumsInBaseDirectory().prefix(3))
        let sharedAlbums = Array(albumsInBaseDirectory().suffix(3))

        var snapshot = NSDiffableDataSourceSnapshot<Section, RWAlbumItem>()
        snapshot.appendSections([Section.featuredAlbums])
        snapshot.appendItems(sharingSuggestions)

        snapshot.appendSections([Section.sharedAlbums])
        snapshot.appendItems(sharedAlbums)

        snapshot.appendSections([Section.myAlbums])
        snapshot.appendItems(allAlbums)
        return snapshot
    }

    private func albumsInBaseDirectory() -> [RWAlbumItem] {
        guard let baseURL else {
            return []
        }

        do {
            return try FileManager.default.albumsAtURL(baseURL)
        } catch {
            printLog(error)
            return []
        }
    }
}

extension RWAlbumsViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let item = dataSource.itemIdentifier(for: indexPath) else {
            return
        }

        let albumDetailVC = RWAlbumDetailViewController(withPhotosFromDirectory: item.albumURL)
        navigationController?.pushViewController(albumDetailVC, animated: true)
    }
}
