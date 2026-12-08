//
//  ModernPlaylistViewController.swift
//  SwiftSnippets
//
//  Created by huqilin on 2026/12/4.
//

import UIKit

/// 使用 DiffableDataSourceKit 实现的现代化表格视图控制器
/// 展示了如何使用 BaseReorderableDiffableDataSource 和 DiffableTableAdapter 简化代码
final class ModernPlaylistViewController: UIViewController {

    // MARK: - UI Components
    let tableView = UITableView(frame: .zero, style: .grouped)
    
    // MARK: - Height Mode
    /// 控制行高模式：自动高度（Auto Layout）或闭包高度（固定/自定义逻辑）
    private enum HeightMode { case automatic, closure }
    private var heightMode: HeightMode = .automatic
    private lazy var heightModeControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Auto", "Closure"])
        sc.selectedSegmentIndex = 0
        sc.addTarget(self, action: #selector(onHeightModeChanged(_:)), for: .valueChanged)
        return sc
    }()
    
    // MARK: - Data
    let disneySongs = [
        SongItem(name: "Let It Go", artist: "Idina Menzel", image: "letitgo"),
        SongItem(name: "A Whole New World", artist: "Peabo Bryson and Regina Belle", image: "wholenewworld"),
        SongItem(name: "Reflection", artist: "Lea Salonga", image: "reflection")
    ]
    
    let popSongs = [
        SongItem(name: "Shape of You", artist: "Ed Sheeran", image: "shapeofyou"),
        SongItem(name: "Uptown Funk", artist: "Mark Ronson ft. Bruno Mars", image: "uptownfunk")
    ]
    
