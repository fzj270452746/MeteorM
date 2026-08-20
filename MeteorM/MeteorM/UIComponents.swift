import SpriteKit
import UIKit

enum UIState { case normal, highlighted, disabled, selected, success, warning }

final class OrbitButton: UIButton {
  var accentColor: UIColor = Theme.mint { didSet { updateAppearance() } }
  var normalColor: UIColor = Theme.panel { didSet { updateAppearance() } }
  var stateStyle: UIState = .normal { didSet { updateAppearance() } }
  private var pressAnimator: UIViewPropertyAnimator?

  override init(frame: CGRect) {
    super.init(frame: frame)
    build()
  }
  required init?(coder: NSCoder) { fatalError() }
  convenience init(title: String, style: UIState = .normal) {
    self.init(frame: .zero)
    setTitle(title, for: .normal)
    stateStyle = style
    updateAppearance()
  }
  private func build() {
    translatesAutoresizingMaskIntoConstraints = false
    layer.cornerRadius = 14
    titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .black)
    addTarget(self, action: #selector(touchDown), for: .touchDown)
    addTarget(
      self, action: #selector(touchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    updateAppearance()
  }
  private func updateAppearance() {
    switch stateStyle {
    case .normal:
      backgroundColor = normalColor
      setTitleColor(.white, for: .normal)
      layer.borderWidth = 0
    case .highlighted:
      backgroundColor = accentColor
      setTitleColor(Theme.ink, for: .normal)
      layer.borderWidth = 0
    case .disabled:
      backgroundColor = normalColor.withAlphaComponent(0.45)
      setTitleColor(Theme.dim, for: .normal)
      layer.borderWidth = 0
      isEnabled = false
    case .selected:
      backgroundColor = accentColor.withAlphaComponent(0.22)
      setTitleColor(accentColor, for: .normal)
      layer.borderWidth = 1
      layer.borderColor = accentColor.cgColor
    case .success:
      backgroundColor = Theme.mint
      setTitleColor(Theme.ink, for: .normal)
      layer.borderWidth = 0
    case .warning:
      backgroundColor = Theme.coral.withAlphaComponent(0.2)
      setTitleColor(Theme.coral, for: .normal)
      layer.borderWidth = 1
      layer.borderColor = Theme.coral.cgColor
    }
  }
  @objc private func touchDown() {
    pressAnimator?.stopAnimation(true)
    pressAnimator = UIViewPropertyAnimator(duration: 0.12, curve: .easeOut) {
      self.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
    }
    pressAnimator?.startAnimation()
  }
  @objc private func touchUp() {
    pressAnimator?.stopAnimation(true)
    pressAnimator = UIViewPropertyAnimator(duration: 0.16, curve: .easeOut) {
      self.transform = .identity
    }
    pressAnimator?.startAnimation()
    Soundscape.shared.play(.button)
  }
}

final class StatPill: UIView {
  private let caption = UILabel()
  private let value = UILabel()
  private let icon = UILabel()
  var text: String = "" { didSet { value.text = text } }
  var captionText: String = "" { didSet { caption.text = captionText } }
  var iconText: String = "" { didSet { icon.text = iconText } }
  var tint: UIColor = Theme.mint {
    didSet {
      value.textColor = tint
      icon.textColor = tint
    }
  }
  override init(frame: CGRect) {
    super.init(frame: frame)
    build()
  }
  required init?(coder: NSCoder) { fatalError() }
  convenience init(caption: String, value: String, icon: String = "") {
    self.init(frame: .zero)
    captionText = caption
    text = value
    iconText = icon
    self.caption.text = caption
    self.value.text = value
    self.icon.text = icon
  }
  private func build() {
    backgroundColor = Theme.panel.withAlphaComponent(0.85)
    layer.cornerRadius = 13
    icon.font = UIFont.systemFont(ofSize: 13, weight: .bold)
    icon.textColor = tint
    icon.translatesAutoresizingMaskIntoConstraints = false
    addSubview(icon)
    caption.font = UIFont.monospacedSystemFont(ofSize: 8, weight: .bold)
    caption.textColor = Theme.muted
    caption.translatesAutoresizingMaskIntoConstraints = false
    addSubview(caption)
    value.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .black)
    value.textColor = tint
    value.translatesAutoresizingMaskIntoConstraints = false
    addSubview(value)
    NSLayoutConstraint.activate([
      icon.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
      icon.centerYAnchor.constraint(equalTo: centerYAnchor),
      caption.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 7),
      caption.topAnchor.constraint(equalTo: topAnchor, constant: 8),
      value.leadingAnchor.constraint(equalTo: caption.leadingAnchor),
      value.topAnchor.constraint(equalTo: caption.bottomAnchor, constant: 2),
      value.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -9),
    ])
  }
}

