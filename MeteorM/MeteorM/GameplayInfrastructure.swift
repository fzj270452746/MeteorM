import SpriteKit
import UIKit

enum GamePhase: String, CaseIterable {
  case boot
  case menu
  case briefing
  case observing
  case dropping
  case rotating
  case resolving
  case paused
  case complete
  case failed
  case results
}

enum GameCommand: Equatable {
  case startLevel(Int)
  case rotateLeft
  case rotateRight
  case rotate(CGFloat)
  case pause
  case resume
  case retry
  case next
  case quit
  case openTutorial
  case openSettings
  case openAchievements
  case openDailyChallenge
}

protocol CommandHandler: AnyObject {
  func handle(command: GameCommand)
}

final class CommandRouter {
  static let shared = CommandRouter()
  private var handlers: [ObjectIdentifier: WeakCommandHandler] = [:]
  private let queue = DispatchQueue(label: "meteor.command.router", attributes: .concurrent)
  private init() {}
  func register(_ handler: CommandHandler) {
    queue.async(flags: .barrier) {
      self.handlers[ObjectIdentifier(handler)] = WeakCommandHandler(handler)
    }
  }
  func unregister(_ handler: CommandHandler) {
    queue.async(flags: .barrier) { self.handlers.removeValue(forKey: ObjectIdentifier(handler)) }
  }
  func send(_ command: GameCommand) {
    queue.async {
      self.handlers.values.compactMap { $0.value }.forEach { $0.handle(command: command) }
    }
  }
}

private final class WeakCommandHandler {
  weak var value: CommandHandler?
  init(_ value: CommandHandler) { self.value = value }
}

final class PhaseMachine {
  private(set) var phase: GamePhase = .boot
  private var transitions: [GamePhase: Set<GamePhase>] = [
    .boot: [.menu],
    .menu: [.briefing, .observing],
    .briefing: [.observing, .menu],
    .observing: [.dropping, .paused, .menu],
    .dropping: [.rotating, .resolving, .paused, .failed],
    .rotating: [.dropping, .resolving, .paused, .failed],
    .resolving: [.dropping, .complete, .failed, .paused],
    .paused: [.observing, .dropping, .rotating, .resolving, .menu, .failed],
    .complete: [.results],
    .failed: [.results],
    .results: [.menu, .briefing, .observing],
  ]
  var onTransition: ((GamePhase, GamePhase) -> Void)?
  @discardableResult func move(to next: GamePhase) -> Bool {
    guard transitions[phase]?.contains(next) == true else { return false }
    let previous = phase
    phase = next
    onTransition?(previous, next)
    return true
  }
  func force(_ next: GamePhase) {
    let previous = phase
    phase = next
    onTransition?(previous, next)
  }
  func canMove(to next: GamePhase) -> Bool { transitions[phase]?.contains(next) == true }
  func reset() { force(.boot) }
}

struct ObjectiveProgress: Equatable {
  let identifier: String
  let title: String
  let target: Int
  var current: Int
  let optional: Bool
  var isComplete: Bool { current >= target }
  var percentage: Double { target == 0 ? 1 : min(1, Double(current) / Double(target)) }
}

final class ObjectiveTracker {
  private(set) var objectives: [ObjectiveProgress] = []
  var onUpdate: (([ObjectiveProgress]) -> Void)?
  func configure(_ objectives: [ObjectiveProgress]) {
    self.objectives = objectives
    onUpdate?(objectives)
  }
  @discardableResult func advance(identifier: String, by amount: Int = 1) -> Bool {
    guard let index = objectives.firstIndex(where: { $0.identifier == identifier }) else {
      return false
    }
    objectives[index].current += amount
    onUpdate?(objectives)
    return objectives[index].isComplete
  }
  @discardableResult func set(identifier: String, current: Int) -> Bool {
    guard let index = objectives.firstIndex(where: { $0.identifier == identifier }) else {
      return false
    }
    objectives[index].current = current
    onUpdate?(objectives)
    return objectives[index].isComplete
  }
  var requiredComplete: Bool { objectives.filter { !$0.optional }.allSatisfy { $0.isComplete } }
  var optionalComplete: Bool { objectives.filter { $0.optional }.allSatisfy { $0.isComplete } }
  var stars: Int {
    requiredComplete
      ? (optionalComplete ? 3 : objectives.filter { $0.isComplete }.count > 1 ? 2 : 1) : 0
  }
}

