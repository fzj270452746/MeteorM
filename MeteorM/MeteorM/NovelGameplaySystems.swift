import SpriteKit
import UIKit

// MARK: - Chapter Rules

enum NovelMechanic: String, CaseIterable, Codable {
  case constellation
  case escort
  case pulseGate
  case gravityWell
  case movingBarrier
  case shardHunt
  case pressurePlate
  case tideWindow
  case echoTile
  case relicTrial

  var title: String {
    switch self {
    case .constellation: return "CONSTELLATION ORDER"
    case .escort: return "ORBITAL ESCORT"
    case .pulseGate: return "PULSE GATES"
    case .gravityWell: return "GRAVITY WELLS"
    case .movingBarrier: return "MOVING BARRIERS"
    case .shardHunt: return "STAR SHARDS"
    case .pressurePlate: return "PRESSURE PLATES"
    case .tideWindow: return "TIDE WINDOWS"
    case .echoTile: return "ECHO TRAJECTORIES"
    case .relicTrial: return "RELIC TRIAL"
    }
  }

  var shortLabel: String {
    switch self {
    case .constellation: return "ORDER"
    case .escort: return "ESCORT"
    case .pulseGate: return "GATES"
    case .gravityWell: return "WELLS"
    case .movingBarrier: return "WALLS"
    case .shardHunt: return "SHARDS"
    case .pressurePlate: return "PLATES"
    case .tideWindow: return "TIDES"
    case .echoTile: return "ECHO"
    case .relicTrial: return "RELIC"
    }
  }

  var tint: UIColor {
    switch self {
    case .constellation: return Theme.gold
    case .escort: return Theme.mint
    case .pulseGate: return Theme.coral
    case .gravityWell: return UIColor(red: 0.57, green: 0.45, blue: 0.96, alpha: 1)
    case .movingBarrier: return UIColor(red: 0.44, green: 0.80, blue: 0.92, alpha: 1)
    case .shardHunt: return UIColor(red: 1, green: 0.76, blue: 0.31, alpha: 1)
    case .pressurePlate: return UIColor(red: 0.38, green: 0.86, blue: 0.62, alpha: 1)
    case .tideWindow: return UIColor(red: 0.42, green: 0.74, blue: 1, alpha: 1)
    case .echoTile: return UIColor(red: 0.83, green: 0.52, blue: 0.95, alpha: 1)
    case .relicTrial: return .white
    }
  }

  var detail: String {
    switch self {
    case .constellation: return "Land the marked tiles in the constellation order."
    case .escort: return "Keep the small satellite inside the safe orbit while tiles land."
    case .pulseGate: return "A gate opens only during its bright pulse window."
    case .gravityWell: return "The violet well bends nearby trajectories toward its rim."
    case .movingBarrier: return "A drifting wall changes the route every few seconds."
    case .shardHunt: return "Collect every loose star shard without controlling a tile."
    case .pressurePlate: return "A landed tile can hold a plate and open a remote lane."
    case .tideWindow: return "The planet tide periodically favors one half of the world."
    case .echoTile: return "An echo repeats the first rotation after a short delay."
    case .relicTrial: return "A rotating relic changes the scoring rule of the orbit."
    }
  }
}

struct NovelLevelRule: Codable, Equatable {
  let levelIndex: Int
  let mechanics: [NovelMechanic]
  let primary: NovelMechanic
  let sequence: [TileKind]
  let timeLimit: TimeInterval?
  let shardCount: Int
  let gateCount: Int
  let wellCount: Int
  let barrierCount: Int
  let escortRequired: Bool
  let echoDelay: TimeInterval?
  let tidePeriod: TimeInterval?
  let relicReward: String?

  var headline: String { mechanics.map(\.shortLabel).joined(separator: "  /  ") }
  var briefing: String { mechanics.map(\.detail).joined(separator: "\n") }
  var hasTimedPressure: Bool { timeLimit != nil || tidePeriod != nil }
}

