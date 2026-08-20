import UIKit

protocol ProductCardDelegate: AnyObject {
  func productCardDidRequestDismissal(_ card: ProductCardView)
}

final class ProductCardView: UIView {
  weak var delegate: ProductCardDelegate?
  let contentView = UIView()
  let titleLabel = UILabel()
  let subtitleLabel = UILabel()
  let accentView = UIView()
  let closeButton = UIButton(type: .system)

  override init(frame: CGRect) {
    super.init(frame: frame)
    build()
  }

  required init?(coder: NSCoder) { fatalError() }

  private func build() {
    backgroundColor = .clear
    contentView.backgroundColor = Theme.panel.withAlphaComponent(0.97)
    contentView.layer.cornerRadius = 22
    contentView.layer.borderWidth = 1
    contentView.layer.borderColor = Theme.mint.withAlphaComponent(0.18).cgColor
    contentView.translatesAutoresizingMaskIntoConstraints = false
    addSubview(contentView)

    accentView.backgroundColor = Theme.mint
    accentView.layer.cornerRadius = 2
    accentView.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(accentView)

    titleLabel.textColor = .white
    titleLabel.font = UIFont.systemFont(ofSize: 22, weight: .black)
    titleLabel.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(titleLabel)

    subtitleLabel.textColor = Theme.muted
    subtitleLabel.numberOfLines = 0
    subtitleLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
    subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(subtitleLabel)

    closeButton.setTitle("×", for: .normal)
    closeButton.setTitleColor(Theme.muted, for: .normal)
    closeButton.titleLabel?.font = UIFont.systemFont(ofSize: 28, weight: .light)
    closeButton.addTarget(self, action: #selector(closePressed), for: .touchUpInside)
    closeButton.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(closeButton)

    NSLayoutConstraint.activate([
      contentView.topAnchor.constraint(equalTo: topAnchor),
      contentView.leadingAnchor.constraint(equalTo: leadingAnchor),
      contentView.trailingAnchor.constraint(equalTo: trailingAnchor),
      contentView.bottomAnchor.constraint(equalTo: bottomAnchor),
      accentView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
      accentView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 22),
      accentView.widthAnchor.constraint(equalToConstant: 4),
      accentView.heightAnchor.constraint(equalToConstant: 28),
      titleLabel.leadingAnchor.constraint(equalTo: accentView.trailingAnchor, constant: 10),
      titleLabel.centerYAnchor.constraint(equalTo: accentView.centerYAnchor),
      titleLabel.trailingAnchor.constraint(equalTo: closeButton.leadingAnchor, constant: -6),
      closeButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
      closeButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
      closeButton.widthAnchor.constraint(equalToConstant: 34),
      closeButton.heightAnchor.constraint(equalToConstant: 34),
      subtitleLabel.topAnchor.constraint(equalTo: accentView.bottomAnchor, constant: 17),
      subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
      subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
      subtitleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -22),
    ])
  }

  @objc private func closePressed() { delegate?.productCardDidRequestDismissal(self) }
}

