import UIKit

// MARK: - Shared Product Surface

private func expansionLabel(
  _ text: String, size: CGFloat = 12, color: UIColor = .white, weight: UIFont.Weight = .bold
) -> UILabel {
  let label = UILabel()
  label.text = text
  label.textColor = color
  label.font = UIFont.systemFont(ofSize: size, weight: weight)
  label.numberOfLines = 0
  return label
}

private func expansionButton(_ title: String, color: UIColor = Theme.mint) -> UIButton {
  let button = UIButton(type: .system)
  button.setTitle(title, for: .normal)
  button.setTitleColor(color == Theme.mint ? Theme.ink : .white, for: .normal)
  button.backgroundColor = color
  button.layer.cornerRadius = 13
  button.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .black)
  button.translatesAutoresizingMaskIntoConstraints = false
  button.accessibilityTraits = .button
  return button
}

private final class JourneyMetricView: UIView {
  init(title: String, value: String, accent: UIColor) {
    super.init(frame: .zero)
    backgroundColor = Theme.panel.withAlphaComponent(0.82)
    layer.cornerRadius = 12
    layer.borderWidth = 1
    layer.borderColor = accent.withAlphaComponent(0.22).cgColor
    heightAnchor.constraint(equalToConstant: 54).isActive = true
    let valueLabel = expansionLabel(value, size: 17, color: accent, weight: .black)
    valueLabel.translatesAutoresizingMaskIntoConstraints = false
    addSubview(valueLabel)
    let titleLabel = expansionLabel(title, size: 8, color: Theme.muted, weight: .bold)
    titleLabel.translatesAutoresizingMaskIntoConstraints = false
    addSubview(titleLabel)
    NSLayoutConstraint.activate([
      valueLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
      valueLabel.topAnchor.constraint(equalTo: topAnchor, constant: 7),
      titleLabel.leadingAnchor.constraint(equalTo: valueLabel.leadingAnchor),
      titleLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 1),
      titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
    ])
  }
  required init?(coder: NSCoder) { fatalError() }
}

private final class MechanicBadgeView: UIView {
  init(mechanic: NovelMechanic, compact: Bool = false) {
    super.init(frame: .zero)
    backgroundColor = mechanic.tint.withAlphaComponent(0.12)
    layer.cornerRadius = compact ? 7 : 10
    layer.borderWidth = 1
    layer.borderColor = mechanic.tint.withAlphaComponent(0.34).cgColor
    let label = expansionLabel(
      mechanic.shortLabel, size: compact ? 8 : 9, color: mechanic.tint, weight: .black)
    label.textAlignment = .center
    label.translatesAutoresizingMaskIntoConstraints = false
    addSubview(label)
    NSLayoutConstraint.activate([
      label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
      label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
      label.topAnchor.constraint(equalTo: topAnchor, constant: 6),
      label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),
    ])
  }
  required init?(coder: NSCoder) { fatalError() }
}