final class ProgressBarView: UIView {
  private let track = UIView()
  private let fill = UIView()
  private let marker = UIView()
  var progress: CGFloat = 0 { didSet { update() } }
  var markerProgress: CGFloat? { didSet { update() } }
  var fillColor: UIColor = Theme.mint { didSet { fill.backgroundColor = fillColor } }
  override init(frame: CGRect) {
    super.init(frame: frame)
    build()
  }
  required init?(coder: NSCoder) { fatalError() }
  private func build() {
    track.backgroundColor = Theme.panel
    track.layer.cornerRadius = 4
    addSubview(track)
    fill.backgroundColor = fillColor
    fill.layer.cornerRadius = 4
    addSubview(fill)
    marker.backgroundColor = Theme.gold
    marker.layer.cornerRadius = 2
    addSubview(marker)
    update()
  }
  override func layoutSubviews() {
    super.layoutSubviews()
    track.frame = CGRect(x: 0, y: bounds.midY - 4, width: bounds.width, height: 8)
    update()
  }
  private func update() {
    let width = max(0, min(bounds.width, bounds.width * progress))
    fill.frame = CGRect(x: 0, y: bounds.midY - 4, width: width, height: 8)
    if let markerProgress {
      marker.isHidden = false
      marker.frame = CGRect(
        x: max(0, min(bounds.width - 4, bounds.width * markerProgress)), y: bounds.midY - 7,
        width: 4, height: 14)
    } else {
      marker.isHidden = true
    }
  }
}

final class StarRatingView: UIView {
  var rating: Int = 0 { didSet { update() } }
  var maximum = 3
  var filledColor = Theme.gold
  var emptyColor = Theme.dim
  private var labels: [UILabel] = []
  override init(frame: CGRect) {
    super.init(frame: frame)
    build()
  }
  required init?(coder: NSCoder) { fatalError() }
  private func build() {
    for _ in 0..<maximum {
      let label = UILabel()
      label.font = UIFont.systemFont(ofSize: 18, weight: .bold)
      label.textAlignment = .center
      addSubview(label)
      labels.append(label)
    }
    update()
  }
  override func layoutSubviews() {
    super.layoutSubviews()
    let width = bounds.width / CGFloat(maximum)
    for (index, label) in labels.enumerated() {
      label.frame = CGRect(x: CGFloat(index) * width, y: 0, width: width, height: bounds.height)
    }
  }
  private func update() {
    for (index, label) in labels.enumerated() {
      label.text = index < rating ? "★" : "☆"
      label.textColor = index < rating ? filledColor : emptyColor
    }
  }
}

final class WorldHeaderView: UIView {
  private let eyebrow = UILabel()
  private let title = UILabel()
  private let detail = UILabel()
  private let colorDot = UIView()
  func configure(world: WorldDefinition, unlocked: Bool, stars: Int) {
    eyebrow.text = "WORLD \(world.id.rawValue + 1)  /  \(world.mechanic.displayName)"
    title.text = world.title
    detail.text =
      unlocked
      ? "\(world.tagline)  •  \(stars) STARS" : "LOCKED  •  NEED \(world.unlockStars) STARS"
    colorDot.backgroundColor = unlocked ? world.color : Theme.dim
  }
  override init(frame: CGRect) {
    super.init(frame: frame)
    build()
  }
  required init?(coder: NSCoder) { fatalError() }
  private func build() {
    colorDot.layer.cornerRadius = 5
    colorDot.translatesAutoresizingMaskIntoConstraints = false
    addSubview(colorDot)
    eyebrow.textColor = Theme.muted
    eyebrow.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .bold)
    eyebrow.translatesAutoresizingMaskIntoConstraints = false
    addSubview(eyebrow)
    title.textColor = .white
    title.font = UIFont.systemFont(ofSize: 22, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    addSubview(title)
    detail.textColor = Theme.muted
    detail.font = UIFont.systemFont(ofSize: 11, weight: .medium)
    detail.translatesAutoresizingMaskIntoConstraints = false
    addSubview(detail)
    NSLayoutConstraint.activate([
      colorDot.leadingAnchor.constraint(equalTo: leadingAnchor),
      colorDot.topAnchor.constraint(equalTo: topAnchor, constant: 6),
      colorDot.widthAnchor.constraint(equalToConstant: 10),
      colorDot.heightAnchor.constraint(equalToConstant: 10),
      eyebrow.leadingAnchor.constraint(equalTo: colorDot.trailingAnchor, constant: 8),
      eyebrow.topAnchor.constraint(equalTo: topAnchor, constant: 3),
      title.leadingAnchor.constraint(equalTo: leadingAnchor),
      title.topAnchor.constraint(equalTo: eyebrow.bottomAnchor, constant: 8),
      detail.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      detail.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 6),
    ])
  }
}

