//
//  SSCircularCollectionViewController.swift
//  SwiftSnippets
//
//  Created by huqilin on 2026/11/9.
//

import UIKit

/// UICollectionView Custom Layout Tutorial: A Spinning Wheel
///
/// Reference: <https://www.kodeco.com/1702-uicollectionview-custom-layout-tutorial-a-spinning-wheel>
final class SSCircularCollectionViewController: UIViewController {
    // MARK: - Controls
    private var collectionView: UICollectionView!

    // SSCircular is copied as a folder so its resources stay together in the app bundle.
    private let images: [String] = Bundle.main.paths(forResourcesOfType: "png", inDirectory: "SSCircular").sorted()

    override func viewDidLoad() {
        super.viewDidLoad()

        setupView()
    }

    // MARK: - Private
    private func setupView() {
        view.backgroundColor = .systemBackground

        // collectionView
        
        // let flowLayout = UICollectionViewFlowLayout()
        // flowLayout.itemSize = CGSize(width: 133, height: 173)
        let circularLayout = SSCircularCollectionViewLayout()
        
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: circularLayout)

        let imageView = UIImageView(image: UIImage(named: "background_rwdevcon"))
        imageView.contentMode = .scaleAspectFill
        collectionView.backgroundView = imageView
        // collectionView.backgroundColor = .white

        collectionView.showsHorizontalScrollIndicator = false
        collectionView.showsVerticalScrollIndicator = false
        collectionView.register(
            SSCircularCollectionViewCell.self,
            forCellWithReuseIdentifier: SSCircularCollectionViewCell.reuseIdentifier
        )

        collectionView.dataSource = self
        collectionView.delegate = self
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
        }

        printLog(images)
    }
}

extension SSCircularCollectionViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return images.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: SSCircularCollectionViewCell.reuseIdentifier, for: indexPath) as? SSCircularCollectionViewCell else {
            fatalError("Unable to Dequeue Cell: SSCircularCollectionViewCell")
        }
        cell.imagePath = images[indexPath.item]
        return cell
    }
}

extension SSCircularCollectionViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let currentImageName = (images[indexPath.item] as NSString).lastPathComponent
        showSwiftMessageWithInfo(currentImageName)
    }
}