private final class WorldJourneyCardView: UIControl {
  let worldIndex: Int
  private let accent: UIColor
  private let progress = UIProgressView(progressViewStyle: .default)
  var onActivate: (() -> Void)?
  init(card: WorldJourneyCard) {
    worldIndex = card.world.id.rawValue
    accent = card.world.color
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    backgroundColor = card.isUnlocked ? Theme.panel : Theme.panel.withAlphaComponent(0.46)
    layer.cornerRadius = 18
    layer.borderWidth = 1
    layer.borderColor = card.isUnlocked ? accent.withAlphaComponent(0.4).cgColor : Theme.dim.cgColor
    isUserInteractionEnabled = card.isUnlocked
    alpha = card.isUnlocked ? 1 : 0.68
    heightAnchor.constraint(equalToConstant: 246).isActive = true
    let number = expansionLabel(
      String(format: "WORLD %02d", worldIndex + 1), size: 10, color: accent, weight: .black)
    number.translatesAutoresizingMaskIntoConstraints = false
    addSubview(number)
    let title = expansionLabel(card.world.title, size: 22, color: .white, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    addSubview(title)
    let tagline = expansionLabel(card.world.tagline, size: 11, color: Theme.muted, weight: .medium)
    tagline.translatesAutoresizingMaskIntoConstraints = false
    addSubview(tagline)
    let stars = expansionLabel("\(card.stars) STARS", size: 10, color: Theme.gold, weight: .black)
    stars.translatesAutoresizingMaskIntoConstraints = false
    addSubview(stars)
    let percent = expansionLabel(card.progressText, size: 9, color: Theme.muted, weight: .bold)
    percent.translatesAutoresizingMaskIntoConstraints = false
    addSubview(percent)
    progress.progressTintColor = accent
    progress.trackTintColor = Theme.dim.withAlphaComponent(0.45)
    progress.progress = Float(card.progress)
    progress.translatesAutoresizingMaskIntoConstraints = false
    addSubview(progress)
    let badges = UIStackView()
    badges.axis = .horizontal
    badges.spacing = 6
    badges.translatesAutoresizingMaskIntoConstraints = false
    addSubview(badges)
    for mechanic in card.discoveredMechanics.prefix(3) {
      badges.addArrangedSubview(MechanicBadgeView(mechanic: mechanic, compact: true))
    }
    let launch = expansionLabel(
      card.isUnlocked ? "OPEN CHAPTER  ›" : "CLEAR PREVIOUS WORLD", size: 9,
      color: card.isUnlocked ? accent : Theme.dim, weight: .black)
    launch.translatesAutoresizingMaskIntoConstraints = false
    addSubview(launch)
    NSLayoutConstraint.activate([
      number.topAnchor.constraint(equalTo: topAnchor, constant: 16),
      number.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 18),
      title.topAnchor.constraint(equalTo: number.bottomAnchor, constant: 8),
      title.leadingAnchor.constraint(equalTo: number.leadingAnchor),
      tagline.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 4),
      tagline.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      stars.topAnchor.constraint(equalTo: tagline.bottomAnchor, constant: 18),
      stars.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      percent.centerYAnchor.constraint(equalTo: stars.centerYAnchor),
      percent.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -18),
      progress.topAnchor.constraint(equalTo: stars.bottomAnchor, constant: 7),
      progress.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      progress.trailingAnchor.constraint(equalTo: percent.trailingAnchor),
      badges.topAnchor.constraint(equalTo: progress.bottomAnchor, constant: 17),
      badges.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      badges.heightAnchor.constraint(equalToConstant: 26),
      launch.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -18),
      launch.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -18),
    ])
    addTarget(self, action: #selector(pressed), for: .touchUpInside)
  }
  required init?(coder: NSCoder) { fatalError() }
  @objc private func pressed() { onActivate?() }
  override var isHighlighted: Bool {
    didSet { alpha = isHighlighted ? 0.76 : (isUserInteractionEnabled ? 1 : 0.68) }
  }
}