final class MeteorTilePreview: UIView {
  var kind: TileKind = .redDragon { didSet { setNeedsDisplay() } }
  var isLocked = false { didSet { setNeedsDisplay() } }
  override init(frame: CGRect) {
    super.init(frame: frame)
    backgroundColor = .clear
  }
  required init?(coder: NSCoder) { fatalError() }
  override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext() else { return }
    let tile = CGRect(x: rect.midX - 20, y: rect.midY - 27, width: 40, height: 54)
    context.setShadow(
      offset: CGSize(width: 0, height: 3), blur: 5,
      color: UIColor.black.withAlphaComponent(0.35).cgColor)
    context.setFillColor(UIColor(red: 0.93, green: 0.86, blue: 0.68, alpha: 1).cgColor)
    context.addPath(UIBezierPath(roundedRect: tile, cornerRadius: 6).cgPath)
    context.fillPath()
    context.setShadow(offset: .zero, blur: 0, color: nil)
    context.setStrokeColor(
      isLocked ? Theme.mint.cgColor : Theme.gold.withAlphaComponent(0.8).cgColor)
    context.setLineWidth(2)
    context.addPath(UIBezierPath(roundedRect: tile, cornerRadius: 6).cgPath)
    context.strokePath()
    let label = UILabel(frame: CGRect(x: rect.midX - 18, y: rect.midY - 14, width: 36, height: 28))
    label.text = TileCatalog.specification(for: kind).displayGlyph
    label.textAlignment = .center
    label.font = UIFont.systemFont(ofSize: 23, weight: .bold)
    label.textColor =
      kind == .redDragon
      ? Theme.coral
      : kind == .greenDragon ? UIColor(red: 0.1, green: 0.48, blue: 0.3, alpha: 1) : Theme.ink
    label.drawText(in: label.bounds)
  }
}