enum ObjectiveFactory {
  static func forLevel(_ level: LevelDefinition, index: Int) -> [ObjectiveProgress] {
    var result = [
      ObjectiveProgress(
        identifier: "land", title: "LAND REQUIRED TILES", target: level.tileTypes.count, current: 0,
        optional: false)
    ]
    let world = WorldCatalog.world(for: index)
    if world.mechanic == .bumper || !level.bumpers.isEmpty {
      result.append(
        ObjectiveProgress(
          identifier: "bounce", title: "TRIGGER A BUMPER", target: 1, current: 0, optional: true))
    }
    if index % 3 == 0 {
      result.append(
        ObjectiveProgress(
          identifier: "turns", title: "STAY UNDER TURN LIMIT", target: level.recommendedTurns,
          current: level.recommendedTurns, optional: true))
    }
    if index >= 30 {
      result.append(
        ObjectiveProgress(
          identifier: "observe", title: "WAIT FOR EVERY DROP", target: level.tileTypes.count,
          current: 0, optional: true))
    }
    return result
  }
}

struct TerrainNodeSpec {
  enum Kind: String, CaseIterable {
    case ground, valley, ridge, tunnel, ramp, crater, wall, movingWall, hole, bumper, target, spawn,
      hazard
  }
  let identifier: String
  let kind: Kind
  let position: CGPoint
  let size: CGSize
  let rotation: CGFloat
  let material: TerrainMaterial
  let isPassable: Bool
  let metadata: [String: String]
}

enum TerrainMaterial: String, CaseIterable {
  case moss, stone, crystal, copper, ice, lava, void, gold
  var friction: CGFloat {
    switch self {
    case .moss: return 0.72
    case .stone: return 0.85
    case .crystal: return 0.35
    case .copper: return 0.55
    case .ice: return 0.12
    case .lava: return 0.65
    case .void: return 0.0
    case .gold: return 0.48
    }
  }
  var tint: UIColor {
    switch self {
    case .moss: return UIColor(red: 0.18, green: 0.43, blue: 0.35, alpha: 1)
    case .stone: return UIColor(red: 0.32, green: 0.38, blue: 0.46, alpha: 1)
    case .crystal: return UIColor(red: 0.39, green: 0.76, blue: 0.88, alpha: 1)
    case .copper: return UIColor(red: 0.64, green: 0.34, blue: 0.19, alpha: 1)
    case .ice: return UIColor(red: 0.62, green: 0.86, blue: 0.96, alpha: 1)
    case .lava: return Theme.coral
    case .void: return Theme.ink
    case .gold: return Theme.gold
    }
  }
}

final class TerrainLayout {
  private(set) var nodes: [TerrainNodeSpec] = []
  func add(_ node: TerrainNodeSpec) { nodes.append(node) }
  func remove(identifier: String) { nodes.removeAll { $0.identifier == identifier } }
  func node(identifier: String) -> TerrainNodeSpec? { nodes.first { $0.identifier == identifier } }
  func nodes(kind: TerrainNodeSpec.Kind) -> [TerrainNodeSpec] { nodes.filter { $0.kind == kind } }
  func encode() -> [[String: Any]] {
    nodes.map {
      [
        "id": $0.identifier, "kind": $0.kind.rawValue, "x": $0.position.x, "y": $0.position.y,
        "width": $0.size.width, "height": $0.size.height, "rotation": $0.rotation,
        "material": $0.material.rawValue, "passable": $0.isPassable, "metadata": $0.metadata,
      ]
    }
  }
}