enum NovelLevelRuleCatalog {
  static func rule(for index: Int) -> NovelLevelRule {
    let world = index / 15
    let phase = index % 15
    var mechanics: [NovelMechanic] = []
    if world >= 1 && phase >= 2 { mechanics.append(.constellation) }
    if world >= 1 && phase >= 7 { mechanics.append(.shardHunt) }
    if world >= 2 && phase >= 1 { mechanics.append(.pulseGate) }
    if world >= 2 && phase >= 6 { mechanics.append(.pressurePlate) }
    if world >= 3 && phase >= 2 { mechanics.append(.gravityWell) }
    if world >= 3 && phase >= 8 { mechanics.append(.movingBarrier) }
    if world >= 4 && phase >= 3 { mechanics.append(.escort) }
    if world >= 4 && phase >= 9 { mechanics.append(.tideWindow) }
    if world >= 5 && phase >= 3 { mechanics.append(.echoTile) }
    if world >= 6 && phase >= 4 { mechanics.append(.relicTrial) }
    if mechanics.isEmpty { mechanics = [.constellation] }
    let level = LevelCatalog.all[max(0, min(LevelCatalog.all.count - 1, index))]
    let sequence = level.tileTypes.enumerated().sorted { lhs, rhs in
      let lhsKey = (lhs.offset + phase + world) % max(1, level.tileTypes.count)
      let rhsKey = (rhs.offset + phase + world) % max(1, level.tileTypes.count)
      return lhsKey < rhsKey
    }.map(\.element)
    let timeLimit: TimeInterval? =
      mechanics.contains(.tideWindow)
      ? 34 + Double(phase % 4) * 4 : (mechanics.contains(.pulseGate) && phase % 3 == 0 ? 42 : nil)
    return NovelLevelRule(
      levelIndex: index, mechanics: mechanics, primary: mechanics[0], sequence: sequence,
      timeLimit: timeLimit, shardCount: mechanics.contains(.shardHunt) ? 2 + phase % 3 : 0,
      gateCount: mechanics.contains(.pulseGate) ? 1 + phase % 2 : 0,
      wellCount: mechanics.contains(.gravityWell) ? 1 + phase % 2 : 0,
      barrierCount: mechanics.contains(.movingBarrier) ? 1 + phase % 2 : 0,
      escortRequired: mechanics.contains(.escort),
      echoDelay: mechanics.contains(.echoTile) ? 3.2 + Double(phase % 3) * 0.8 : nil,
      tidePeriod: mechanics.contains(.tideWindow) ? 7.0 + Double(phase % 3) : nil,
      relicReward: mechanics.contains(.relicTrial) ? RelicCatalog.relicID(for: index).rawValue : nil
    )
  }

  static func all() -> [NovelLevelRule] {
    (0..<LevelCatalog.all.count).map { index in rule(for: index) }
  }
  static func chapterMechanics(for world: WorldID) -> [NovelMechanic] {
    all().filter { $0.levelIndex / 15 == world.rawValue }.flatMap(\.mechanics).reduce(into: []) {
      result, item in if !result.contains(item) { result.append(item) }
    }
  }
}

// MARK: - Runtime State

struct NovelRuntimeSnapshot: Equatable {
  let elapsed: TimeInterval
  let angle: CGFloat
  let currentSequenceIndex: Int
  let shardsCollected: Int
  let shardsRequired: Int
  let gateOpen: Bool
  let escortIntegrity: Int
  let tidePhase: CGFloat
  let warnings: [String]
  let points: Int
  let combo: Int
  let relic: RelicID?
}

enum NovelRuntimeEvent {
  case snapshot(NovelRuntimeSnapshot)
  case warning(String)
  case shardCollected(Int, Int)
  case gateChanged(Bool)
  case sequenceProgress(Int, Int)
  case escortDamaged(Int)
  case escortLost
  case barrierMoved(Int, CGPoint)
  case echoTriggered
  case relicActivated(RelicID)
  case bonus(Int, String)
  case invalidLanding
}

final class NovelGameplayRuntime {
  let rule: NovelLevelRule
  private(set) var elapsed: TimeInterval = 0
  private(set) var angle: CGFloat = 0
  private(set) var sequenceIndex = 0
  private(set) var shardsCollected = 0
  private(set) var escortIntegrity = 100
  private(set) var gateOpen = true
  private(set) var tidePhase: CGFloat = 0
  private(set) var points = 0
  private(set) var combo = 0
  private(set) var lastRotationTime: TimeInterval = -99
  private(set) var warnings: [String] = []
  private(set) var barrierPositions: [CGPoint] = []
  private var barrierOrigins: [CGPoint] = []
  private(set) var collectedShardIDs: Set<Int> = []
  private(set) var usedPlateIDs: Set<Int> = []
  private(set) var activeRelic: RelicID?
  private var echoAngles: [(time: TimeInterval, angle: CGFloat)] = []
  private var lastGateState = true
  var onEvent: ((NovelRuntimeEvent) -> Void)?

  init(rule: NovelLevelRule, relic: RelicID? = nil) {
    self.rule = rule
    self.activeRelic = relic
    barrierOrigins = (0..<rule.barrierCount).map { index in
      CGPoint(x: CGFloat(index == 0 ? -70 : 70), y: CGFloat(30 + index * 24))
    }
    barrierPositions = barrierOrigins
    if let relic { onEvent?(.relicActivated(relic)) }
  }

