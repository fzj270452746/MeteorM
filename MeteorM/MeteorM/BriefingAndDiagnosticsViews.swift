import UIKit

final class LevelBriefingViewController: UIViewController {
  let levelIndex: Int
  var onPlay: (() -> Void)?
  var onAssist: ((AssistOffer) -> Void)?

  init(levelIndex: Int) {
    self.levelIndex = levelIndex
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) { fatalError() }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink
    build()
  }

  private func build() {
    let content = AuthoredContentCatalog.content(for: levelIndex)
    let rule = NovelLevelRuleCatalog.rule(for: levelIndex)
    let world = WorldCatalog.world(for: levelIndex)
    let level = LevelCatalog.all[levelIndex]

    let chapter = UILabel()
    chapter.text = "WORLD \(world.id.rawValue + 1)  /  METEOR \(levelIndex + 1)"
    chapter.textColor = world.color
    chapter.font = UIFont.monospacedSystemFont(ofSize: 10, weight: .black)
    chapter.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(chapter)

    let title = UILabel()
    title.text = content.codename.uppercased()
    title.textColor = .white
    title.font = UIFont.systemFont(ofSize: 30, weight: .black)
    title.numberOfLines = 0
    title.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(title)

    let briefing = UILabel()
    briefing.text = content.briefing
    briefing.textColor = Theme.muted
    briefing.font = UIFont.systemFont(ofSize: 14, weight: .medium)
    briefing.numberOfLines = 0
    briefing.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(briefing)

    let stats = UIStackView()
    stats.axis = .horizontal
    stats.spacing = 8
    stats.distribution = .fillEqually
    stats.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(stats)
    stats.addArrangedSubview(metric("PAR TURNS", "\(content.parTurns)", world.color))
    stats.addArrangedSubview(metric("PAR TIME", "\(Int(content.parTime))s", Theme.gold))
    stats.addArrangedSubview(metric("DIFFICULTY", "\(content.difficulty)/10", Theme.coral))

    let mechanicTitle = UILabel()
    mechanicTitle.text = rule.primary.title
    mechanicTitle.textColor = rule.primary.tint
    mechanicTitle.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .black)
    mechanicTitle.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(mechanicTitle)

    let mechanicDetail = UILabel()
    mechanicDetail.text = rule.briefing
    mechanicDetail.textColor = Theme.muted
    mechanicDetail.font = UIFont.systemFont(ofSize: 12, weight: .medium)
    mechanicDetail.numberOfLines = 0
    mechanicDetail.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(mechanicDetail)

    let route = RoutePlanner(level: level)
    let routeText = UILabel()
    routeText.text =
      "ROUTE RISK  \(route.routeRisk(route.safestPath(from: level.spawnPositions.first ?? .zero)))  •  \(level.tileTypes.count) TILES  •  \(rule.shardCount) SHARDS"
    routeText.textColor = Theme.dim
    routeText.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .bold)
    routeText.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(routeText)

    let assistOffer = AssistCatalog.offer(for: rule.primary)
    let assist = UIButton(type: .system)
    assist.setTitle("ASSIST  •  \(assistOffer.title)  •  \(assistOffer.cost) DUST", for: .normal)
    assist.setTitleColor(.white, for: .normal)
    assist.backgroundColor = Theme.panel
    assist.layer.cornerRadius = 14
    assist.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .black)
    assist.addAction(
      UIAction { [weak self] _ in self?.onAssist?(assistOffer) }, for: .touchUpInside)
    assist.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(assist)

    let play = UIButton(type: .system)
    play.setTitle("BEGIN IMPACT", for: .normal)
    play.setTitleColor(Theme.ink, for: .normal)
    play.backgroundColor = world.color
    play.layer.cornerRadius = 14
    play.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .black)
    play.addAction(UIAction { [weak self] _ in self?.onPlay?() }, for: .touchUpInside)
    play.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(play)

    let cancel = UIButton(type: .system)
    cancel.setTitle("RETURN TO ARCHIVE", for: .normal)
    cancel.setTitleColor(Theme.muted, for: .normal)
    cancel.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .bold)
    cancel.addTarget(self, action: #selector(closePressed), for: .touchUpInside)
    cancel.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(cancel)

    NSLayoutConstraint.activate([
      chapter.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 30),
      chapter.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 26),
      title.topAnchor.constraint(equalTo: chapter.bottomAnchor, constant: 9),
      title.leadingAnchor.constraint(equalTo: chapter.leadingAnchor),
      title.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -26),
      briefing.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 14),
      briefing.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      briefing.trailingAnchor.constraint(equalTo: title.trailingAnchor),
      stats.topAnchor.constraint(equalTo: briefing.bottomAnchor, constant: 24),
      stats.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      stats.trailingAnchor.constraint(equalTo: title.trailingAnchor),
      mechanicTitle.topAnchor.constraint(equalTo: stats.bottomAnchor, constant: 28),
      mechanicTitle.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      mechanicDetail.topAnchor.constraint(equalTo: mechanicTitle.bottomAnchor, constant: 8),
      mechanicDetail.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      mechanicDetail.trailingAnchor.constraint(equalTo: title.trailingAnchor),
      routeText.topAnchor.constraint(equalTo: mechanicDetail.bottomAnchor, constant: 18),
      routeText.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      assist.bottomAnchor.constraint(equalTo: play.topAnchor, constant: -10),
      assist.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      assist.widthAnchor.constraint(equalToConstant: 280),
      assist.heightAnchor.constraint(equalToConstant: 44),
      play.bottomAnchor.constraint(equalTo: cancel.topAnchor, constant: -5),
      play.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      play.widthAnchor.constraint(equalToConstant: 230),
      play.heightAnchor.constraint(equalToConstant: 50),
      cancel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -14),
      cancel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      cancel.widthAnchor.constraint(equalToConstant: 230),
      cancel.heightAnchor.constraint(equalToConstant: 38),
    ])
  }

  private func metric(_ title: String, _ value: String, _ color: UIColor) -> UIView {
    let view = UIView()
    view.backgroundColor = Theme.panel
    view.layer.cornerRadius = 11
    view.heightAnchor.constraint(equalToConstant: 58).isActive = true
    let valueLabel = UILabel()
    valueLabel.text = value
    valueLabel.textColor = color
    valueLabel.font = UIFont.systemFont(ofSize: 17, weight: .black)
    valueLabel.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(valueLabel)
    let titleLabel = UILabel()
    titleLabel.text = title
    titleLabel.textColor = Theme.muted
    titleLabel.font = UIFont.monospacedSystemFont(ofSize: 7, weight: .bold)
    titleLabel.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(titleLabel)
    NSLayoutConstraint.activate([
      valueLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 7),
      valueLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      titleLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 2),
      titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
    ])
    return view
  }

  @objc private func closePressed() { dismiss(animated: true) }
}