    // MARK: - DiffableDataSourceKit Components
    var dataSource: BaseReorderableDiffableDataSource<SongSection, SongItem>!
    var adapter: DiffableTableAdapter<SongSection, SongItem>!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        configureDataSource()
        // 默认开启自动高度模式
        configureHeightMode(.automatic)
        setupInitialData()
    }
    
    // MARK: - UI Setup
    // 自定义导航栏按钮
    private func setupNavigation() {
        let demoAction = UIAction(title: "Height", image: UIImage(systemName: "dog.circle")) { [weak self] _ in
            self?.presentHeightDemos()
        }
        let addAction = UIAction(title: "Add", image: UIImage(systemName: "plus.circle")) { [weak self] _ in
            self?.addSongButtonTapped()
        }
        let menu = UIMenu(children: [demoAction, addAction])
        let menuItem = UIBarButtonItem(image: UIImage(systemName: "ellipsis"), menu: menu)
        navigationItem.rightBarButtonItems = [menuItem, editButtonItem]
    }
    
    private func setupUI() {
        title = "Modern Playlist"
        view.backgroundColor = .systemBackground
        setupNavigation()
        // 在标题处加入高度模式切换 Segmented Control
        navigationItem.titleView = heightModeControl
        
        // tableView
        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        
        tableView.delegate = self
        
        // 注册单元格和 header view
        tableView.register(UITableViewHeaderFooterView.self, forHeaderFooterViewReuseIdentifier: "header")
        tableView.register(SongTableViewCell.self, forCellReuseIdentifier: SongTableViewCell.reuseIdentifier)
        tableView.register(NewSongTableViewCell.self, forCellReuseIdentifier: NewSongTableViewCell.reuseIdentifier)
        tableView.register(SwitchableSongTableViewCell.self, forCellReuseIdentifier: SwitchableSongTableViewCell.reuseIdentifier)
        // 新增完全自定义的卡片样式 cell
        tableView.register(CustomSongCardCell.self, forCellReuseIdentifier: CustomSongCardCell.reuseIdentifier)
        
        // 设置 tableHeaderView
        let header = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.size.width, height: 100))
        let titleLabel = UILabel(frame: header.bounds)
        titleLabel.text = "Modern Awesome Playlist"
        titleLabel.textAlignment = .center
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
        header.addSubview(titleLabel)
        tableView.tableHeaderView = header
    }
    
    // MARK: - DataSource Configuration
    private func configureDataSource() {
        /**
         // 系统原生方法
         dataSource = UITableViewDiffableDataSource(tableView: tableView, cellProvider: { tableView, indexPath, song -> UITableViewCell? in
             
             // 根据分区和数据返回不同类型的 cell
             // ...
             
             let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
             var configuration = cell.defaultContentConfiguration()
             configuration.text = song.name
             configuration.secondaryText = song.artist
             cell.contentConfiguration = configuration
             return cell
         })
         */
        
        // 使用 BaseReorderableDiffableDataSource 的工厂方法创建数据源
        dataSource = BaseReorderableDiffableDataSource.create(
            tableView: tableView,
            allowCrossSectionMove: false,
            allowReordering: true,
            enableLogging: true,
            cellBuilder: { [weak self] tableView, indexPath, song, section in
                guard let self else { return UITableViewCell() }
                
                // 根据不同的 section 返回不同类型的单元格
                switch section {
                    case .disney:
                        let cell = tableView.dequeueReusableCell(withIdentifier: SwitchableSongTableViewCell.reuseIdentifier, for: indexPath) as! SwitchableSongTableViewCell
                        cell.configure(with: song)
                        cell.delegate = self
                        return cell
                    case .pop:
                        let cell = tableView.dequeueReusableCell(withIdentifier: NewSongTableViewCell.reuseIdentifier, for: indexPath) as! NewSongTableViewCell
                        cell.configure(with: song)
                        return cell
                    case .favorites:
                        // 使用全新 CustomSongCardCell 演示高度控制
                        let cell = tableView.dequeueReusableCell(withIdentifier: CustomSongCardCell.reuseIdentifier, for: indexPath) as! CustomSongCardCell
                        cell.configure(with: song)
                        return cell
                    default:
                        return UITableViewCell()
                }
        })
        
        // 创建适配器以简化快照操作
        adapter = DiffableTableAdapter(tableView: tableView, dataSource: dataSource, enableLogging: true)
    }
    
    // MARK: - Height Mode Configuration
    /// 配置高度模式，并设置对应的表格属性与闭包
    private func configureHeightMode(_ mode: HeightMode) {
        heightMode = mode
        switch mode {
            case .automatic:
                // 由 Auto Layout 计算高度（需要单元格有完整的垂直约束）
                adapter.enableAutomaticDimension(estimatedRowHeight: 80)
                adapter.setHeightProviders(height: nil, estimated: nil)
                if adapter.enableLogging { print("[ModernVC] Height mode -> automatic") }
            case .closure:
                // 使用闭包提供固定/动态高度（更可控）
                tableView.rowHeight = 60
                tableView.estimatedRowHeight = 60
                adapter.setHeightProviders(height: { tableView, indexPath, song, section in
                    guard let section else { return 60 }
                    switch section {
                        case .favorites:
                            // 对卡片 cell 使用自定义首选高度逻辑
                            return CustomSongCardCell.preferredHeight(for: song)
                        case .disney:
                            return 60
                        case .pop:
                            return 72
                    }
                }, estimated: { tableView, indexPath, song, section in
                    // 估算高度与实际高度保持一致或给出略小的值以提升性能
                    guard let section else { return 60 }
                    switch section {
                        case .favorites:
                            return CustomSongCardCell.defaultHeight
                        case .disney:
                            return 60
                        case .pop:
                            return 72
                    }
                })
                if adapter.enableLogging { print("[ModernVC] Height mode -> closure") }
        }
        // 刷新以应用高度变化
        tableView.reloadData()
    }
    
    /// SegmentedControl 切换事件
    @objc private func onHeightModeChanged(_ sender: UISegmentedControl) {
        let mode: HeightMode = sender.selectedSegmentIndex == 0 ? .automatic : .closure
        configureHeightMode(mode)
    }
    
    // MARK: - Initial Data Setup
    private func setupInitialData() {
        /**
         // 系统原生方法
         // 1.创建一个空的 snapshot
         var snapshot = NSDiffableDataSourceSnapshot<SongSection, SongItem>()
         
         // 2.添加所有分区
         snapshot.appendSections(SongSection.allCases)
         
         // 3.在指定分区中添加歌曲
         snapshot.appendItems(disneySongs, toSection: .disney)
         snapshot.appendItems(popSongs, toSection: .pop)
         
         // 4.将 snapshot 应用到 dataSource
         dataSource.apply(snapshot, animatingDifferences: false)
         */
        
        // 使用适配器的便捷方法设置初始数据
        adapter.applyInitialSnapshot(
            sections: SongSection.allCases,
            itemsBySection: [
                .disney: disneySongs,
                .pop: popSongs,
                .favorites: []
            ],
            animatingDifferences: false
        )
    }
    
    // MARK: - Actions
    // `editButtonItem` 会自动触发 setEditing(_:animated:)
    override func setEditing(_ editing: Bool, animated: Bool) {
        super.setEditing(editing, animated: animated)
        // 将编辑状态同步到 tableView
        tableView.setEditing(editing, animated: animated)
    }
    
    @objc private func addSongButtonTapped() {
        let newSong = SongItem(name: "New Modern Song", artist: "Modern Artist", image: "newSong")
        // 使用适配器的便捷方法添加新歌曲
        adapter.append(newSong, to: .pop, animatingDifferences: true)
    }
    
    // MARK: - Height Change Demos
    /// Demo 示例 - 展示四种高度更新场景的菜单
    @objc private func presentHeightDemos() {
        let ac = UIAlertController(title: "Height Update Demos", message: "选择一种场景进行演示", preferredStyle: .actionSheet)
        ac.addAction(UIAlertAction(title: "自动高度：内容变更触发高度变化", style: .default, handler: { _ in
            self.demoAutomaticHeightContentChange()
        }))
        
        ac.addAction(UIAlertAction(title: "闭包高度：内容变更导致闭包高度不同", style: .default, handler: { _ in
            self.demoClosureHeightChange()
        }))
        
        ac.addAction(UIAlertAction(title: "模型哈希值变更：删除旧项+追加新项", style: .default, handler: { _ in
            self.demoIdentityChange()
        }))
        
        ac.addAction(UIAlertAction(title: "仅内容变更：reconfigure（高度不变）", style: .default, handler: { _ in
            self.demoReconfigureNoHeightChange()
        }))
        
        ac.addAction(UIAlertAction(title: "取消", style: .cancel))
        present(ac, animated: true)
    }
    
    /// 场景1：自动高度模式下，内容变更导致高度变化（例如 favorites 卡片 subtitle 变长）
    /// 示例中需要两次操作才能更新高度，详见注释
    private func demoAutomaticHeightContentChange() {
        guard heightMode == .automatic else {
            showSwiftMessageWithError("当前为闭包高度模式，请切换到自动高度模式！")
            return
        }
        
        var snapshot = adapter.dataSource.snapshot()
        let favorites = snapshot.itemIdentifiers(inSection: .favorites)
        if favorites.isEmpty {
            // 若没有收藏，则从 Disney 拿第一首并加入到 favorites，同时设置 isFavorite=true
            if let first = snapshot.itemIdentifiers(inSection: .disney).first {
                var updatedItem = first
                updatedItem.isFavorite = true
                snapshot.deleteItems([first]) // 删除旧项
                snapshot.appendItems([updatedItem], toSection: .favorites) // 增加新项
                //在自动高度模式里，插入/移动行时，UITableView会先用“预估高度”做动画，通常不会在同一次批处理里再做一次自动布局的二次测量以避免高度“跳变”。
                //因此你在“删除旧 + 追加新”（跨分区移动）后，新建的 Favorites 区 cell 会以 estimatedRowHeight 的值完成插入动画，很多情况下不会立即反映更长的多行文本带来的真实高度。这个时候页面看起来就像“只移动了分区，没变高度”。
                if adapter.enableLogging { print("[Demo] Automatic: moved one item to favorites with isFavorite=true; now reload to ensure height recalculation") }
                adapter.dataSource.apply(snapshot, animatingDifferences: true)
                
                showSwiftMessageWithSuccess("已更新内容以触发自动高度", body: "已将 Disney 的第一首歌曲移至 Favorites 并丰富其副标题，行高已在本次操作中变化。")
            } else {
                showSwiftMessageWithError("无可演示的歌曲", body: "请先添加或移动歌曲到 Favorites。")
            }
            return
        }
        
        // 取第一项，使其 isFavorite=true，以便 CustomSongCardCell 展示更丰富的内容（多行）
        var item = favorites[0]
        item.isFavorite = true
        
        // 根据文档最佳实践，当身份不变时，使用 reload 来更新内容并触发高度重新计算
        if adapter.enableLogging { print("[Demo] Automatic: reloading item to trigger height recalculation.") }
        // 此处调用 reload 才会更新高度
        adapter.reload(item)
                
        showSwiftMessageWithSuccess("已更新内容以触发自动高度", body: "Favorites 中第一项内容已加长，Auto Layout 自动计算行高。")
    }
    
    /// 场景2：闭包高度模式下，内容变更导致高度变化
    private func demoClosureHeightChange() {
        guard heightMode == .closure else {
            showSwiftMessageWithError("当前为自动高度模式，请切换到闭包高度模式！")
            return
        }
        
        var snapshot = adapter.dataSource.snapshot()
        let favorites = snapshot.itemIdentifiers(inSection: .favorites)
        if favorites.isEmpty {
            // 若没有收藏，则从 Pop 拿第一首加入到 favorites
            if let first = snapshot.itemIdentifiers(inSection: .pop).first {
                var updatedItem = first
                updatedItem.isFavorite = true
                snapshot.deleteItems([first]) // 删除旧项
                snapshot.appendItems([updatedItem], toSection: .favorites) // 增加新项
                adapter.dataSource.apply(snapshot, animatingDifferences: true)
                if adapter.enableLogging { print("[Demo] Closure: moved one item to favorites with isFavorite=true") }
            } else {
                showSwiftMessageWithError("无可演示的歌曲", body: "请先添加或移动歌曲到 Favorites。")
            }
            return
        }
        
        // 切换 isFavorite 以影响 CustomSongCardCell.preferredHeight(for:)
        var item = favorites[0]
        item.isFavorite.toggle()
        // SongItem 是一个 struct 且实现了 Hashable；根据项目文档，身份（哈希等同性）由 name/artist/image 决定，isFavorite 不参与身份。
        // 此时仅改变 isFavorite 并不需要「删除旧 + 追加新」，直接 reload 即可让闭包高度重新计算。
        // 使用 reload 使闭包高度重新计算
        adapter.reload(item, animatingDifferences: true)
        
        showSwiftMessageWithSuccess("已更新内容以触发闭包高度", body: "根据 isFavorite 的变化，preferredHeight 返回了不同的高度。")
    }
    
    /// 场景3：模型哈希值变更（修改 name 等），需删除旧项并追加新项到同一分区
    private func demoIdentityChange() {
        var snapshot = adapter.dataSource.snapshot()
        let disney = snapshot.itemIdentifiers(inSection: .disney)
        guard let targetItem = disney.first else {
            showSwiftMessageWithError("无可演示的歌曲", body: "Disney 分区为空。")
            return
        }
        
        var updatedItem = targetItem
        updatedItem.name = targetItem.name + UUID().uuidString
        snapshot.deleteItems([targetItem])
        snapshot.appendItems([updatedItem], toSection: .disney)
        adapter.dataSource.apply(snapshot, animatingDifferences: true)
        
        if adapter.enableLogging { print("[Demo] Identity change: replaced item with new name -> triggers new cell & height recompute if needed") }
        
        showSwiftMessageWithSuccess("已进行模型哈希值变更", body: "通过删除旧项并追加新项的方式替换了 Disney 中第一首歌。")
    }
    
    /// 场景4：仅内容变更但高度与类型不变，使用 reconfigure 提高性能
    private func demoReconfigureNoHeightChange() {
        // 选取 Pop 分区第一项，修改非身份字段（isFavorite），并使用 reconfigure
        let snapshot = adapter.dataSource.snapshot()
        let pop = snapshot.itemIdentifiers(inSection: .pop)
        guard var targetItem = pop.first else {
            showSwiftMessageWithError("无可演示的歌曲", body: "Pop 分区为空。")
            return
        }
        
        // 仅更新不会影响身份的字段，保证高度与类型不变
        targetItem.isFavorite.toggle()
        // 直接使用 reconfigure：保留现有 cell 实例，仅更新内容（不改变高度/类型）
        adapter.reconfigure(targetItem, animatingDifferences: true)
        
        if adapter.enableLogging { print("[Demo] Reconfigure: updated content without changing height/type for Pop item") }
        
        showSwiftMessageWithSuccess("已进行内容更新（reconfigure）", body: "Pop 第一项仅更新内容，不改变高度和类型。")
    }
}