final class WorldJourneyViewController: UIViewController {
  var onLaunchWorld: ((Int) -> Void)?
  private let scroll = UIScrollView()
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink
    build()
  }
  private func build() {
    let heading = expansionLabel("WORLD JOURNEY", size: 26, color: .white, weight: .black)
    heading.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(heading)
    let sub = expansionLabel(
      "MAP THE PLANETARY ARCHIVE", size: 10, color: Theme.mint, weight: .black)
    sub.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(sub)
    let close = expansionButton("CLOSE", color: Theme.panel)
    close.addTarget(self, action: #selector(closePressed), for: .touchUpInside)
    view.addSubview(close)
    let metrics = UIStackView()
    metrics.axis = .horizontal
    metrics.spacing = 8
    metrics.distribution = .fillEqually
    metrics.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(metrics)
    let progress = ProgressStore()
    let cards = WorldJourneyFactory.cards(progress: progress)
    let totalStars = cards.reduce(0) { $0 + $1.stars }
    metrics.addArrangedSubview(
      JourneyMetricView(title: "STARS", value: "\(totalStars)", accent: Theme.gold))
    metrics.addArrangedSubview(
      JourneyMetricView(title: "RANK", value: "\(OrbitEconomy.shared.rank)", accent: Theme.mint))
    metrics.addArrangedSubview(
      JourneyMetricView(title: "DUST", value: "\(OrbitEconomy.shared.dust)", accent: Theme.coral))
    scroll.translatesAutoresizingMaskIntoConstraints = false
    scroll.showsVerticalScrollIndicator = false
    view.addSubview(scroll)
    let stack = UIStackView()
    stack.axis = .vertical
    stack.spacing = 14
    stack.translatesAutoresizingMaskIntoConstraints = false
    scroll.addSubview(stack)
    for card in cards {
      let item = WorldJourneyCardView(card: card)
      item.onActivate = { [weak self] in self?.onLaunchWorld?(card.world.id.rawValue) }
      stack.addArrangedSubview(item)
    }
    let contracts = expansionButton("OPEN CONTRACT BOARD", color: Theme.panel)
    contracts.addTarget(self, action: #selector(contractPressed), for: .touchUpInside)
    view.addSubview(contracts)
    NSLayoutConstraint.activate([
      heading.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 22),
      heading.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      sub.topAnchor.constraint(equalTo: heading.bottomAnchor, constant: 5),
      sub.leadingAnchor.constraint(equalTo: heading.leadingAnchor),
      close.centerYAnchor.constraint(equalTo: heading.centerYAnchor),
      close.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      close.widthAnchor.constraint(equalToConstant: 82),
      close.heightAnchor.constraint(equalToConstant: 36),
      metrics.topAnchor.constraint(equalTo: sub.bottomAnchor, constant: 18),
      metrics.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
      metrics.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      scroll.topAnchor.constraint(equalTo: metrics.bottomAnchor, constant: 16),
      scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
      scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      scroll.bottomAnchor.constraint(equalTo: contracts.topAnchor, constant: -12),
      stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
      stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
      stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
      stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
      stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
      contracts.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      contracts.bottomAnchor.constraint(
        equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
      contracts.widthAnchor.constraint(equalToConstant: 220),
      contracts.heightAnchor.constraint(equalToConstant: 44),
    ])
  }
  @objc private func closePressed() { dismiss(animated: true) }
  @objc private func contractPressed() {
    let controller = ContractBoardViewController()
    present(controller, animated: true)
  }
}

final class RelicHangarViewController: UIViewController {
  private var equipped: RelicID?
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink
    equipped = RelicStore.shared.equipped
    build()
  }
  private func build() {
    let title = expansionLabel("RELIC HANGAR", size: 26, color: .white, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(title)
    let sub = expansionLabel(
      "EQUIP ONE RULE-BENDING ARTIFACT", size: 10, color: Theme.gold, weight: .black)
    sub.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(sub)
    let close = expansionButton("CLOSE", color: Theme.panel)
    close.addTarget(self, action: #selector(closePressed), for: .touchUpInside)
    view.addSubview(close)
    let scroll = UIScrollView()
    scroll.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(scroll)
    let stack = UIStackView()
    stack.axis = .vertical
    stack.spacing = 10
    stack.translatesAutoresizingMaskIntoConstraints = false
    scroll.addSubview(stack)
    for relic in RelicID.allCases {
      let row = RelicRowView(
        relic: relic, owned: RelicStore.shared.has(relic), equipped: equipped == relic)
      row.onEquip = { [weak self] relic in self?.equip(relic) }
      stack.addArrangedSubview(row)
    }
    NSLayoutConstraint.activate([
      title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 22),
      title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      sub.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 5),
      sub.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      close.centerYAnchor.constraint(equalTo: title.centerYAnchor),
      close.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      close.widthAnchor.constraint(equalToConstant: 82),
      close.heightAnchor.constraint(equalToConstant: 36),
      scroll.topAnchor.constraint(equalTo: sub.bottomAnchor, constant: 20),
      scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
      scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18),
      stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
      stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
      stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
      stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
      stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
    ])
  }
  private func equip(_ relic: RelicID) {
    guard RelicStore.shared.has(relic) else { return }
    equipped = relic
    RelicStore.shared.equip(relic)
    Soundscape.shared.play(.achievement)
    view.window?.rootViewController?.view.setNeedsLayout()
    dismiss(animated: true)
  }
  @objc private func closePressed() { dismiss(animated: true) }
}