enum TerrainFactory {
  static func basicPlanet() -> TerrainLayout {
    let layout = TerrainLayout()
    layout.add(
      TerrainNodeSpec(
        identifier: "planet-ground", kind: .ground, position: .zero,
        size: CGSize(width: 264, height: 264), rotation: 0, material: .moss, isPassable: false,
        metadata: [:]))
    layout.add(
      TerrainNodeSpec(
        identifier: "north-ridge", kind: .ridge, position: CGPoint(x: 0, y: 82),
        size: CGSize(width: 112, height: 12), rotation: 0, material: .stone, isPassable: false,
        metadata: ["height": "0.4"]))
    layout.add(
      TerrainNodeSpec(
        identifier: "south-valley", kind: .valley, position: CGPoint(x: 0, y: -66),
        size: CGSize(width: 126, height: 38), rotation: 0, material: .moss, isPassable: true,
        metadata: ["depth": "0.8"]))
    return layout
  }
  static func layout(for level: LevelDefinition, index: Int) -> TerrainLayout {
    let layout = basicPlanet()
    for (offset, point) in level.hazards.enumerated() {
      layout.add(
        TerrainNodeSpec(
          identifier: "hazard-\(offset)", kind: .hazard, position: point,
          size: CGSize(width: 34, height: 34), rotation: 0, material: .lava, isPassable: false,
          metadata: ["critical": "true"]))
    }
    for (offset, point) in level.bumpers.enumerated() {
      layout.add(
        TerrainNodeSpec(
          identifier: "bumper-\(offset)", kind: .bumper, position: point,
          size: CGSize(width: 28, height: 28), rotation: 0, material: .gold, isPassable: true,
          metadata: ["restitution": "1.35"]))
    }
    let world = WorldCatalog.world(for: index)
    if world.mechanic == .tunnel || index % 7 == 0 {
      layout.add(
        TerrainNodeSpec(
          identifier: "tunnel-mouth", kind: .tunnel, position: CGPoint(x: -76, y: -12),
          size: CGSize(width: 28, height: 45), rotation: 0, material: .void, isPassable: true,
          metadata: ["exit": "east"]))
    }
    if world.mechanic == .valley || index % 5 == 0 {
      layout.add(
        TerrainNodeSpec(
          identifier: "guide-ridge", kind: .ridge, position: CGPoint(x: 52, y: -44),
          size: CGSize(width: 46, height: 9), rotation: .pi / 8, material: .stone,
          isPassable: false, metadata: [:]))
    }
    if world.mechanic == .coreHole || index % 9 == 0 {
      layout.add(
        TerrainNodeSpec(
          identifier: "planet-core", kind: .hole, position: CGPoint.zero,
          size: CGSize(width: 36, height: 36), rotation: 0, material: .void, isPassable: true,
          metadata: ["goal": "true"]))
    }
    return layout
  }
}

struct SpawnScheduleItem {
  let tile: TileKind
  let delay: TimeInterval
  let position: CGPoint
  let initialVelocity: CGVector
  let tag: String
}

final class SpawnScheduler {
  private(set) var items: [SpawnScheduleItem] = []
  private(set) var spawnedTags: Set<String> = []
  var onSpawn: ((SpawnScheduleItem) -> Void)?
  func configure(level: LevelDefinition) {
    items = level.tileTypes.enumerated().map { index, kind in
      SpawnScheduleItem(
        tile: kind, delay: 0.5 + Double(index) * 1.0, position: level.spawnPositions[index],
        initialVelocity: CGVector(dx: 0, dy: -4), tag: "tile-\(index)")
    }
    spawnedTags.removeAll()
  }
  func update(time: TimeInterval) {
    items.filter { $0.delay <= time && !spawnedTags.contains($0.tag) }.forEach {
      spawnedTags.insert($0.tag)
      onSpawn?($0)
    }
  }
  var allSpawned: Bool { !items.isEmpty && spawnedTags.count == items.count }
  func nextItem(after time: TimeInterval) -> SpawnScheduleItem? {
    items.filter { $0.delay > time }.min { $0.delay < $1.delay }
  }
  func reset() { spawnedTags.removeAll() }
}

struct TargetDefinition {
  let identifier: String
  let kind: TileKind
  let position: CGPoint
  let radius: CGFloat
  let label: String
  let acceptsHeavy: Bool
}