final class TargetPreview: UIView {
  var kind: TileKind = .redDragon { didSet { setNeedsDisplay() } }
  var filled = false { didSet { setNeedsDisplay() } }
  override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext() else { return }
    let radius = min(rect.width, rect.height) * 0.3
    let center = CGPoint(x: rect.midX, y: rect.midY)
    context.setFillColor((filled ? Theme.mint : Theme.mint.withAlphaComponent(0.14)).cgColor)
    context.addEllipse(
      in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    context.fillPath()
    context.setStrokeColor(Theme.mint.cgColor)
    context.setLineWidth(2)
    context.addEllipse(
      in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    context.strokePath()
    let label = UILabel(frame: CGRect(x: 0, y: center.y - 10, width: rect.width, height: 20))
    label.text = TileCatalog.specification(for: kind).displayGlyph
    label.textAlignment = .center
    label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
    label.textColor = filled ? Theme.ink : Theme.mint
    label.drawText(in: label.bounds)
  }
}

final class MiniMapView: UIView {
  var level: LevelDefinition? { didSet { setNeedsDisplay() } }
  var rotation: CGFloat = 0 { didSet { setNeedsDisplay() } }
  var landed: Int = 0 { didSet { setNeedsDisplay() } }
  override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext(), let level else { return }
    let center = CGPoint(x: rect.midX, y: rect.midY)
    let radius = min(rect.width, rect.height) * 0.38
    context.setFillColor(level.palette.ground.cgColor)
    context.addEllipse(
      in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    context.fillPath()
    context.setStrokeColor(level.palette.accent.withAlphaComponent(0.7).cgColor)
    context.setLineWidth(2)
    context.addEllipse(
      in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    context.strokePath()
    context.saveGState()
    context.translateBy(x: center.x, y: center.y)
    context.rotate(by: rotation)
    for (index, point) in level.targetPositions.enumerated() {
      let targetX = point.x / 145 * radius
      let targetY = -point.y / 145 * radius
      context.setFillColor(
        index < landed ? Theme.mint.cgColor : Theme.mint.withAlphaComponent(0.35).cgColor)
      context.addEllipse(in: CGRect(x: targetX - 5, y: targetY - 5, width: 10, height: 10))
      context.fillPath()
    }
    for point in level.hazards {
      context.setFillColor(Theme.coral.cgColor)
      let hazardX = point.x / 145 * radius
      let hazardY = -point.y / 145 * radius
      context.addEllipse(in: CGRect(x: hazardX - 4, y: hazardY - 4, width: 8, height: 8))
      context.fillPath()
    }
    context.restoreGState()
  }
}

final class ObjectiveListView: UIView {
  private let stack = UIStackView()
  override init(frame: CGRect) {
    super.init(frame: frame)
    stack.axis = .vertical
    stack.spacing = 6
    stack.translatesAutoresizingMaskIntoConstraints = false
    addSubview(stack)
    NSLayoutConstraint.activate([
      stack.topAnchor.constraint(equalTo: topAnchor),
      stack.leadingAnchor.constraint(equalTo: leadingAnchor),
      stack.trailingAnchor.constraint(equalTo: trailingAnchor),
      stack.bottomAnchor.constraint(equalTo: bottomAnchor),
    ])
  }
  required init?(coder: NSCoder) { fatalError() }
  func update(_ objectives: [ObjectiveProgress]) {
    stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
    objectives.forEach { stack.addArrangedSubview(ObjectiveRow(objective: $0)) }
  }
}

final class ObjectiveRow: UIView {
  init(objective: ObjectiveProgress) {
    super.init(frame: .zero)
    heightAnchor.constraint(equalToConstant: 34).isActive = true
    let dot = UIView()
    dot.backgroundColor = objective.isComplete ? Theme.mint : Theme.dim
    dot.layer.cornerRadius = 4
    dot.translatesAutoresizingMaskIntoConstraints = false
    addSubview(dot)
    let label = UILabel()
    label.text = "\(objective.isComplete ? "✓" : "○")  \(objective.title)"
    label.textColor = objective.isComplete ? Theme.mint : Theme.muted
    label.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .bold)
    label.translatesAutoresizingMaskIntoConstraints = false
    addSubview(label)
    let value = UILabel()
    value.text = "\(min(objective.current, objective.target))/\(objective.target)"
    value.textColor = Theme.muted
    value.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .bold)
    value.textAlignment = .right
    value.translatesAutoresizingMaskIntoConstraints = false
    addSubview(value)
    NSLayoutConstraint.activate([
      dot.leadingAnchor.constraint(equalTo: leadingAnchor),
      dot.centerYAnchor.constraint(equalTo: centerYAnchor),
      dot.widthAnchor.constraint(equalToConstant: 8),
      dot.heightAnchor.constraint(equalToConstant: 8),
      label.leadingAnchor.constraint(equalTo: dot.trailingAnchor, constant: 8),
      label.centerYAnchor.constraint(equalTo: centerYAnchor),
      value.trailingAnchor.constraint(equalTo: trailingAnchor),
      value.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
  }
  required init?(coder: NSCoder) { fatalError() }
}

final class ToastPresenter {
  weak var host: UIView?
  private var current: UIView?
  init(host: UIView?) { self.host = host }
  func show(message: String, color: UIColor = Theme.panel, duration: TimeInterval = 2) {
    guard let host else { return }
    current?.removeFromSuperview()
    let toast = UILabel()
    toast.text = message
    toast.textColor = .white
    toast.backgroundColor = color.withAlphaComponent(0.94)
    toast.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .bold)
    toast.textAlignment = .center
    toast.layer.cornerRadius = 12
    toast.clipsToBounds = true
    toast.alpha = 0
    toast.translatesAutoresizingMaskIntoConstraints = false
    host.addSubview(toast)
    current = toast
    NSLayoutConstraint.activate([
      toast.centerXAnchor.constraint(equalTo: host.centerXAnchor),
      toast.bottomAnchor.constraint(equalTo: host.safeAreaLayoutGuide.bottomAnchor, constant: -88),
      toast.leadingAnchor.constraint(greaterThanOrEqualTo: host.leadingAnchor, constant: 24),
      toast.trailingAnchor.constraint(lessThanOrEqualTo: host.trailingAnchor, constant: -24),
      toast.heightAnchor.constraint(equalToConstant: 38),
    ])
    UIView.animate(withDuration: 0.2, animations: { toast.alpha = 1 }) { _ in
      UIView.animate(withDuration: 0.2, delay: duration, options: []) {
        toast.alpha = 0
      } completion: { _ in
        toast.removeFromSuperview()
      }
    }
  }
}

final class OrbitLoadingView: UIView {
  private let ring = CAShapeLayer()
  private let dot = CALayer()
  private var link: CADisplayLink?
  override init(frame: CGRect) {
    super.init(frame: frame)
    build()
  }
  required init?(coder: NSCoder) { fatalError() }
  private func build() {
    ring.fillColor = UIColor.clear.cgColor
    ring.strokeColor = Theme.mint.cgColor
    ring.lineWidth = 2
    layer.addSublayer(ring)
    dot.backgroundColor = Theme.gold.cgColor
    dot.cornerRadius = 5
    layer.addSublayer(dot)
  }
  override func layoutSubviews() {
    super.layoutSubviews()
    let radius = min(bounds.width, bounds.height) * 0.34
    ring.path =
      UIBezierPath(
        ovalIn: CGRect(
          x: bounds.midX - radius, y: bounds.midY - radius * 0.4, width: radius * 2,
          height: radius * 0.8)
      ).cgPath
    dot.frame = CGRect(x: bounds.midX - 5, y: bounds.midY - radius - 20, width: 10, height: 10)
  }
  func start() {
    link?.invalidate()
    link = CADisplayLink(target: self, selector: #selector(tick))
    link?.add(to: .main, forMode: .common)
  }
  func stop() {
    link?.invalidate()
    link = nil
  }
  @objc private func tick() {
    dot.transform = CATransform3DMakeRotation(
      CACurrentMediaTime().truncatingRemainder(dividingBy: 2) / 2 * .pi * 2, 0, 0, 1)
    setNeedsLayout()
  }
  deinit { link?.invalidate() }
}

final class SettingsRowView: UIView {
  let title = UILabel()
  let detail = UILabel()
  let action = UIButton(type: .system)
  init(title: String, detail: String, actionTitle: String) {
    super.init(frame: .zero)
    backgroundColor = Theme.panel
    layer.cornerRadius = 14
    self.title.text = title
    self.detail.text = detail
    action.setTitle(actionTitle, for: .normal)
    build()
  }
  required init?(coder: NSCoder) { fatalError() }
  private func build() {
    title.textColor = .white
    title.font = UIFont.systemFont(ofSize: 12, weight: .bold)
    title.translatesAutoresizingMaskIntoConstraints = false
    addSubview(title)
    detail.textColor = Theme.muted
    detail.font = UIFont.systemFont(ofSize: 10, weight: .medium)
    detail.translatesAutoresizingMaskIntoConstraints = false
    addSubview(detail)
    action.setTitleColor(Theme.mint, for: .normal)
    action.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 10, weight: .bold)
    action.translatesAutoresizingMaskIntoConstraints = false
    addSubview(action)
    heightAnchor.constraint(equalToConstant: 58).isActive = true
    NSLayoutConstraint.activate([
      title.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
      title.topAnchor.constraint(equalTo: topAnchor, constant: 11),
      detail.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      detail.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 3),
      action.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
      action.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
  }
}

final class LevelCardModel {
  let index: Int
  let definition: LevelDefinition
  let rating: Int
  let unlocked: Bool
  let bestTime: TimeInterval?
  let bestRotations: Int?
  init(index: Int, definition: LevelDefinition, rating: Int, unlocked: Bool) {
    self.index = index
    self.definition = definition
    self.rating = rating
    self.unlocked = unlocked
    bestTime = SessionStore.shared.bestTime(for: index)
    bestRotations = SessionStore.shared.bestRotations(for: index)
  }
  var accessibilityLabel: String {
    var label = "Level \(index + 1), \(definition.name)"
    if !unlocked { label += ", locked" }
    if rating > 0 { label += ", \(rating) stars" }
    return label
  }
}

final class LevelListDataSource: NSObject, UITableViewDataSource {
  var models: [LevelCardModel] = []
  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    models.count
  }
  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "level")
    let model = models[indexPath.row]
    cell.textLabel?.text = String(format: "%02d  %@", model.index + 1, model.definition.name)
    cell.detailTextLabel?.text = model.unlocked ? model.definition.subtitle : TextCatalog.locked
    cell.textLabel?.textColor = model.unlocked ? .white : Theme.dim
    cell.detailTextLabel?.textColor = Theme.muted
    cell.backgroundColor = Theme.panel
    cell.accessibilityLabel = model.accessibilityLabel
    return cell
  }
}

final class OrbitCollectionViewLayout: UICollectionViewFlowLayout {
  override func prepare() {
    super.prepare()
    scrollDirection = .vertical
    minimumLineSpacing = 12
    sectionInset = UIEdgeInsets(top: 8, left: 16, bottom: 16, right: 16)
    itemSize = CGSize(width: max(240, collectionView?.bounds.width ?? 340 - 32), height: 76)
  }
}
