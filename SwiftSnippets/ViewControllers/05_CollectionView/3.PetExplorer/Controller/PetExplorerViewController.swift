//
//  PetExplorerViewController.swift
//  SwiftSnippets
//
//  Created by huqilin on 2026/12/3.
//

import UIKit

/// iOS 14 Tutorial: UICollectionView List
///
/// Requirements: iOS 14.0
/// Reference: <https://www.kodeco.com/16906182-ios-14-tutorial-uicollectionview-list>
final class PetExplorerViewController: UICollectionViewController {
    // MARK: - Types
    enum Section: Int, CaseIterable, Hashable {
        case availablePets
        case adoptedPets
    }
    private typealias DataSource = UICollectionViewDiffableDataSource<Section, PetExploreItem>
    
    // MARK: - Properties
    private lazy var dataSource = makeDataSource()
    private var adoptions = Set<Pet>()
    
    // MARK: - Life Cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationItem.title = "Pet Explorer"
        configureLayout()
        applyInitialSnapshots()
    }
    
    
    // MARK: - Functions
    private func configureLayout() {
        /**
        let configuration = UICollectionLayoutListConfiguration(appearance: .grouped)
        collectionView.collectionViewLayout = UICollectionViewCompositionalLayout.list(using: configuration)
         */
        
        // 为每个 Section 分别配置 layout
        collectionView.collectionViewLayout = UICollectionViewCompositionalLayout(sectionProvider: { (sectionIndex: Int, layoutEnvironment: NSCollectionLayoutEnvironment) -> NSCollectionLayoutSection in
            let configuration = UICollectionLayoutListConfiguration(appearance: .grouped)
            return NSCollectionLayoutSection.list(using: configuration, layoutEnvironment: layoutEnvironment)
        })
    }
    
    private func makeDataSource() -> DataSource {
        let categoryCellRegistration = categoryCellRegistration()
        let petCellRegistration = petCellRegistration()
        let adoptedCellRegistration = adoptedCellRegistration()
        
        return DataSource(collectionView: collectionView) { collectionView, indexPath, item -> UICollectionViewCell? in
            if item.pet != nil {
                guard let section = Section(rawValue: indexPath.section) else {
                    return nil
                }
                switch section {
                    case .availablePets:
                        // Pet Cell
                        return collectionView.dequeueConfiguredReusableCell(using: petCellRegistration, for: indexPath, item: item)
                    case .adoptedPets:
                        // Adopted Cell
                        return collectionView.dequeueConfiguredReusableCell(using: adoptedCellRegistration, for: indexPath, item: item)
                }
            } else {
                // Category Cell
                return collectionView.dequeueConfiguredReusableCell(using: categoryCellRegistration, for: indexPath, item: item)
            }
        }
    }
    
    private func applyInitialSnapshots() {
        var snapshot = NSDiffableDataSourceSnapshot<Section, PetExploreItem>()
        snapshot.appendSections(Section.allCases)
        dataSource.apply(snapshot, animatingDifferences: false)
        
        var categorySnapshot = NSDiffableDataSourceSectionSnapshot<PetExploreItem>()
        for category in Pet.Category.allCases {
            let categoryItem = PetExploreItem(title: String(describing: category))
            categorySnapshot.append([categoryItem])
            let petItems = category.pets.map { PetExploreItem(pet: $0, title: $0.name) }
            categorySnapshot.append(petItems, to: categoryItem)
        }
        dataSource.apply(categorySnapshot, to: .availablePets, animatingDifferences: false)
    }
    
    private func updateDataSource(for pet: Pet) {
        var snapshot = dataSource.snapshot()
        let items = snapshot.itemIdentifiers
        let petItem = items.first { item in
            item.pet == pet
        }
        if let petItem {
            snapshot.reloadItems([petItem])
            dataSource.apply(snapshot, animatingDifferences: true)
        }
    }
}

