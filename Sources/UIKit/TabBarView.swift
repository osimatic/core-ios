//
//  TabBarView.swift
//  OsimaticCoreIos
//
//  Copyright © 2026 Osimatic. All rights reserved.
//

import UIKit

/// Barre d'onglets horizontale à répartition égale, avec un soulignement sous l'onglet sélectionné.
/// Les couleurs sont fournies par l'application, voir https://developer.apple.com/documentation/uikit/uistackview
public final class TabBarView: UIView {
	/// Couleur du texte et du soulignement de l'onglet sélectionné
	public var selectedColor: UIColor = .white {
		didSet { updateSelection() }
	}

	/// Couleur du texte des onglets non sélectionnés
	public var unselectedColor: UIColor = UIColor.white.withAlphaComponent(0.8) {
		didSet { updateSelection() }
	}

	/// Index de l'onglet sélectionné
	public private(set) var selectedIndex: Int = 0

	/// Appelée avec l'index de l'onglet quand l'utilisateur le touche
	public var onSelect: ((Int) -> Void)?

	private var buttons: [UIButton] = []
	private var underlines: [UIView] = []

	/// Crée une barre avec un onglet par titre, dans l'ordre fourni
	public init(titles: [String]) {
		super.init(frame: .zero)

		let stack = UIStackView()
		stack.axis = .horizontal
		stack.distribution = .fillEqually
		stack.translatesAutoresizingMaskIntoConstraints = false
		addSubview(stack)
		NSLayoutConstraint.activate([
			stack.topAnchor.constraint(equalTo: topAnchor),
			stack.leadingAnchor.constraint(equalTo: leadingAnchor),
			stack.trailingAnchor.constraint(equalTo: trailingAnchor),
			stack.bottomAnchor.constraint(equalTo: bottomAnchor),
		])

		for (index, title) in titles.enumerated() {
			let itemView = UIView()

			let button = UIButton(type: .system)
			button.setTitle(title, for: .normal)
			button.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
			button.tag = index
			button.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)
			button.translatesAutoresizingMaskIntoConstraints = false
			itemView.addSubview(button)

			let underline = UIView()
			underline.translatesAutoresizingMaskIntoConstraints = false
			itemView.addSubview(underline)

			NSLayoutConstraint.activate([
				button.topAnchor.constraint(equalTo: itemView.topAnchor),
				button.leadingAnchor.constraint(equalTo: itemView.leadingAnchor),
				button.trailingAnchor.constraint(equalTo: itemView.trailingAnchor),
				button.bottomAnchor.constraint(equalTo: underline.topAnchor),
				underline.leadingAnchor.constraint(equalTo: itemView.leadingAnchor),
				underline.trailingAnchor.constraint(equalTo: itemView.trailingAnchor),
				underline.bottomAnchor.constraint(equalTo: itemView.bottomAnchor),
				underline.heightAnchor.constraint(equalToConstant: 2),
			])

			buttons.append(button)
			underlines.append(underline)
			stack.addArrangedSubview(itemView)
		}
		updateSelection()
	}

	@available(*, unavailable)
	required init?(coder aDecoder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	/// Sélectionne l'onglet d'index donné, sans appeler onSelect
	public func setSelectedIndex(_ index: Int) {
		selectedIndex = index
		updateSelection()
	}

	private func updateSelection() {
		for (index, button) in buttons.enumerated() {
			let isSelected = index == selectedIndex
			button.tintColor = isSelected ? selectedColor : unselectedColor
			underlines[index].backgroundColor = isSelected ? selectedColor : .clear
		}
	}

	@objc private func buttonTapped(_ sender: UIButton) {
		setSelectedIndex(sender.tag)
		onSelect?(sender.tag)
	}
}