final class TutorialViewController: UIViewController, ProductCardDelegate {
  private var step = TutorialStep.welcome
  private let card = ProductCardView()
  private let progress = UIProgressView(progressViewStyle: .bar)
  private let nextButton = UIButton(type: .system)
  private let skipButton = UIButton(type: .system)
  private let orb = TutorialOrbView()
  var onFinished: (() -> Void)?

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink.withAlphaComponent(0.98)
    build()
    update()
  }

  private func build() {
    orb.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(orb)
    card.delegate = self
    card.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(card)
    progress.progressTintColor = Theme.mint
    progress.trackTintColor = Theme.panel
    progress.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(progress)

    nextButton.backgroundColor = Theme.mint
    nextButton.setTitleColor(Theme.ink, for: .normal)
    nextButton.layer.cornerRadius = 14
    nextButton.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .black)
    nextButton.addTarget(self, action: #selector(nextPressed), for: .touchUpInside)
    nextButton.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(nextButton)

    skipButton.setTitle("SKIP TUTORIAL", for: .normal)
    skipButton.setTitleColor(Theme.dim, for: .normal)
    skipButton.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 10, weight: .bold)
    skipButton.addTarget(self, action: #selector(skipPressed), for: .touchUpInside)
    skipButton.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(skipButton)

    NSLayoutConstraint.activate([
      orb.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
      orb.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      orb.widthAnchor.constraint(equalToConstant: 220),
      orb.heightAnchor.constraint(equalToConstant: 220),
      card.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      card.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
      card.topAnchor.constraint(equalTo: orb.bottomAnchor, constant: 20),
      card.heightAnchor.constraint(equalToConstant: 155),
      progress.leadingAnchor.constraint(equalTo: card.leadingAnchor),
      progress.trailingAnchor.constraint(equalTo: card.trailingAnchor),
      progress.topAnchor.constraint(equalTo: card.bottomAnchor, constant: 20),
      nextButton.topAnchor.constraint(equalTo: progress.bottomAnchor, constant: 22),
      nextButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      nextButton.widthAnchor.constraint(equalToConstant: 190),
      nextButton.heightAnchor.constraint(equalToConstant: 50),
      skipButton.topAnchor.constraint(equalTo: nextButton.bottomAnchor, constant: 14),
      skipButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      skipButton.heightAnchor.constraint(equalToConstant: 28),
    ])
  }

  private func update() {
    card.titleLabel.text = step.title
    card.subtitleLabel.text = step.body
    progress.progress = Float(step.rawValue + 1) / Float(TutorialStep.allCases.count)
    nextButton.setTitle(step == .finish ? "BEGIN FIRST IMPACT" : "CONTINUE", for: .normal)
    skipButton.isHidden = step == .finish
    orb.step = step
  }

  @objc private func nextPressed() {
    Soundscape.shared.play(.button)
    if step == .finish {
      finish()
      return
    }
    step = TutorialStep(rawValue: step.rawValue + 1) ?? .finish
    update()
  }

  @objc private func skipPressed() { finish() }

  private func finish() {
    TutorialStore.shared.markSeen()
    dismiss(animated: true) { [weak self] in self?.onFinished?() }
  }

  func productCardDidRequestDismissal(_ card: ProductCardView) { finish() }
}

final class TutorialOrbView: UIView {
  var step: TutorialStep = .welcome { didSet { setNeedsDisplay() } }
  override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext() else { return }
    let radius = min(rect.width, rect.height) * 0.37
    let center = CGPoint(x: rect.midX, y: rect.midY)
    context.setShadow(offset: .zero, blur: 26, color: Theme.mint.withAlphaComponent(0.28).cgColor)
    context.setFillColor(UIColor(red: 0.09, green: 0.25, blue: 0.31, alpha: 1).cgColor)
    context.addEllipse(
      in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    context.fillPath()
    context.setShadow(offset: .zero, blur: 0, color: nil)
    context.setStrokeColor(Theme.mint.withAlphaComponent(0.7).cgColor)
    context.setLineWidth(2)
    let orbit = step == .rotate ? radius * 1.34 : radius * 1.16
    context.addEllipse(
      in: CGRect(
        x: center.x - orbit, y: center.y - orbit * 0.38, width: orbit * 2, height: orbit * 0.76))
    context.strokePath()
    if step == .watch || step == .welcome {
      context.setFillColor(Theme.gold.cgColor)
      context.addEllipse(
        in: CGRect(x: center.x - 7, y: center.y - radius - 36, width: 14, height: 18))
      context.fillPath()
    }
    if step == .rotate {
      context.setStrokeColor(Theme.coral.cgColor)
      context.setLineWidth(4)
      context.move(to: CGPoint(x: center.x - radius - 22, y: center.y))
      context.addLine(to: CGPoint(x: center.x - radius + 4, y: center.y))
      context.move(to: CGPoint(x: center.x + radius + 22, y: center.y))
      context.addLine(to: CGPoint(x: center.x + radius - 4, y: center.y))
      context.strokePath()
    }
    if step == .target || step == .finish {
      context.setFillColor(Theme.mint.withAlphaComponent(0.18).cgColor)
      context.addEllipse(
        in: CGRect(x: center.x - 24, y: center.y + radius * 0.35, width: 48, height: 30))
      context.fillPath()
      context.setStrokeColor(Theme.mint.cgColor)
      context.setLineWidth(2)
      context.addEllipse(
        in: CGRect(x: center.x - 24, y: center.y + radius * 0.35, width: 48, height: 30))
      context.strokePath()
    }
  }
}