final class TargetRegistry {
  private(set) var definitions: [TargetDefinition] = []
  private(set) var filled: Set<String> = []
  var onFill: ((TargetDefinition) -> Void)?
  func configure(level: LevelDefinition) {
    definitions = level.targetPositions.enumerated().map { index, point in
      TargetDefinition(
        identifier: "target-\(index)", kind: level.tileTypes[index], position: point, radius: 25,
        label: level.tileTypes[index].rawValue, acceptsHeavy: true)
    }
    filled.removeAll()
  }
  func match(kind: TileKind, point: CGPoint, speed: CGFloat) -> TargetDefinition? {
    definitions.first {
      !filled.contains($0.identifier) && $0.kind == kind
        && hypot(point.x - $0.position.x, point.y - $0.position.y) <= $0.radius && speed < 18
    }
  }
  func fill(_ definition: TargetDefinition) {
    guard !filled.contains(definition.identifier) else { return }
    filled.insert(definition.identifier)
    onFill?(definition)
  }
  var complete: Bool { !definitions.isEmpty && filled.count == definitions.count }
  var remaining: [TargetDefinition] { definitions.filter { !filled.contains($0.identifier) } }
}

struct HazardDefinition {
  enum Effect: String, CaseIterable { case fail, slow, reverse, scramble, scorePenalty }
  let identifier: String
  let position: CGPoint
  let radius: CGFloat
  let effect: Effect
  let intensity: CGFloat
  let warning: String
}

final class HazardRegistry {
  private(set) var hazards: [HazardDefinition] = []
  var onHit: ((HazardDefinition, TileKind) -> Void)?
  func configure(level: LevelDefinition) {
    hazards = level.hazards.enumerated().map { index, point in
      HazardDefinition(
        identifier: "hazard-\(index)", position: point, radius: 18,
        effect: index % 2 == 0 ? .fail : .slow, intensity: 1, warning: "CRITICAL ORBIT")
    }
  }
  func hazard(at point: CGPoint) -> HazardDefinition? {
    hazards.first { hypot(point.x - $0.position.x, point.y - $0.position.y) <= $0.radius }
  }
  func hit(kind: TileKind, point: CGPoint) {
    if let hazard = hazard(at: point) { onHit?(hazard, kind) }
  }
}

struct BumperDefinition {
  let identifier: String
  let position: CGPoint
  let radius: CGFloat
  let restitution: CGFloat
  let color: UIColor
}

final class BumperRegistry {
  private(set) var bumpers: [BumperDefinition] = []
  private(set) var hitCount = 0
  var onBounce: ((BumperDefinition, TileKind) -> Void)?
  func configure(level: LevelDefinition) {
    bumpers = level.bumpers.enumerated().map { index, point in
      BumperDefinition(
        identifier: "bumper-\(index)", position: point, radius: 15, restitution: 1.35,
        color: Theme.gold)
    }
    hitCount = 0
  }
  func bumper(at point: CGPoint) -> BumperDefinition? {
    bumpers.first { hypot(point.x - $0.position.x, point.y - $0.position.y) <= $0.radius }
  }
  func hit(kind: TileKind, point: CGPoint) {
    guard let bumper = bumper(at: point) else { return }
    hitCount += 1
    onBounce?(bumper, kind)
  }
}

struct MissionModifier {
  enum Kind: String, CaseIterable {
    case rotationLimit, timeLimit, noFailure, noBumper, exactOrder, gravityLock, mirroredWorld,
      doubleSpeed
  }
  let kind: Kind
  let value: Double
  let title: String
  let detail: String
}

enum MissionModifierFactory {
  static func modifiers(for level: Int) -> [MissionModifier] {
    var result: [MissionModifier] = []
    if level >= 9 {
      result.append(
        MissionModifier(
          kind: .rotationLimit, value: Double(3 + level / 10), title: "TURN LIMIT",
          detail: "Complete within the highlighted turn count."))
    }
    if level >= 17 && level % 4 == 1 {
      result.append(
        MissionModifier(
          kind: .noFailure, value: 1, title: "CLEAN RUN",
          detail: "No tile may leave the playable ring."))
    }
    if level >= 32 && level % 5 == 0 {
      result.append(
        MissionModifier(
          kind: .exactOrder, value: 1, title: "IN ORDER",
          detail: "Land the tiles in their arrival order."))
    }
    if level >= 48 && level % 3 == 0 {
      result.append(
        MissionModifier(
          kind: .noBumper, value: 1, title: "NO BOUNCE", detail: "Leave every bumper untouched."))
    }
    if level >= 70 {
      result.append(
        MissionModifier(
          kind: .gravityLock, value: 2, title: "LOCKED AXIS",
          detail: "Only two gravity directions are safe."))
    }
    if level >= 90 && level % 2 == 0 {
      result.append(
        MissionModifier(
          kind: .doubleSpeed, value: 1.35, title: "QUICK ORBIT",
          detail: "The planet moves faster than usual."))
    }
    return result
  }
}