private final class RelicRowView: UIControl {
  let relic: RelicID
  var onEquip: ((RelicID) -> Void)?
  init(relic: RelicID, owned: Bool, equipped: Bool) {
    self.relic = relic
    super.init(frame: .zero)
    backgroundColor = owned ? Theme.panel : Theme.panel.withAlphaComponent(0.42)
    layer.cornerRadius = 14
    layer.borderWidth = equipped ? 2 : 1
    layer.borderColor = equipped ? Theme.mint.cgColor : Theme.dim.withAlphaComponent(0.5).cgColor
    // Allow the effect copy to wrap without colliding with the state badge.
    heightAnchor.constraint(equalToConstant: 104).isActive = true
    isUserInteractionEnabled = owned
    let icon = expansionLabel(
      owned ? relic.icon : "·", size: 28, color: owned ? Theme.gold : Theme.dim, weight: .black)
    icon.textAlignment = .center
    icon.translatesAutoresizingMaskIntoConstraints = false
    addSubview(icon)
    let name = expansionLabel(
      relic.title, size: 11, color: owned ? .white : Theme.muted, weight: .black)
    name.numberOfLines = 1
    name.adjustsFontSizeToFitWidth = true
    name.minimumScaleFactor = 0.72
    name.translatesAutoresizingMaskIntoConstraints = false
    addSubview(name)
    let detail = expansionLabel(
      owned ? relic.detail : "UNDISCOVERED • COMPLETE A RELIC TRIAL", size: 10, color: Theme.muted,
      weight: .medium)
    detail.numberOfLines = 2
    detail.lineBreakMode = .byWordWrapping
    detail.translatesAutoresizingMaskIntoConstraints = false
    addSubview(detail)
    let state = expansionLabel(
      equipped ? "EQUIPPED" : (owned ? "EQUIP" : "LOCKED"), size: 9,
      color: equipped ? Theme.mint : Theme.dim, weight: .black)
    state.textAlignment = .right
    state.setContentCompressionResistancePriority(.required, for: .horizontal)
    state.translatesAutoresizingMaskIntoConstraints = false
    addSubview(state)
    NSLayoutConstraint.activate([
      icon.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
      icon.widthAnchor.constraint(equalToConstant: 40),
      icon.centerYAnchor.constraint(equalTo: centerYAnchor),
      name.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 13),
      name.topAnchor.constraint(equalTo: topAnchor, constant: 15),
      name.trailingAnchor.constraint(equalTo: state.leadingAnchor, constant: -10),
      detail.leadingAnchor.constraint(equalTo: name.leadingAnchor),
      detail.topAnchor.constraint(equalTo: name.bottomAnchor, constant: 5),
      detail.trailingAnchor.constraint(equalTo: state.leadingAnchor, constant: -10),
      detail.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -14),
      state.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -15),
      state.widthAnchor.constraint(equalToConstant: 74),
      state.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
    addTarget(self, action: #selector(pressed), for: .touchUpInside)
  }
  required init?(coder: NSCoder) { fatalError() }
  @objc private func pressed() { onEquip?(relic) }
}

final class ContractBoardViewController: UIViewController {
  private var stack = UIStackView()
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink
    build()
  }
  private func build() {
    let title = expansionLabel("CONTRACT BOARD", size: 25, color: .white, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(title)
    let sub = expansionLabel(
      "THREE ORBITS REFRESH EACH DAY", size: 10, color: Theme.coral, weight: .black)
    sub.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(sub)
    let close = expansionButton("CLOSE", color: Theme.panel)
    close.addTarget(self, action: #selector(closePressed), for: .touchUpInside)
    view.addSubview(close)
    let scroll = UIScrollView()
    scroll.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(scroll)
    stack.axis = .vertical
    stack.spacing = 12
    stack.translatesAutoresizingMaskIntoConstraints = false
    scroll.addSubview(stack)
    for contract in ContractStore.shared.contracts {
      let row = ContractRowView(contract: contract)
      row.onClaim = { [weak self] id in
        let reward = ContractStore.shared.claim(id)
        guard reward > 0 else { return }
        OrbitEconomy.shared.dust += reward
        Soundscape.shared.play(.achievement)
        self?.build()
      }
      stack.addArrangedSubview(row)
    }
    let footer = expansionLabel(
      "REWARDS ARE STORED ON THIS DEVICE", size: 9, color: Theme.dim, weight: .bold)
    footer.textAlignment = .center
    footer.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(footer)
    NSLayoutConstraint.activate([
      title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 22),
      title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      sub.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 5),
      sub.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      close.centerYAnchor.constraint(equalTo: title.centerYAnchor),
      close.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      close.widthAnchor.constraint(equalToConstant: 82),
      close.heightAnchor.constraint(equalToConstant: 36),
      scroll.topAnchor.constraint(equalTo: sub.bottomAnchor, constant: 22),
      scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
      scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      scroll.bottomAnchor.constraint(equalTo: footer.topAnchor, constant: -12),
      stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
      stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
      stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
      stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
      stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
      footer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18),
      footer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
      footer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
    ])
  }
  @objc private func closePressed() { dismiss(animated: true) }
}