  func update(
    delta: TimeInterval, tilePositions: [CGPoint], shardPositions: [CGPoint],
    satellitePosition: CGPoint, angle: CGFloat
  ) {
    elapsed += min(delta, 0.1)
    self.angle = angle
    if let period = rule.tidePeriod {
      tidePhase = CGFloat(
        (elapsed.truncatingRemainder(dividingBy: period)) / period * Double.pi * 2)
      let next = cos(tidePhase) > -0.18
      if next != gateOpen { setGate(open: next) }
    }
    if let limit = rule.timeLimit, elapsed > limit {
      addWarning("TIDE WINDOW CLOSED")
      onEvent?(.warning("Time pressure: return to the targets."))
    }
    if rule.escortRequired {
      updateEscort(satellitePosition: satellitePosition, tilePositions: tilePositions)
    }
    if rule.barrierCount > 0 { updateBarriers() }
    if let delay = rule.echoDelay { processEcho(delay: delay) }
    collectNearbyShards(tilePositions: tilePositions, shardPositions: shardPositions)
    emitSnapshot()
  }

  func rotate(to angle: CGFloat) {
    self.angle = angle
    lastRotationTime = elapsed
    points += 5
    if rule.mechanics.contains(.echoTile) {
      echoAngles.append((elapsed + (rule.echoDelay ?? 3), angle))
    }
    if rule.mechanics.contains(.tideWindow) {
      points += 8
      onEvent?(.bonus(8, "TIDAL ALIGNMENT"))
    }
    emitSnapshot()
  }

  func registerLanding(kind: TileKind, tileIndex: Int, point: CGPoint) -> Bool {
    guard gateOpen else {
      addWarning("PULSE GATE CLOSED")
      onEvent?(.warning("The pulse gate is closed. Let it cycle."))
      return false
    }
    if rule.mechanics.contains(.constellation) {
      guard sequenceIndex < rule.sequence.count else { return true }
      if rule.sequence[sequenceIndex] != kind {
        combo = 0
        addWarning("CONSTELLATION ORDER")
        onEvent?(.invalidLanding)
        return false
      }
      sequenceIndex += 1
      combo += 1
      let bonus = 30 + combo * 15
      points += bonus
      onEvent?(.sequenceProgress(sequenceIndex, rule.sequence.count))
      onEvent?(.bonus(bonus, "CONSTELLATION LINK"))
    }
    combo = max(1, combo + 1)
    points += 100 * combo
    if rule.mechanics.contains(.pressurePlate) && abs(point.x) < 45 {
      usedPlateIDs.insert(tileIndex)
      setGate(open: true)
    }
    if rule.mechanics.contains(.escort) && hypot(point.x, point.y) > 120 { damageEscort(amount: 8) }
    return true
  }

  func collectShard(id: Int) {
    guard !collectedShardIDs.contains(id), id < rule.shardCount else { return }
    collectedShardIDs.insert(id)
    shardsCollected += 1
    combo += 1
    let bonus = 45 + combo * 5
    points += bonus
    onEvent?(.shardCollected(shardsCollected, rule.shardCount))
    onEvent?(.bonus(bonus, "STAR SHARD"))
    emitSnapshot()
  }

  func hitBarrier(index: Int) {
    combo = 0
    addWarning("BARRIER CONTACT")
    points = max(0, points - 20)
    onEvent?(.warning("A moving barrier broke your combo."))
  }
  func hitWell() {
    points += 12
    onEvent?(.bonus(12, "WELL SLING"))
  }
  func setActiveRelic(_ relic: RelicID?) {
    activeRelic = relic
    if let relic { onEvent?(.relicActivated(relic)) }
  }
  var requiredComplete: Bool {
    sequenceIndex >= rule.sequence.count && shardsCollected >= rule.shardCount
      && escortIntegrity > 0
  }
  var failed: Bool {
    escortIntegrity <= 0 || (rule.timeLimit != nil && elapsed > (rule.timeLimit ?? .infinity) + 5)
  }