final class MissionEvaluator {
  private(set) var modifiers: [MissionModifier] = []
  private(set) var violated: Set<MissionModifier.Kind> = []
  func configure(level: Int) {
    modifiers = MissionModifierFactory.modifiers(for: level)
    violated.removeAll()
  }
  func registerRotation(count: Int) {
    if let limit = modifiers.first(where: { $0.kind == .rotationLimit }),
      Double(count) > limit.value
    {
      violated.insert(.rotationLimit)
    }
  }
  func registerFailure() {
    if modifiers.contains(where: { $0.kind == .noFailure }) { violated.insert(.noFailure) }
  }
  func registerBumper() {
    if modifiers.contains(where: { $0.kind == .noBumper }) { violated.insert(.noBumper) }
  }
  func registerDirection(angle: CGFloat) {
    if modifiers.contains(where: { $0.kind == .gravityLock })
      && ![0, .pi / 2, .pi, .pi * 1.5].contains(where: {
        abs(GravityMath.normalizedAngle(angle) - $0) < 0.1
      })
    {
      violated.insert(.gravityLock)
    }
  }
  var perfect: Bool { violated.isEmpty }
  var remaining: [MissionModifier] { modifiers.filter { !violated.contains($0.kind) } }
}

struct LevelSessionSnapshot {
  let levelIndex: Int
  let phase: GamePhase
  let elapsed: TimeInterval
  let rotations: Int
  let landed: Int
  let required: Int
  let bumperHits: Int
  let gravityDirection: String
  let score: ScoreBreakdown
  let objectives: [ObjectiveProgress]
}

final class LevelSessionCoordinator {
  let levelIndex: Int
  let level: LevelDefinition
  let phaseMachine = PhaseMachine()
  let objectives = ObjectiveTracker()
  let scheduler = SpawnScheduler()
  let targets = TargetRegistry()
  let hazards = HazardRegistry()
  let bumpers = BumperRegistry()
  let mission = MissionEvaluator()
  let recorder = OrbitRecorder()
  let replay = ReplayBuffer()
  let collisions = CollisionHistory()
  private(set) var landed = 0
  private(set) var elapsed: TimeInterval = 0
  private(set) var failed = false
  var onSnapshot: ((LevelSessionSnapshot) -> Void)?
  init(level: LevelDefinition, levelIndex: Int) {
    self.level = level
    self.levelIndex = levelIndex
    configure()
  }
  private func configure() {
    objectives.configure(ObjectiveFactory.forLevel(level, index: levelIndex))
    scheduler.configure(level: level)
    targets.configure(level: level)
    hazards.configure(level: level)
    bumpers.configure(level: level)
    mission.configure(level: levelIndex)
    recorder.start()
    replay.begin()
    phaseMachine.onTransition = { [weak self] _, next in
      EventBus.shared.publish(
        .levelStarted, level: self?.levelIndex, metadata: ["phase": next.rawValue])
    }
  }
  func begin() {
    phaseMachine.move(to: .briefing)
    phaseMachine.move(to: .observing)
    EventBus.shared.publish(.levelStarted, level: levelIndex)
  }
  func update(delta: TimeInterval, angle: CGFloat, tilePositions: [CGPoint]) {
    guard !failed else { return }
    elapsed += delta
    scheduler.update(time: elapsed)
    recorder.recordGravity(angle: angle, vector: GravityMath.vector(angle: angle))
    replay.append(time: elapsed, angle: angle, positions: tilePositions)
    onSnapshot?(snapshot(angle: angle))
  }
  func rotate(angle: CGFloat, count: Int) {
    phaseMachine.move(to: .rotating)
    recorder.recordRotation(angle: angle)
    mission.registerRotation(count: count)
    mission.registerDirection(angle: angle)
    objectives.set(identifier: "turns", current: max(0, level.recommendedTurns - count))
    EventBus.shared.publish(.rotationMade, level: levelIndex, value: Double(count))
    phaseMachine.move(to: .dropping)
  }
  func tileLanded() {
    landed += 1
    objectives.advance(identifier: "land")
    objectives.advance(identifier: "observe")
    if landed >= level.tileTypes.count {
      phaseMachine.move(to: .complete)
      EventBus.shared.publish(.levelCompleted, level: levelIndex, value: Double(landed))
    }
  }
  func bumperHit() {
    objectives.advance(identifier: "bounce")
    mission.registerBumper()
    EventBus.shared.publish(.tileBounced, level: levelIndex)
  }
  func fail() {
    guard !failed else { return }
    failed = true
    mission.registerFailure()
    phaseMachine.force(.failed)
    EventBus.shared.publish(.levelFailed, level: levelIndex)
  }
  func snapshot(angle: CGFloat) -> LevelSessionSnapshot {
    LevelSessionSnapshot(
      levelIndex: levelIndex, phase: phaseMachine.phase, elapsed: elapsed,
      rotations: recorder.rotationCount, landed: landed, required: level.tileTypes.count,
      bumperHits: bumpers.hitCount, gravityDirection: GravityMath.cardinal(angle: angle),
      score: ScoreCalculator.score(
        level: level, rotations: recorder.rotationCount, elapsed: elapsed, landed: landed,
        bumperUsed: bumpers.hitCount > 0), objectives: objectives.objectives)
  }
  func end() {
    replay.end()
    SessionStore.shared.record(
      LevelAttempt(
        level: levelIndex, rotations: recorder.rotationCount, elapsed: elapsed,
        rating: objectives.stars, failed: failed, bumperUsed: bumpers.hitCount > 0))
  }
}