final class ProductDiagnosticsViewController: UIViewController {
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink
    build()
  }

  private func build() {
    let diagnostics = ProductDiagnosticsBuilder.build(lineCount: 0)
    let title = UILabel()
    title.text = "PRODUCT DIAGNOSTICS"
    title.textColor = .white
    title.font = UIFont.systemFont(ofSize: 24, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(title)

    let close = UIButton(type: .system)
    close.setTitle("CLOSE", for: .normal)
    close.setTitleColor(.white, for: .normal)
    close.backgroundColor = Theme.panel
    close.layer.cornerRadius = 11
    close.addTarget(self, action: #selector(closePressed), for: .touchUpInside)
    close.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(close)

    let report = [
      "LEVEL DEFINITIONS       \(diagnostics.levels)",
      "AUTHORED LEVEL CONTENT  \(diagnostics.authoredLevels)",
      "NOVEL RULE PROFILES     \(diagnostics.novelRules)",
      "SPECIAL MODES           \(diagnostics.arcadeModes)",
      "RELICS                  \(diagnostics.relics)",
      "ACHIEVEMENTS            \(diagnostics.achievements)",
      "VALIDATION FINDINGS     \(diagnostics.validationFindings)",
      "GHOST RUNS              \(diagnostics.ghostRuns)",
      "SPECIAL MODE RUNS       \(diagnostics.modeRuns)",
    ]

    let text = UILabel()
    text.text = report.joined(separator: "\n\n")
    text.textColor = Theme.muted
    text.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .medium)
    text.numberOfLines = 0
    text.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(text)

    let notes = UILabel()
    notes.text = diagnostics.notes.map { "• \($0)" }.joined(separator: "\n")
    notes.textColor = Theme.mint
    notes.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
    notes.numberOfLines = 0
    notes.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(notes)

    NSLayoutConstraint.activate([
      title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
      title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      close.centerYAnchor.constraint(equalTo: title.centerYAnchor),
      close.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      close.widthAnchor.constraint(equalToConstant: 78),
      close.heightAnchor.constraint(equalToConstant: 34),
      text.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 30),
      text.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 26),
      text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -26),
      notes.topAnchor.constraint(equalTo: text.bottomAnchor, constant: 32),
      notes.leadingAnchor.constraint(equalTo: text.leadingAnchor),
      notes.trailingAnchor.constraint(equalTo: text.trailingAnchor),
    ])
  }

  @objc private func closePressed() { dismiss(animated: true) }
}