  private func setGate(open: Bool) {
    gateOpen = open
    guard open != lastGateState else { return }
    lastGateState = open
    onEvent?(.gateChanged(open))
    if !open { addWarning("PULSE GATE CHARGING") }
  }
  private func updateEscort(satellitePosition: CGPoint, tilePositions: [CGPoint]) {
    let danger = tilePositions.contains {
      hypot($0.x - satellitePosition.x, $0.y - satellitePosition.y) < 25
    }
    if danger { damageEscort(amount: 2) }
    if hypot(satellitePosition.x, satellitePosition.y) > 145 { damageEscort(amount: 1) }
  }
  private func damageEscort(amount: Int) {
    escortIntegrity = max(0, escortIntegrity - amount)
    onEvent?(.escortDamaged(escortIntegrity))
    if escortIntegrity == 0 { onEvent?(.escortLost) }
  }
  private func updateBarriers() {
    for index in barrierPositions.indices {
      let origin = barrierOrigins[index]
      let wave = sin(elapsed * (0.8 + Double(index) * 0.18) + Double(index)) * 42
      barrierPositions[index] = CGPoint(x: origin.x, y: origin.y + wave)
      onEvent?(.barrierMoved(index, barrierPositions[index]))
    }
  }
  private func processEcho(delay: TimeInterval) {
    guard let first = echoAngles.first, elapsed >= first.time else { return }
    echoAngles.removeFirst()
    angle = first.angle
    onEvent?(.echoTriggered)
  }
  private func collectNearbyShards(tilePositions: [CGPoint], shardPositions: [CGPoint]) {
    for (index, shard) in shardPositions.enumerated() where !collectedShardIDs.contains(index) {
      if tilePositions.contains(where: { hypot($0.x - shard.x, $0.y - shard.y) < 22 }) {
        collectShard(id: index)
      }
    }
  }
  private func addWarning(_ warning: String) {
    warnings.append(warning)
    if warnings.count > 3 { warnings.removeFirst() }
  }
  private func emitSnapshot() {
    onEvent?(
      .snapshot(
        NovelRuntimeSnapshot(
          elapsed: elapsed, angle: angle, currentSequenceIndex: sequenceIndex,
          shardsCollected: shardsCollected, shardsRequired: rule.shardCount, gateOpen: gateOpen,
          escortIntegrity: escortIntegrity, tidePhase: tidePhase, warnings: warnings,
          points: points, combo: combo, relic: activeRelic)))
  }
}

// MARK: - Physics Props

final class PulseGateNode: SKNode {
  let identifier: Int
  private let bodyNode: SKShapeNode
  private(set) var isOpen = true
  init(identifier: Int, position: CGPoint, color: UIColor) {
    self.identifier = identifier
    bodyNode = SKShapeNode(rectOf: CGSize(width: 12, height: 92), cornerRadius: 6)
    super.init()
    self.position = position
    bodyNode.fillColor = color.withAlphaComponent(0.72)
    bodyNode.strokeColor = .white.withAlphaComponent(0.65)
    bodyNode.lineWidth = 1.5
    bodyNode.zPosition = 6
    addChild(bodyNode)
    physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 12, height: 92))
    physicsBody?.isDynamic = false
    physicsBody?.categoryBitMask = 16
    physicsBody?.collisionBitMask = 1
  }
  required init?(coder: NSCoder) { fatalError() }
  func setOpen(_ open: Bool, animated: Bool = true) {
    isOpen = open
    let action = SKAction.fadeAlpha(to: open ? 0.28 : 0.92, duration: animated ? 0.2 : 0)
    bodyNode.run(action)
    physicsBody?.categoryBitMask = open ? 0 : 16
    bodyNode.strokeColor =
      open ? Theme.mint.withAlphaComponent(0.35) : .white.withAlphaComponent(0.75)
  }
  func pulse() {
    bodyNode.run(
      SKAction.sequence([
        SKAction.scale(to: 1.18, duration: 0.1), SKAction.scale(to: 1, duration: 0.2),
      ]))
  }
}

final class GravityWellNode: SKNode {
  let radius: CGFloat
  private let ring: SKShapeNode
  init(position: CGPoint, radius: CGFloat, color: UIColor) {
    self.radius = radius
    ring = SKShapeNode(circleOfRadius: radius)
    super.init()
    self.position = position
    ring.fillColor = color.withAlphaComponent(0.08)
    ring.strokeColor = color.withAlphaComponent(0.7)
    ring.lineWidth = 2
    addChild(ring)
    let core = SKShapeNode(circleOfRadius: 7)
    core.fillColor = color
    core.strokeColor = .white.withAlphaComponent(0.7)
    core.lineWidth = 1
    addChild(core)
    run(SKAction.repeatForever(SKAction.rotate(byAngle: .pi * 2, duration: 7)))
  }
  required init?(coder: NSCoder) { fatalError() }
  func pull(_ tile: SKNode, strength: CGFloat = 22) {
    let delta = CGVector(dx: position.x - tile.position.x, dy: position.y - tile.position.y)
    let distance = max(12, hypot(delta.dx, delta.dy))
    tile.physicsBody?.applyForce(
      CGVector(dx: delta.dx / distance * strength, dy: delta.dy / distance * strength))
  }
}