final class SettingsViewController: UIViewController {
  var onDismiss: (() -> Void)?
  private var callSignDelegate: TextFieldDelegate?
  private let stack = UIStackView()
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink
    build()
  }
  private func build() {
    let title = UILabel()
    title.text = "SETTINGS"
    title.textColor = .white
    title.font = UIFont.systemFont(ofSize: 28, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(title)
    stack.axis = .vertical
    stack.spacing = 12
    stack.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(stack)
    let sound = toggleRow(
      title: "SOUND EFFECTS", subtitle: "Tiny impacts and orbit tones",
      isOn: SettingsStore.shared.soundEnabled
    ) { SettingsStore.shared.soundEnabled = $0 }
    let haptics = toggleRow(
      title: "HAPTIC FEEDBACK", subtitle: "Physical response for rotations",
      isOn: SettingsStore.shared.hapticsEnabled
    ) { SettingsStore.shared.hapticsEnabled = $0 }
    let motion = toggleRow(
      title: "REDUCED MOTION", subtitle: "Use calmer planet transitions",
      isOn: SettingsStore.shared.reducedMotion
    ) { SettingsStore.shared.reducedMotion = $0 }
    stack.addArrangedSubview(sound)
    stack.addArrangedSubview(haptics)
    stack.addArrangedSubview(motion)
    let name = textRow(title: "CALLSIGN", value: SettingsStore.shared.playerName) { value in
      SettingsStore.shared.playerName = value
    }
    stack.addArrangedSubview(name)
    let close = UIButton(type: .system)
    close.setTitle("DONE", for: .normal)
    close.setTitleColor(Theme.ink, for: .normal)
    close.backgroundColor = Theme.mint
    close.layer.cornerRadius = 14
    close.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .black)
    close.addTarget(self, action: #selector(donePressed), for: .touchUpInside)
    close.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(close)
    NSLayoutConstraint.activate([
      title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 35),
      title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 22),
      stack.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 28),
      stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
      stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      close.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -22),
      close.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      close.widthAnchor.constraint(equalToConstant: 190),
      close.heightAnchor.constraint(equalToConstant: 50),
    ])
  }
  private func toggleRow(
    title: String, subtitle: String, isOn: Bool, update: @escaping (Bool) -> Void
  ) -> UIView {
    let row = UIView()
    row.backgroundColor = Theme.panel
    row.layer.cornerRadius = 15
    row.heightAnchor.constraint(equalToConstant: 68).isActive = true
    let label = UILabel()
    label.text = title
    label.textColor = .white
    label.font = UIFont.systemFont(ofSize: 13, weight: .bold)
    label.translatesAutoresizingMaskIntoConstraints = false
    row.addSubview(label)
    let sub = UILabel()
    sub.text = subtitle
    sub.textColor = Theme.muted
    sub.font = UIFont.systemFont(ofSize: 10, weight: .medium)
    sub.translatesAutoresizingMaskIntoConstraints = false
    row.addSubview(sub)
    let toggle = UISwitch()
    toggle.isOn = isOn
    toggle.onTintColor = Theme.mint
    toggle.addAction(
      UIAction { action in update((action.sender as? UISwitch)?.isOn ?? false) }, for: .valueChanged
    )
    toggle.translatesAutoresizingMaskIntoConstraints = false
    row.addSubview(toggle)
    NSLayoutConstraint.activate([
      label.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 16),
      label.topAnchor.constraint(equalTo: row.topAnchor, constant: 14),
      sub.leadingAnchor.constraint(equalTo: label.leadingAnchor),
      sub.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 4),
      toggle.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -16),
      toggle.centerYAnchor.constraint(equalTo: row.centerYAnchor),
    ])
    return row
  }
  private func textRow(title: String, value: String, update: @escaping (String) -> Void) -> UIView {
    let row = UIView()
    row.backgroundColor = Theme.panel
    row.layer.cornerRadius = 15
    row.heightAnchor.constraint(equalToConstant: 68).isActive = true
    let label = UILabel()
    label.text = title
    label.textColor = .white
    label.font = UIFont.systemFont(ofSize: 13, weight: .bold)
    label.translatesAutoresizingMaskIntoConstraints = false
    row.addSubview(label)
    let field = UITextField()
    field.text = value
    field.textColor = Theme.mint
    field.textAlignment = .right
    field.font = UIFont.monospacedSystemFont(ofSize: 13, weight: .bold)
    field.returnKeyType = .done
    callSignDelegate = TextFieldDelegate(update: update)
    field.delegate = callSignDelegate
    field.translatesAutoresizingMaskIntoConstraints = false
    row.addSubview(field)
    NSLayoutConstraint.activate([
      label.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 16),
      label.centerYAnchor.constraint(equalTo: row.centerYAnchor),
      field.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -16),
      field.centerYAnchor.constraint(equalTo: row.centerYAnchor),
      field.leadingAnchor.constraint(greaterThanOrEqualTo: label.trailingAnchor, constant: 8),
    ])
    return row
  }
  @objc private func donePressed() { dismiss(animated: true) { [weak self] in self?.onDismiss?() } }
}