// MARK: - CollectionView Cells
extension PetExplorerViewController {
    private func categoryCellRegistration() -> UICollectionView.CellRegistration<UICollectionViewListCell, PetExploreItem> {
        return .init { cell, indexPath, item in
            var configuration = cell.defaultContentConfiguration()
            configuration.text = item.title
            cell.contentConfiguration = configuration
            let options = UICellAccessory.OutlineDisclosureOptions(style: .header)
            let disclosureAccessory = UICellAccessory.outlineDisclosure(options: options)
            cell.accessories = [disclosureAccessory]
        }
    }
    
    private func petCellRegistration() -> UICollectionView.CellRegistration<UICollectionViewListCell, PetExploreItem> {
        return .init { cell, indexPath, item in
            guard let pet = item.pet else {
                return
            }
            var configuration = cell.defaultContentConfiguration()
            configuration.text = pet.name
            configuration.secondaryText = "\(pet.age) years old"
            configuration.image = UIImage(named: pet.imageName)
            configuration.imageProperties.maximumSize = CGSize(width: 40, height: 40)
            cell.contentConfiguration = configuration
            cell.accessories = [UICellAccessory.disclosureIndicator()]
            // 如果当前宠物已被领养，则为Cell设置蓝色背景
            if self.adoptions.contains(pet) {
                var backgroundConfig = UIBackgroundConfiguration.listPlainCell()
                backgroundConfig.backgroundColor = .systemBlue
                backgroundConfig.cornerRadius = 5
                backgroundConfig.backgroundInsets = NSDirectionalEdgeInsets(top: 5, leading: 5, bottom: 5, trailing: 5)
                cell.backgroundConfiguration = backgroundConfig
            }
        }
    }
    
    private func adoptedCellRegistration() -> UICollectionView.CellRegistration<UICollectionViewListCell, PetExploreItem> {
        return .init { cell, indexPath, item in
            guard let pet = item.pet else {
                return
            }
            var configuration = cell.defaultContentConfiguration()
            configuration.text = "Your pet: \(pet.name)"
            configuration.secondaryText = "\(pet.age) years old"
            configuration.image = UIImage(named: pet.imageName)
            configuration.imageProperties.maximumSize = CGSize(width: 40, height: 40)
            cell.contentConfiguration = configuration
            cell.accessories = [UICellAccessory.disclosureIndicator()]
        }
    }
}

// MARK: - UICollectionViewDelegate
extension PetExplorerViewController {
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let item = dataSource.itemIdentifier(for: indexPath) else {
            collectionView.deselectItem(at: indexPath, animated: true)
            return
        }
        guard let pet = item.pet else {
            return
        }
        pushDetailForPet(pet, withAdoptionStatus: adoptions.contains(pet))
    }
    
    private func pushDetailForPet(_ pet: Pet, withAdoptionStatus isAdopted: Bool) {
        let petDetailViewController = PetDetailViewController(pet: pet)
        petDetailViewController.delegate = self
        petDetailViewController.isAdopted = isAdopted
        navigationController?.pushViewController(petDetailViewController, animated: true)
    }
}

// MARK: - PetDetailViewControllerDelegate
extension PetExplorerViewController: PetDetailViewControllerDelegate {
    func petDetailViewController(_ petDetailViewController: PetDetailViewController, didAdoptPet pet: Pet) {
        adoptions.insert(pet)
        
        // 将当前领养的宠物添加到独立的 Section Snapshot 中
        var adoptedPetsSnapshot = dataSource.snapshot(for: .adoptedPets)
        let newItem = PetExploreItem(pet: pet, title: pet.name)
        adoptedPetsSnapshot.append([newItem])
        dataSource.apply(adoptedPetsSnapshot, to: .adoptedPets, animatingDifferences: true)
        
        // 刷新 Section.availablePets 中当前被领养的宠物
        updateDataSource(for: pet)
    }
}