final class GameClock {
  private(set) var elapsed: TimeInterval = 0
  private(set) var isRunning = false
  private(set) var isFrozen = false
  var onTick: ((TimeInterval) -> Void)?
  func start() {
    elapsed = 0
    isRunning = true
    isFrozen = false
  }
  func tick(_ delta: TimeInterval) {
    guard isRunning, !isFrozen else { return }
    elapsed += delta
    onTick?(elapsed)
  }
  func pause() { isFrozen = true }
  func resume() { isFrozen = false }
  func stop() {
    isRunning = false
    isFrozen = false
  }
}

struct InputGesture {
  enum Direction { case left, right, up, down, tap, hold }
  let direction: Direction
  let velocity: CGPoint
  let location: CGPoint
  let duration: TimeInterval
}

final class GestureInterpreter {
  var minimumDistance: CGFloat = 45
  var onGesture: ((InputGesture) -> Void)?
  private var start: (point: CGPoint, time: TimeInterval)?
  func begin(at point: CGPoint, time: TimeInterval) { start = (point, time) }
  func end(at point: CGPoint, time: TimeInterval) {
    guard let start else { return }
    let dx = point.x - start.point.x
    let dy = point.y - start.point.y
    let duration = time - start.time
    let distance = hypot(dx, dy)
    let direction: InputGesture.Direction
    if distance < minimumDistance {
      direction = .tap
    } else if abs(dx) > abs(dy) {
      direction = dx > 0 ? .right : .left
    } else {
      direction = dy > 0 ? .up : .down
    }
    onGesture?(
      InputGesture(
        direction: direction,
        velocity: CGPoint(x: dx / max(0.01, duration), y: dy / max(0.01, duration)),
        location: point, duration: duration))
    self.start = nil
  }
}

final class CameraRig {
  let node = SKNode()
  private(set) var focus = CGPoint.zero
  private(set) var zoom: CGFloat = 1
  func attach(to scene: SKScene) { scene.addChild(node) }
  func move(to point: CGPoint, duration: TimeInterval = 0.25) {
    focus = point
    node.run(SKAction.move(to: CGPoint(x: -point.x, y: -point.y), duration: duration))
  }
  func setZoom(_ value: CGFloat, duration: TimeInterval = 0.25) {
    zoom = max(0.65, min(1.3, value))
    node.run(SKAction.scale(to: zoom, duration: duration))
  }
  func shake(intensity: CGFloat = 5) {
    let left = SKAction.moveBy(x: -intensity, y: 0, duration: 0.035)
    let right = SKAction.moveBy(x: intensity * 2, y: 0, duration: 0.07)
    node.run(SKAction.sequence([left, right, left]))
  }
}