final class TextFieldDelegate: NSObject, UITextFieldDelegate {
  let update: (String) -> Void
  init(update: @escaping (String) -> Void) { self.update = update }
  func textFieldShouldReturn(_ textField: UITextField) -> Bool {
    update(textField.text ?? "ORBITER")
    textField.resignFirstResponder()
    return true
  }
}

final class AchievementsViewController: UIViewController {
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink
    build()
  }
  private func build() {
    let title = UILabel()
    title.text = "ACHIEVEMENTS  \(AchievementStore.shared.count)/\(AchievementID.allCases.count)"
    title.textColor = .white
    title.font = UIFont.systemFont(ofSize: 22, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(title)
    let scroll = UIScrollView()
    scroll.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(scroll)
    let stack = UIStackView()
    stack.axis = .vertical
    stack.spacing = 10
    stack.translatesAutoresizingMaskIntoConstraints = false
    scroll.addSubview(stack)
    for (id, unlocked) in AchievementStore.shared.all() {
      stack.addArrangedSubview(AchievementRow(id: id, unlocked: unlocked))
    }
    let close = UIButton(type: .system)
    close.setTitle("CLOSE", for: .normal)
    close.setTitleColor(Theme.ink, for: .normal)
    close.backgroundColor = Theme.mint
    close.layer.cornerRadius = 14
    close.addTarget(self, action: #selector(closePressed), for: .touchUpInside)
    close.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(close)
    NSLayoutConstraint.activate([
      title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 25),
      title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      scroll.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 18),
      scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
      scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      scroll.bottomAnchor.constraint(equalTo: close.topAnchor, constant: -14),
      stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
      stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
      stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
      stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
      stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
      close.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18),
      close.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      close.widthAnchor.constraint(equalToConstant: 170),
      close.heightAnchor.constraint(equalToConstant: 46),
    ])
  }
  @objc private func closePressed() { dismiss(animated: true) }
}