final class MovingBarrierNode: SKNode {
  let identifier: Int
  private let bar: SKShapeNode
  init(identifier: Int, position: CGPoint, color: UIColor) {
    self.identifier = identifier
    bar = SKShapeNode(rectOf: CGSize(width: 14, height: 70), cornerRadius: 7)
    super.init()
    self.position = position
    bar.fillColor = color.withAlphaComponent(0.74)
    bar.strokeColor = .white.withAlphaComponent(0.55)
    bar.lineWidth = 1
    addChild(bar)
    physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 14, height: 70))
    physicsBody?.isDynamic = false
    physicsBody?.categoryBitMask = 32
    physicsBody?.collisionBitMask = 1
  }
  required init?(coder: NSCoder) { fatalError() }
  func move(to point: CGPoint) {
    run(SKAction.move(to: point, duration: 0.18))
    physicsBody?.node?.position = point
  }
  func flash() {
    bar.run(
      SKAction.sequence([
        SKAction.fadeAlpha(to: 1, duration: 0.05), SKAction.fadeAlpha(to: 0.65, duration: 0.2),
      ]))
  }
}

final class StarShardNode: SKNode {
  let identifier: Int
  private(set) var collected = false
  init(identifier: Int, position: CGPoint, color: UIColor) {
    self.identifier = identifier
    super.init()
    self.position = position
    let outer = SKShapeNode(circleOfRadius: 9)
    outer.fillColor = color.withAlphaComponent(0.22)
    outer.strokeColor = color
    outer.lineWidth = 1.5
    addChild(outer)
    let inner = SKShapeNode(path: StarShardNode.path())
    inner.fillColor = color
    inner.strokeColor = .white.withAlphaComponent(0.6)
    inner.lineWidth = 1
    inner.setScale(0.58)
    addChild(inner)
    run(
      SKAction.repeatForever(
        SKAction.sequence([
          SKAction.scale(to: 1.12, duration: 0.4), SKAction.scale(to: 0.88, duration: 0.4),
        ])))
  }
  required init?(coder: NSCoder) { fatalError() }
  func collect() {
    guard !collected else { return }
    collected = true
    removeAllActions()
    run(
      SKAction.group([
        SKAction.scale(to: 1.8, duration: 0.18), SKAction.fadeOut(withDuration: 0.22),
      ]))
  }
  private static func path() -> CGPath {
    let path = UIBezierPath()
    for index in 0..<10 {
      let radius: CGFloat = index.isMultiple(of: 2) ? 9 : 4
      let angle = -CGFloat.pi / 2 + CGFloat(index) * CGFloat.pi / 5
      let point = CGPoint(x: cos(angle) * radius, y: sin(angle) * radius)
      if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
    }
    path.close()
    return path.cgPath
  }
}

final class EscortSatelliteNode: SKNode {
  private let body: SKShapeNode
  private let halo: SKShapeNode
  private(set) var integrity: Int = 100
  init(color: UIColor) {
    body = SKShapeNode(circleOfRadius: 8)
    halo = SKShapeNode(circleOfRadius: 17)
    super.init()
    body.fillColor = color
    body.strokeColor = .white
    body.lineWidth = 1
    halo.fillColor = .clear
    halo.strokeColor = color.withAlphaComponent(0.36)
    halo.lineWidth = 2
    addChild(halo)
    addChild(body)
    run(SKAction.repeatForever(SKAction.rotate(byAngle: .pi * 2, duration: 3)))
  }
  required init?(coder: NSCoder) { fatalError() }
  func orbit(time: TimeInterval, radius: CGFloat = 92) {
    position = CGPoint(x: cos(time * 0.75) * radius, y: sin(time * 0.75) * radius)
  }
  func damage(to value: Int) {
    integrity = max(0, integrity - value)
    body.run(
      SKAction.sequence([
        SKAction.scale(to: 1.5, duration: 0.08), SKAction.scale(to: 1, duration: 0.14),
      ]))
  }
}

final class PressurePlateNode: SKNode {
  let identifier: Int
  private let plate: SKShapeNode
  private(set) var pressed = false
  init(identifier: Int, position: CGPoint, color: UIColor) {
    self.identifier = identifier
    plate = SKShapeNode(rectOf: CGSize(width: 42, height: 16), cornerRadius: 5)
    super.init()
    self.position = position
    plate.fillColor = color.withAlphaComponent(0.18)
    plate.strokeColor = color.withAlphaComponent(0.75)
    plate.lineWidth = 2
    addChild(plate)
  }
  required init?(coder: NSCoder) { fatalError() }
  func press() {
    guard !pressed else { return }
    pressed = true
    plate.fillColor = Theme.mint.withAlphaComponent(0.72)
    plate.run(
      SKAction.sequence([
        SKAction.scale(to: 1.1, duration: 0.1), SKAction.scale(to: 1, duration: 0.1),
      ]))
  }
}