final class AccessibilityAnnouncer {
  static let shared = AccessibilityAnnouncer()
  private init() {}
  func announce(_ message: String, priority: UIAccessibility.Notification = .announcement) {
    guard UIAccessibility.isVoiceOverRunning else { return }
    UIAccessibility.post(notification: priority, argument: message)
  }
  func levelStarted(_ level: Int, world: String) {
    announce("Level \(level + 1), \(world). Rotate the planet to land every tile.")
  }
  func objective(_ objective: ObjectiveProgress) {
    announce("Objective \(objective.title), \(objective.current) of \(objective.target).")
  }
  func complete(stars: Int) {
    announce("Impact confirmed. \(stars) stars.", priority: .announcement)
  }
  func failed() { announce("Meteor lost. Try a different orbit.", priority: .announcement) }
}

struct LocalizationKey: RawRepresentable, Hashable { let rawValue: String }

final class Copybook {
  static let shared = Copybook()
  private var values: [LocalizationKey: String] = [:]
  private init() { loadDefaults() }
  private func loadDefaults() {
    values = [
      LocalizationKey(rawValue: "menu.title"): TextCatalog.title,
      LocalizationKey(rawValue: "menu.subtitle"): TextCatalog.subtitle,
      LocalizationKey(rawValue: "menu.start"): TextCatalog.start,
      LocalizationKey(rawValue: "menu.daily"): TextCatalog.daily,
      LocalizationKey(rawValue: "menu.badges"): TextCatalog.badges,
      LocalizationKey(rawValue: "menu.settings"): TextCatalog.settings,
      LocalizationKey(rawValue: "game.complete"): TextCatalog.complete,
      LocalizationKey(rawValue: "game.failed"): TextCatalog.failed,
      LocalizationKey(rawValue: "game.paused"): TextCatalog.paused,
      LocalizationKey(rawValue: "game.landed"): TextCatalog.landed,
      LocalizationKey(rawValue: "game.turns"): TextCatalog.turns,
    ]
  }
  func text(_ key: String) -> String { values[LocalizationKey(rawValue: key)] ?? key }
  func register(_ key: String, value: String) { values[LocalizationKey(rawValue: key)] = value }
  func allKeys() -> [String] { values.keys.map(\.rawValue).sorted() }
}

final class SaveMigration {
  static let shared = SaveMigration()
  private let defaults = UserDefaults.standard
  private init() {}
  var version: Int { defaults.integer(forKey: "meteor.save.version") }
  func migrateIfNeeded() {
    let current = 3
    guard version < current else { return }
    if version == 0 { defaults.set([], forKey: "meteor.ratings") }
    if version <= 1 {
      defaults.set(true, forKey: "meteor.sound")
      defaults.set(true, forKey: "meteor.haptics")
    }
    if version <= 2 { defaults.set("ORBITER", forKey: "meteor.player") }
    defaults.set(current, forKey: "meteor.save.version")
  }
}

struct TelemetryMetric {
  let name: String
  let value: Double
  let dimensions: [String: String]
}

final class OfTelemetry {
  static let shared = OfTelemetry()
  private var metrics: [TelemetryMetric] = []
  private init() {}
  func record(_ name: String, value: Double = 1, dimensions: [String: String] = [:]) {
    metrics.append(TelemetryMetric(name: name, value: value, dimensions: dimensions))
    if metrics.count > 500 { metrics.removeFirst(metrics.count - 500) }
  }
  func count(_ name: String) -> Int { metrics.filter { $0.name == name }.count }
  func sum(_ name: String) -> Double {
    metrics.filter { $0.name == name }.reduce(0) { $0 + $1.value }
  }
  func export() -> [[String: Any]] {
    metrics.map { ["name": $0.name, "value": $0.value, "dimensions": $0.dimensions] }
  }
  func clear() { metrics.removeAll() }
}