final class AchievementRow: UIView {
  init(id: AchievementID, unlocked: Bool) {
    super.init(frame: .zero)
    backgroundColor = unlocked ? Theme.panel : Theme.panel.withAlphaComponent(0.5)
    layer.cornerRadius = 14
    heightAnchor.constraint(equalToConstant: 66).isActive = true
    let icon = UILabel()
    icon.text = unlocked ? "✦" : "·"
    icon.textColor = unlocked ? Theme.gold : Theme.dim
    icon.font = UIFont.systemFont(ofSize: 24, weight: .bold)
    icon.translatesAutoresizingMaskIntoConstraints = false
    addSubview(icon)
    let title = UILabel()
    title.text = id.title
    title.textColor = unlocked ? .white : Theme.muted
    title.font = UIFont.systemFont(ofSize: 12, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    addSubview(title)
    let detail = UILabel()
    detail.text = id.detail
    detail.textColor = Theme.muted
    detail.font = UIFont.systemFont(ofSize: 10, weight: .medium)
    detail.translatesAutoresizingMaskIntoConstraints = false
    addSubview(detail)
    NSLayoutConstraint.activate([
      icon.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
      icon.centerYAnchor.constraint(equalTo: centerYAnchor),
      title.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 14),
      title.topAnchor.constraint(equalTo: topAnchor, constant: 14),
      detail.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      detail.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 4),
      detail.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
    ])
  }
  required init?(coder: NSCoder) { fatalError() }
}

final class DailyChallengeViewController: UIViewController {
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink
    build()
  }
  private func build() {
    let challenge = DailyChallengeStore.shared.challenge
    let orb = TutorialOrbView()
    orb.step = .target
    orb.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(orb)
    let title = UILabel()
    title.text = "DAILY ORBIT"
    title.textColor = Theme.mint
    title.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(title)
    let name = UILabel()
    name.text = challenge.title
    name.textColor = .white
    name.font = UIFont.systemFont(ofSize: 30, weight: .black)
    name.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(name)
    let detail = UILabel()
    detail.text = challenge.detail
    detail.textColor = Theme.muted
    detail.numberOfLines = 0
    detail.font = UIFont.systemFont(ofSize: 15, weight: .medium)
    detail.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(detail)
    let reward = UILabel()
    reward.text = "REWARD  +\(challenge.reward) ORBIT DUST"
    reward.textColor = Theme.gold
    reward.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .bold)
    reward.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(reward)
    let button = UIButton(type: .system)
    button.setTitle(
      DailyChallengeStore.shared.isClaimed ? "CLAIMED TODAY" : "CLAIM REWARD", for: .normal)
    button.setTitleColor(Theme.ink, for: .normal)
    button.backgroundColor = DailyChallengeStore.shared.isClaimed ? Theme.dim : Theme.mint
    button.layer.cornerRadius = 14
    button.addTarget(self, action: #selector(claimPressed), for: .touchUpInside)
    button.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(button)
    NSLayoutConstraint.activate([
      orb.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 42),
      orb.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      orb.widthAnchor.constraint(equalToConstant: 185),
      orb.heightAnchor.constraint(equalToConstant: 185),
      title.topAnchor.constraint(equalTo: orb.bottomAnchor, constant: 24),
      title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      name.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 7),
      name.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      detail.topAnchor.constraint(equalTo: name.bottomAnchor, constant: 16),
      detail.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
      detail.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
      reward.topAnchor.constraint(equalTo: detail.bottomAnchor, constant: 22),
      reward.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -25),
      button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      button.widthAnchor.constraint(equalToConstant: 220),
      button.heightAnchor.constraint(equalToConstant: 50),
    ])
  }
  @objc private func claimPressed() {
    guard !DailyChallengeStore.shared.isClaimed else { return }
    DailyChallengeStore.shared.claim()
    Soundscape.shared.play(.achievement)
    dismiss(animated: true)
  }
}