final class EchoRotationIndicator: SKNode {
  private let label: SKLabelNode
  override init() {
    label = SKLabelNode(fontNamed: "Menlo-Bold")
    super.init()
    label.text = "ECHO"
    label.fontSize = 9
    label.fontColor = Theme.mint
    label.horizontalAlignmentMode = .center
    label.verticalAlignmentMode = .center
    addChild(label)
    alpha = 0
    zPosition = 30
  }
  required init?(coder: NSCoder) { fatalError() }
  func show() {
    removeAllActions()
    alpha = 1
    run(
      SKAction.sequence([
        SKAction.scale(to: 1.35, duration: 0.12), SKAction.fadeOut(withDuration: 0.5),
      ]))
  }
}

// MARK: - Relics and Meta Progression

enum RelicID: String, CaseIterable, Codable {
  case compass = "COMPASS OF CALM"
  case amber = "AMBER SPRING"
  case prism = "PRISM LENS"
  case anchor = "TIDAL ANCHOR"
  case lantern = "VOID LANTERN"
  case chronometer = "QUIET CHRONOMETER"
  case cartographer = "STAR CARTOGRAPHER"
  case twinCore = "TWIN CORE"

  var title: String { rawValue }
  var detail: String {
    switch self {
    case .compass: return "The first rotation of a level is free."
    case .amber: return "Bumper contacts add a small combo instead of breaking it."
    case .prism: return "One pulse gate stays open for an extra beat."
    case .anchor: return "Tide windows move 20% slower."
    case .lantern: return "The first shard is revealed before the drop."
    case .chronometer: return "The result screen records a ghost run."
    case .cartographer: return "Hidden tunnels glow when the planet is aligned."
    case .twinCore: return "A second mistake is forgiven in constellation trials."
    }
  }
  var icon: String {
    switch self {
    case .compass: return "◎"
    case .amber: return "◇"
    case .prism: return "△"
    case .anchor: return "⌁"
    case .lantern: return "◉"
    case .chronometer: return "◷"
    case .cartographer: return "⌖"
    case .twinCore: return "◈"
    }
  }
}

enum RelicCatalog {
  static func relicID(for index: Int) -> RelicID {
    RelicID.allCases[(index / 15 + index) % RelicID.allCases.count]
  }
  static func allDescriptions() -> [(RelicID, String)] { RelicID.allCases.map { ($0, $0.detail) } }
}

final class RelicStore {
  static let shared = RelicStore()
  private let defaults = UserDefaults.standard
  private let ownedKey = "meteor.relics.owned"
  private let equippedKey = "meteor.relics.equipped"
  private init() {}
  private var rawOwned: [String] { defaults.stringArray(forKey: ownedKey) ?? [] }
  var owned: [RelicID] { rawOwned.compactMap(RelicID.init(rawValue:)) }
  var equipped: RelicID? {
    guard let value = defaults.string(forKey: equippedKey) else { return nil }
    return RelicID(rawValue: value)
  }
  @discardableResult func unlock(_ relic: RelicID) -> Bool {
    guard !owned.contains(relic) else { return false }
    defaults.set(rawOwned + [relic.rawValue], forKey: ownedKey)
    return true
  }
  func equip(_ relic: RelicID?) {
    guard relic == nil || owned.contains(relic!) else { return }
    defaults.set(relic?.rawValue, forKey: equippedKey)
  }
  func has(_ relic: RelicID) -> Bool { owned.contains(relic) }
  func reset() {
    defaults.removeObject(forKey: ownedKey)
    defaults.removeObject(forKey: equippedKey)
  }
}

struct OrbitContract: Codable, Equatable {
  enum Kind: String, Codable, CaseIterable {
    case landTiles, collectShards, useNoBumper, rotatePrecisely, finishQuickly, protectEscort,
      linkCombo
  }
  let id: String
  let kind: Kind
  let title: String
  let detail: String
  let target: Int
  let reward: Int
  var progress: Int
  var completed: Bool { progress >= target }
  mutating func advance(_ value: Int = 1) { progress = min(target, progress + value) }
}

enum ContractBoard {
  static func today() -> [OrbitContract] {
    let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
    let kinds = OrbitContract.Kind.allCases
    return (0..<3).map { index in
      let kind = kinds[(day + index * 3) % kinds.count]
      let target = kind == .linkCombo ? 4 : (kind == .collectShards ? 5 : 3)
      let titles: [OrbitContract.Kind: (String, String)] = [
        .landTiles: ("LANDMARK BUILDER", "Land three required tiles."),
        .collectShards: ("SHARD SCOUT", "Collect five star shards."),
        .useNoBumper: ("CLEAN ENGINE", "Finish a level without a bumper."),
        .rotatePrecisely: ("MICRO PILOT", "Finish within the recommended turns."),
        .finishQuickly: ("QUICK ORBIT", "Finish a level under thirty seconds."),
        .protectEscort: ("SENTINEL", "Finish with the escort above 70 integrity."),
        .linkCombo: ("CONSTELLATION LINK", "Create a four-step landing combo."),
      ]
      let copy = titles[kind] ?? ("ORBIT CONTRACT", "Complete the assigned orbit.")
      return OrbitContract(
        id: "(day)-(index)", kind: kind, title: copy.0, detail: copy.1, target: target,
        reward: 40 + index * 20, progress: 0)
    }
  }
}

