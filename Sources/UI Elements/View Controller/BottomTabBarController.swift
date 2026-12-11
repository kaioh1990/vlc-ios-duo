/*****************************************************************************
 * BottomTabBarController.swift
 * VLC for iOS
 *****************************************************************************
 * Copyright (c) 2025 VideoLAN. All rights reserved.
 * $Id$
 *
 * Authors: Diogo Simao Marques <dogo@videolabs.io>
 *
 * Refer to the COPYING file of the official project for license.
 *****************************************************************************/

@objc(VLCBottomTabBarController)
class BottomTabBarController: UITabBarController {
    // MARK: - Properties

    @objc lazy var bottomBar: UITabBar = {
        let bottomBar = UITabBar()
        bottomBar.translatesAutoresizingMaskIntoConstraints = false
        return bottomBar
    }()

    var isBottomBarActive: Bool {
        return false
    }

    var tabBarHeightConstraint: NSLayoutConstraint?

    @objc weak var editToolbarView: EditToolbar?

    @objc var miniPlayerBottomAnchor: NSLayoutYAxisAnchor {
        if isTabBarShownAlongBottom {
            return tabBar.topAnchor
        }
        return view.safeAreaLayoutGuide.bottomAnchor
    }

    @objc var onMiniPlayerAnchorChange: (() -> Void)?

    private var isTabBarShownAlongBottom: Bool {
        return !tabBar.isHidden
            && tabBar.frame.width > tabBar.frame.height
            && tabBar.frame.minY > view.bounds.midY
    }

    private var isTabBarCurrentlyAlongBottom = false

    open override var preferredStatusBarStyle: UIStatusBarStyle {
        return PresentationTheme.current.colors.statusBarStyle
    }

    // MARK: - Init

    override func viewDidLoad() {
        super.viewDidLoad()

        if #available(iOS 18.0, *) {
            // iOS decides where the tab bar goes (bottom bar, or the floating side bar on a
            // wide screen such as the unfolded iPhone Duo); VLC's legacy bar styling is
            // skipped on iOS 18+ so the system bar can draw its items (see TabBarCoordinator).
            return
        }

        guard isBottomBarActive else {
            return
        }

        tabBar.isHidden = true
        bottomBar.items = tabBar.items
        bottomBar.selectedItem = tabBar.selectedItem

        view.addSubview(bottomBar)
        let heightConstraint = bottomBar.heightAnchor.constraint(equalToConstant: 1)
        tabBarHeightConstraint = heightConstraint

        NSLayoutConstraint.activate([
            bottomBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomBar.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            heightConstraint
        ])
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()

        guard isBottomBarActive else {
            return
        }

        bottomBar.items = tabBar.items
        bottomBar.selectedItem = tabBar.selectedItem
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        if #available(iOS 18.0, *) {
            let isBottom = isTabBarShownAlongBottom
            if isBottom != isTabBarCurrentlyAlongBottom {
                isTabBarCurrentlyAlongBottom = isBottom
                onMiniPlayerAnchorChange?()
            }
            return
        }

        guard isBottomBarActive else {
            return
        }

        let height = bottomBar.intrinsicContentSize.height
        tabBarHeightConstraint?.constant = height
    }

    // MARK: - Helpers

    func editToolBar() -> EditToolbar? {
        if #available(iOS 18.0, *) {
            return editToolbarView
        }

        return tabBar.subviews.filter() { $0 is EditToolbar }.first as? EditToolbar
    }

    func displayEditToolbar(with model: MediaLibraryBaseModel) {
        guard let editToolbar = editToolBar() else {
            return
        }

        editToolbar.superview?.bringSubviewToFront(editToolbar)
        editToolbar.updateEditToolbar(for: model)
        editToolbar.isHidden = false
    }

    func hideEditToolbar() {
        guard let editToolbar = editToolBar() else {
            return
        }

        editToolbar.isHidden = true
    }
}