private final class ContractRowView: UIView {
  var onClaim: ((String) -> Void)?
  private let contract: OrbitContract
  init(contract: OrbitContract) {
    self.contract = contract
    super.init(frame: .zero)
    backgroundColor = Theme.panel
    layer.cornerRadius = 14
    heightAnchor.constraint(equalToConstant: 108).isActive = true
    let title = expansionLabel(contract.title, size: 12, color: .white, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    addSubview(title)
    let detail = expansionLabel(contract.detail, size: 10, color: Theme.muted, weight: .medium)
    detail.translatesAutoresizingMaskIntoConstraints = false
    addSubview(detail)
    let progress = UIProgressView(progressViewStyle: .default)
    progress.progressTintColor = contract.completed ? Theme.mint : Theme.coral
    progress.trackTintColor = Theme.dim
    progress.progress = Float(min(1, Double(contract.progress) / Double(contract.target)))
    progress.translatesAutoresizingMaskIntoConstraints = false
    addSubview(progress)
    let count = expansionLabel(
      "\(contract.progress)/\(contract.target)  •  +\(contract.reward) DUST", size: 9,
      color: contract.completed ? Theme.mint : Theme.muted, weight: .black)
    count.translatesAutoresizingMaskIntoConstraints = false
    addSubview(count)
    let claim = expansionButton(
      contract.completed ? "CLAIM" : "IN PROGRESS",
      color: contract.completed ? Theme.mint : Theme.dim)
    claim.isEnabled = contract.completed
    claim.addTarget(self, action: #selector(claimPressed), for: .touchUpInside)
    addSubview(claim)
    NSLayoutConstraint.activate([
      title.topAnchor.constraint(equalTo: topAnchor, constant: 15),
      title.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 15),
      detail.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      detail.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 4),
      detail.trailingAnchor.constraint(equalTo: claim.leadingAnchor, constant: -8),
      progress.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      progress.trailingAnchor.constraint(equalTo: claim.leadingAnchor, constant: -12),
      progress.topAnchor.constraint(equalTo: detail.bottomAnchor, constant: 14),
      count.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      count.topAnchor.constraint(equalTo: progress.bottomAnchor, constant: 7),
      claim.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
      claim.centerYAnchor.constraint(equalTo: centerYAnchor),
      claim.widthAnchor.constraint(equalToConstant: 92),
      claim.heightAnchor.constraint(equalToConstant: 34),
    ])
  }
  required init?(coder: NSCoder) { fatalError() }
  @objc private func claimPressed() { onClaim?(contract.id) }
}

final class OrbitTelemetryViewController: UIViewController {
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink
    build()
  }
  private func build() {
    let title = expansionLabel("ORBIT LAB", size: 26, color: .white, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(title)
    let close = expansionButton("CLOSE", color: Theme.panel)
    close.addTarget(self, action: #selector(closePressed), for: .touchUpInside)
    view.addSubview(close)
    let report = NovelDebugSuite.run()
    let lines = [
      "ARCHIVE STATUS", report.message, "LEVEL VALIDATION ENTRIES  \(report.catalogIssues)",
      "INVALID RULE PROFILES  \(report.invalidRules)",
      "UNIQUE MECHANICS  \(report.uniqueMechanics)",
      "RECENT EVENTS  \(EventBus.shared.recent().count)",
      "ATTEMPTS  \(SessionStore.shared.totalAttempts())",
      "RELICS OWNED  \(RelicStore.shared.owned.count)/\(RelicID.allCases.count)",
      "DUST  \(OrbitEconomy.shared.dust)", "RANK XP  \(OrbitEconomy.shared.rankXP)",
      "DAILY SEED  \(DailyOrbitGenerator.seed().signature)",
    ]
    let body = expansionLabel(
      lines.joined(separator: "\n\n"), size: 12, color: Theme.muted, weight: .medium)
    body.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .medium)
    body.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(body)
    let contracts = expansionLabel(
      "CONTRACTS\n"
        + ContractStore.shared.contracts.map { "\($0.title)  \($0.progress)/\($0.target)" }.joined(
          separator: "\n"), size: 11, color: Theme.coral, weight: .bold)
    contracts.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(contracts)
    NSLayoutConstraint.activate([
      title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 22),
      title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      close.centerYAnchor.constraint(equalTo: title.centerYAnchor),
      close.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      close.widthAnchor.constraint(equalToConstant: 82),
      close.heightAnchor.constraint(equalToConstant: 36),
      body.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 28),
      body.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
      body.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
      contracts.topAnchor.constraint(equalTo: body.bottomAnchor, constant: 26),
      contracts.leadingAnchor.constraint(equalTo: body.leadingAnchor),
      contracts.trailingAnchor.constraint(equalTo: body.trailingAnchor),
    ])
  }
  @objc private func closePressed() { dismiss(animated: true) }
}