// MARK: - UITableViewDelegate
extension ModernPlaylistViewController: UITableViewDelegate {
    /// 返回行高：根据当前高度模式选择 automaticDimension 或闭包提供的值
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        switch heightMode {
            case .automatic:
                return UITableView.automaticDimension
            case .closure:
                return adapter.heightForRow(at: indexPath) ?? tableView.rowHeight
        }
    }
    
    /// 返回预估行高：有助于提升滚动性能
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        switch heightMode {
            case .automatic:
                return tableView.estimatedRowHeight > 0 ? tableView.estimatedRowHeight : 80
            case .closure:
                return adapter.estimatedHeightForRow(at: indexPath) ?? tableView.estimatedRowHeight
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = tableView.dequeueReusableHeaderFooterView(withIdentifier: "header")
        
        // 使用适配器的便捷方法获取 section 标识符
        guard let sectionIdentifier = adapter.sectionIdentifier(at: section) else {
            return headerView
        }
        
        var configuration = headerView?.defaultContentConfiguration()
        configuration?.text = sectionIdentifier.rawValue
        configuration?.textProperties.font = .boldSystemFont(ofSize: 18)
        headerView?.contentConfiguration = configuration
        return headerView
    }
    
    // 定义当用户在 cell 上向左滑动时出现的操作按钮，例如「删除」操作
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        // 获取要删除的项目
        guard let item = dataSource.itemIdentifier(for: indexPath) else {
            return UISwipeActionsConfiguration()
        }
        
        // 创建删除操作
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] action, view, completion in
            guard let self else { return }
            
            // 使用适配器的便捷方法删除歌曲
            self.adapter.delete(item, animatingDifferences: true)
            completion(true)
        }
        
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        guard let currentItem = dataSource.itemIdentifier(for: indexPath) else {
            return
        }
        
        showSwiftMessageWithInfo(currentItem.name)
    }
}

// MARK: - SwitchableSongTableViewCellDelegate
extension ModernPlaylistViewController: SwitchableSongTableViewCellDelegate {
    func didChangeSwitchValue(for cell: SwitchableSongTableViewCell, isOn: Bool) {
        guard let indexPath = tableView.indexPath(for: cell),
                let song = dataSource.itemIdentifier(for: indexPath) else {
            return
        }
        
        // 使用适配器的便捷方法移动歌曲到不同的 section
        if isOn {
            adapter.move(song, to: .favorites, animatingDifferences: true)
        } else {
            adapter.move(song, to: .disney, animatingDifferences: true)
        }
    }
}