final class ContractStore {
  static let shared = ContractStore()
  private let defaults = UserDefaults.standard
  private let key = "meteor.contracts"
  private init() {}
  var contracts: [OrbitContract] {
    guard let data = defaults.data(forKey: key),
      let value = try? JSONDecoder().decode([OrbitContract].self, from: data),
      value.first?.id.hasPrefix(dayPrefix) == true
    else { return ContractBoard.today() }
    return value
  }
  private var dayPrefix: String {
    "\(Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0)-"
  }
  func advance(kind: OrbitContract.Kind, amount: Int = 1) {
    var current = contracts
    for index in current.indices where current[index].kind == kind {
      current[index].advance(amount)
    }
    persist(current)
  }
  func claim(_ id: String) -> Int {
    let current = contracts
    guard let index = current.firstIndex(where: { $0.id == id && $0.completed }),
      !claimedIDs.contains(id)
    else { return 0 }
    var updated = claimedIDs
    updated.insert(id)
    defaults.set(Array(updated), forKey: "meteor.contracts.claimed")
    persist(current)
    return current[index].reward
  }
  private var claimedIDs: Set<String> {
    Set(defaults.stringArray(forKey: "meteor.contracts.claimed") ?? [])
  }
  private func persist(_ value: [OrbitContract]) {
    if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key) }
  }
}

final class OrbitEconomy {
  static let shared = OrbitEconomy()
  private let defaults = UserDefaults.standard
  private init() {}
  var dust: Int {
    get { defaults.integer(forKey: "meteor.dust") }
    set { defaults.set(max(0, newValue), forKey: "meteor.dust") }
  }
  var totalShards: Int {
    get { defaults.integer(forKey: "meteor.shards.total") }
    set { defaults.set(max(0, newValue), forKey: "meteor.shards.total") }
  }
  var rankXP: Int {
    get { defaults.integer(forKey: "meteor.rank.xp") }
    set { defaults.set(max(0, newValue), forKey: "meteor.rank.xp") }
  }
  var rank: Int { max(1, rankXP / 500 + 1) }
  func reward(level: Int, rating: Int, points: Int) {
    dust += 10 + rating * 15 + points / 100
    rankXP += 40 + rating * 35
    ContractStore.shared.advance(kind: .landTiles)
  }
  func addShards(_ count: Int) {
    totalShards += count
    ContractStore.shared.advance(kind: .collectShards, amount: count)
  }
}

struct ExpeditionRecord: Codable, Equatable {
  let world: Int
  let bestStars: Int
  let bestScore: Int
  let lastPlayed: Date
}

final class ExpeditionStore {
  static let shared = ExpeditionStore()
  private let defaults = UserDefaults.standard
  private let key = "meteor.expeditions"
  private init() {}
  private var records: [ExpeditionRecord] {
    guard let data = defaults.data(forKey: key),
      let value = try? JSONDecoder().decode([ExpeditionRecord].self, from: data)
    else { return [] }
    return value
  }
  func record(world: Int, stars: Int, score: Int) {
    var values = records
    let current = values.first(where: { $0.world == world })
    let next = ExpeditionRecord(
      world: world, bestStars: max(stars, current?.bestStars ?? 0),
      bestScore: max(score, current?.bestScore ?? 0), lastPlayed: Date())
    values.removeAll { $0.world == world }
    values.append(next)
    if let data = try? JSONEncoder().encode(values) { defaults.set(data, forKey: key) }
  }
  func record(for world: Int) -> ExpeditionRecord? { records.first { $0.world == world } }
  var totalStars: Int { records.reduce(0) { $0 + $1.bestStars } }
}

// MARK: - Route Planning and Analytics

struct RouteNode: Hashable {
  let id: String
  let position: CGPoint
  let label: String
}
struct RouteEdge: Hashable {
  let from: String
  let to: String
  let rotation: Int
  let risk: Int
}

final class RoutePlanner {
  let nodes: [RouteNode]
  let edges: [RouteEdge]
  init(level: LevelDefinition) {
    let builtNodes = level.targetPositions.enumerated().map {
      RouteNode(
        id: "target-\($0.offset)", position: $0.element, label: level.tileTypes[$0.offset].rawValue)
    }
    nodes = builtNodes
    edges = builtNodes.enumerated().flatMap { index, node in
      builtNodes.dropFirst(index + 1).map { other in
        RouteEdge(
          from: node.id, to: other.id,
          rotation: Int(
            abs(atan2(other.position.y - node.position.y, other.position.x - node.position.x))
              / (.pi / 2)),
          risk: Int(
            min(
              9, hypot(other.position.x - node.position.x, other.position.y - node.position.y) / 25)
          ))
      }
    }
  }
  func safestPath(from start: CGPoint) -> [RouteNode] {
    nodes.sorted {
      hypot($0.position.x - start.x, $0.position.y - start.y)
        < hypot($1.position.x - start.x, $1.position.y - start.y)
    }
  }
  func routeRisk(_ path: [RouteNode]) -> Int {
    guard path.count > 1 else { return 0 }
    return zip(path, path.dropFirst()).reduce(0) { total, pair in
      total
        + (edges.first {
          $0.from == pair.0.id && $0.to == pair.1.id || $0.from == pair.1.id && $0.to == pair.0.id
        }?.risk ?? 4)
    }
  }
}

struct DailyOrbitSeed: Hashable {
  let day: Int
  let level: Int
  let modifier: NovelMechanic
  let signature: String
}

enum DailyOrbitGenerator {
  static func seed(date: Date = Date()) -> DailyOrbitSeed {
    let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
    let level = (day * 17 + 3) % LevelCatalog.all.count
    let modifier = NovelMechanic.allCases[(day * 5) % NovelMechanic.allCases.count]
    return DailyOrbitSeed(
      day: day, level: level, modifier: modifier,
      signature: "DAY-\(day)-\(level)-\(modifier.rawValue.uppercased())")
  }
  static func briefing(date: Date = Date()) -> String {
    let seed = seed(date: date)
    return "\(seed.signature)\n\(seed.modifier.title)\nA deterministic orbit for every pilot today."
  }
}

final class RunChallengeTracker {
  private(set) var landed = 0
  private(set) var shards = 0
  private(set) var rotations = 0
  private(set) var bumperHits = 0
  private(set) var clean = true
  private(set) var fastest: TimeInterval = .infinity
  func reset() {
    landed = 0
    shards = 0
    rotations = 0
    bumperHits = 0
    clean = true
    fastest = .infinity
  }
  func rotation() { rotations += 1 }
  func landing() { landed += 1 }
  func shard() { shards += 1 }
  func bumper() {
    bumperHits += 1
    clean = false
  }
  func finish(time: TimeInterval) { fastest = min(fastest, time) }
  func contractProgress(for kind: OrbitContract.Kind) -> Int {
    switch kind {
    case .landTiles: return landed
    case .collectShards: return shards
    case .useNoBumper: return bumperHits == 0 ? 1 : 0
    case .rotatePrecisely: return rotations
    case .finishQuickly: return fastest < 30 ? 1 : 0
    case .protectEscort: return clean ? 1 : 0
    case .linkCombo: return landed
    }
  }
}

// MARK: - Presentation Models

struct WorldJourneyCard {
  let world: WorldDefinition
  let stars: Int
  let discoveredMechanics: [NovelMechanic]
  let progress: Double
  let isUnlocked: Bool
  var progressText: String { "\(Int(progress * 100))% SURVEYED" }
}

enum WorldJourneyFactory {
  static func cards(progress: ProgressStore = ProgressStore()) -> [WorldJourneyCard] {
    WorldCatalog.all.map { world in
      let completed = world.range.filter { progress.rating(for: $0) > 0 }.count
      return WorldJourneyCard(
        world: world, stars: world.range.reduce(0) { $0 + progress.rating(for: $1) },
        discoveredMechanics: NovelLevelRuleCatalog.chapterMechanics(for: world.id),
        progress: Double(completed) / Double(world.range.count),
        isUnlocked: progress.completedCount >= world.unlockStars / 3)
    }
  }
}

final class NovelDebugSuite {
  struct Report {
    let catalogIssues: Int
    let rules: Int
    let invalidRules: Int
    let uniqueMechanics: Int
    let message: String
  }
  static func run() -> Report {
    let issues = LevelValidator.validateCatalog()
    let rules = NovelLevelRuleCatalog.all()
    let invalid = rules.filter { $0.mechanics.isEmpty || $0.sequence.isEmpty }.count
    let unique = Set(rules.flatMap(\.mechanics)).count
    return Report(
      catalogIssues: issues.count, rules: rules.count, invalidRules: invalid,
      uniqueMechanics: unique,
      message:
        "\(rules.count) rule profiles / \(unique) mechanics / \(issues.count) validation entries")
  }
}
