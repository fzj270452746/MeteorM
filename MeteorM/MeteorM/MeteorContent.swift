import SpriteKit
import UIKit

enum WorldID: Int, CaseIterable {
  case firstImpact = 0
  case valleys
  case tunnels
  case meteorField
  case bouncePlanet
  case gravityStorm
  case planetCore
  case meteorMaster

  var title: String {
    switch self {
    case .firstImpact: return "FIRST IMPACT"
    case .valleys: return "VALLEY SIGNAL"
    case .tunnels: return "TUNNEL BLOOM"
    case .meteorField: return "METEOR FIELD"
    case .bouncePlanet: return "BOUNCE ATLAS"
    case .gravityStorm: return "GRAVITY STORM"
    case .planetCore: return "PLANET CORE"
    case .meteorMaster: return "METEOR MASTER"
    }
  }

  var tagline: String {
    switch self {
    case .firstImpact: return "Learn to let go"
    case .valleys: return "Every slope has a voice"
    case .tunnels: return "The short route is underground"
    case .meteorField: return "Many paths, one orbit"
    case .bouncePlanet: return "Momentum is a language"
    case .gravityStorm: return "The world is moving"
    case .planetCore: return "Follow the center"
    case .meteorMaster: return "Everything you learned"
    }
  }

  var levelRange: ClosedRange<Int> { (rawValue * 15)...(rawValue * 15 + 14) }
  var color: UIColor {
    switch self {
    case .firstImpact: return Theme.mint
    case .valleys: return UIColor(red: 0.46, green: 0.84, blue: 0.94, alpha: 1)
    case .tunnels: return UIColor(red: 0.76, green: 0.52, blue: 1, alpha: 1)
    case .meteorField: return Theme.gold
    case .bouncePlanet: return Theme.coral
    case .gravityStorm: return UIColor(red: 0.92, green: 0.54, blue: 0.98, alpha: 1)
    case .planetCore: return UIColor(red: 0.40, green: 0.82, blue: 0.58, alpha: 1)
    case .meteorMaster: return .white
    }
  }
}

struct WorldDefinition {
  let id: WorldID
  let title: String
  let tagline: String
  let mechanic: PlanetMechanic
  let color: UIColor
  let unlockStars: Int
  let range: ClosedRange<Int>
}

enum PlanetMechanic: String, CaseIterable {
  case gravity
  case valley
  case tunnel
  case staggeredSpawn
  case bumper
  case storm
  case coreHole
  case combination

  var displayName: String {
    switch self {
    case .gravity: return "LOGICAL GRAVITY"
    case .valley: return "VALLEYS"
    case .tunnel: return "TUNNELS"
    case .staggeredSpawn: return "STAGGERED SPAWN"
    case .bumper: return "BOUNCERS"
    case .storm: return "GRAVITY STORM"
    case .coreHole: return "CORE HOLE"
    case .combination: return "COMBINATION"
    }
  }

  var explanation: String {
    switch self {
    case .gravity: return "Rotate the planet to redirect the pull of gravity."
    case .valley: return "A shallow valley gathers tiles before the next turn."
    case .tunnel: return "Tunnels hide the route until a tile enters the mouth."
    case .staggeredSpawn: return "Tiles arrive at different moments. Watch the sky."
    case .bumper: return "Gold bumpers return energy to a drifting tile."
    case .storm: return "Storm planets change their rhythm with every rotation."
    case .coreHole: return "The center is a destination and a risk."
    case .combination: return "All known mechanics appear together."
    }
  }
}

enum WorldCatalog {
  static let all: [WorldDefinition] = WorldID.allCases.map { id in
    let mechanic: PlanetMechanic
    switch id {
    case .firstImpact: mechanic = .gravity
    case .valleys: mechanic = .valley
    case .tunnels: mechanic = .tunnel
    case .meteorField: mechanic = .staggeredSpawn
    case .bouncePlanet: mechanic = .bumper
    case .gravityStorm: mechanic = .storm
    case .planetCore: mechanic = .coreHole
    case .meteorMaster: mechanic = .combination
    }
    return WorldDefinition(
      id: id, title: id.title, tagline: id.tagline, mechanic: mechanic, color: id.color,
      unlockStars: id.rawValue * 12, range: id.levelRange)
  }
  static func world(for level: Int) -> WorldDefinition {
    all[max(0, min(all.count - 1, level / 15))]
  }
}

struct LevelValidationIssue: Equatable {
  let code: String
  let message: String
  let severity: Severity
  enum Severity: String { case note, warning, error }
}

enum LevelValidator {
  static func validate(_ level: LevelDefinition) -> [LevelValidationIssue] {
    var issues: [LevelValidationIssue] = []
    if level.tileTypes.isEmpty {
      issues.append(
        LevelValidationIssue(
          code: "TILES_EMPTY", message: "A level needs at least one meteor.", severity: .error))
    }
    if level.tileTypes.count != level.targetPositions.count {
      issues.append(
        LevelValidationIssue(
          code: "TARGET_COUNT", message: "Every meteor needs a matching target.", severity: .error))
    }
    if level.tileTypes.count != level.spawnPositions.count {
      issues.append(
        LevelValidationIssue(
          code: "SPAWN_COUNT", message: "Every meteor needs a spawn point.", severity: .error))
    }
    if level.recommendedTurns < 1 {
      issues.append(
        LevelValidationIssue(
          code: "TURNS_LOW", message: "Recommended turns should be positive.", severity: .warning))
    }
    for point in level.targetPositions where hypot(point.x, point.y) > 130 {
      issues.append(
        LevelValidationIssue(
          code: "TARGET_EDGE", message: "A target is outside the playable ring.", severity: .warning
        ))
      break
    }
    for point in level.spawnPositions where point.y < 120 {
      issues.append(
        LevelValidationIssue(
          code: "SPAWN_LOW", message: "A spawn point may enter the planet too early.",
          severity: .note))
      break
    }
    return issues
  }

  static func validateCatalog() -> [Int: [LevelValidationIssue]] {
    var result: [Int: [LevelValidationIssue]] = [:]
    for (index, level) in LevelCatalog.all.enumerated() {
      let issues = validate(level)
      if !issues.isEmpty { result[index] = issues }
    }
    return result
  }
}

struct GravitySample {
  let angle: CGFloat
  let vector: CGVector
  let strength: CGFloat
  let timestamp: TimeInterval
}

enum GravityMath {
  static let quarterTurn: CGFloat = .pi / 2
  static func vector(angle: CGFloat, strength: CGFloat = 4.2) -> CGVector {
    CGVector(dx: sin(angle) * strength, dy: -cos(angle) * strength)
  }
  static func normalizedAngle(_ angle: CGFloat) -> CGFloat {
    var value = angle.truncatingRemainder(dividingBy: .pi * 2)
    if value < 0 { value += .pi * 2 }
    return value
  }
  static func cardinal(angle: CGFloat) -> String {
    let normalized = normalizedAngle(angle)
    if normalized < .pi / 4 || normalized > .pi * 7 / 4 { return "DOWN" }
    if normalized < .pi * 3 / 4 { return "RIGHT" }
    if normalized < .pi * 5 / 4 { return "UP" }
    return "LEFT"
  }
  static func sample(from start: CGFloat, to end: CGFloat, steps: Int, timestamp: TimeInterval = 0)
    -> [GravitySample]
  {
    guard steps > 0 else { return [] }
    return (0...steps).map { index in
      let progress = CGFloat(index) / CGFloat(steps)
      let angle = start + (end - start) * progress
      return GravitySample(
        angle: angle, vector: vector(angle: angle), strength: 4.2,
        timestamp: timestamp + Double(index) / 60)
    }
  }
}

final class OrbitRecorder {
  private(set) var samples: [GravitySample] = []
  private(set) var rotations: [CGFloat] = []
  private(set) var startedAt = Date()
  func start() {
    samples.removeAll()
    rotations.removeAll()
    startedAt = Date()
  }
  func recordGravity(angle: CGFloat, vector: CGVector) {
    samples.append(
      GravitySample(
        angle: angle, vector: vector, strength: hypot(vector.dx, vector.dy),
        timestamp: Date().timeIntervalSince(startedAt)))
  }
  func recordRotation(angle: CGFloat) {
    rotations.append(angle)
    recordGravity(angle: angle, vector: GravityMath.vector(angle: angle))
  }
  var elapsed: TimeInterval { Date().timeIntervalSince(startedAt) }
  var rotationCount: Int { rotations.count }
  var dominantDirection: String { GravityMath.cardinal(angle: rotations.last ?? 0) }
  func export() -> [String: Any] {
    [
      "elapsed": elapsed, "rotations": rotations,
      "samples": samples.map {
        ["angle": $0.angle, "dx": $0.vector.dx, "dy": $0.vector.dy, "time": $0.timestamp]
      },
    ]
  }
}

struct TileSpecification {
  let kind: TileKind
  let family: String
  let displayGlyph: String
  let weight: CGFloat
  let friction: CGFloat
  let restitution: CGFloat
  let description: String
}

enum TileCatalog {
  static let all: [TileSpecification] = [
    TileSpecification(
      kind: .redDragon, family: "DRAGON", displayGlyph: "中", weight: 1.3, friction: 0.70,
      restitution: 0.10, description: "A heavy red dragon with a calm landing."),
    TileSpecification(
      kind: .greenDragon, family: "DRAGON", displayGlyph: "發", weight: 1.3, friction: 0.70,
      restitution: 0.10, description: "A green dragon that favors a steady route."),
    TileSpecification(
      kind: .whiteDragon, family: "DRAGON", displayGlyph: "白", weight: 1.3, friction: 0.70,
      restitution: 0.10, description: "The quietest tile, and the heaviest one."),
    TileSpecification(
      kind: .oneBamboo, family: "BAMBOO", displayGlyph: "❖", weight: 0.9, friction: 0.55,
      restitution: 0.20, description: "A light roller that keeps its momentum."),
    TileSpecification(
      kind: .twoCharacter, family: "CHARACTER", displayGlyph: "二", weight: 1.0, friction: 0.70,
      restitution: 0.10, description: "A stable character tile for learning routes."),
  ]
  static func specification(for kind: TileKind) -> TileSpecification {
    all.first { $0.kind == kind } ?? all[0]
  }
}

enum TextCatalog {
  static let title = "MAHJONG METEOR"
  static let subtitle = "ROTATE THE PLANET. LET GRAVITY DO THE REST."
  static let start = "START IMPACT"
  static let retry = "RETRY IMPACT"
  static let next = "NEXT METEOR"
  static let complete = "IMPACT CONFIRMED"
  static let failed = "METEOR LOST"
  static let turns = "TURNS"
  static let landed = "LANDED"
  static let paused = "PAUSED"
  static let daily = "DAILY ORBIT"
  static let badges = "BADGES"
  static let settings = "SETTINGS"
  static let dismiss = "CLOSE"
  static let tutorialNext = "CONTINUE"
  static let tutorialStart = "BEGIN FIRST IMPACT"
  static let locked = "LOCKED • CLEAR PREVIOUS METEOR"
}

enum EventName: String, CaseIterable {
  case menuShown
  case levelPickerShown
  case levelStarted
  case rotationMade
  case tileSpawned
  case tileBounced
  case tileLocked
  case levelCompleted
  case levelFailed
  case dailyOpened
  case achievementOpened
  case settingsOpened
  case tutorialStarted
  case tutorialFinished
}

struct GameEvent {
  let name: EventName
  let level: Int?
  let value: Double?
  let metadata: [String: String]
  let date: Date
}

final class EventBus {
  static let shared = EventBus()
  private var listeners: [(GameEvent) -> Void] = []
  private var events: [GameEvent] = []
  private let lock = NSLock()
  private init() {}
  func subscribe(_ listener: @escaping (GameEvent) -> Void) {
    lock.lock()
    listeners.append(listener)
    lock.unlock()
  }
  func publish(
    _ name: EventName, level: Int? = nil, value: Double? = nil, metadata: [String: String] = [:]
  ) {
    let event = GameEvent(name: name, level: level, value: value, metadata: metadata, date: Date())
    lock.lock()
    events.append(event)
    let current = listeners
    lock.unlock()
    current.forEach { $0(event) }
  }
  func recent(limit: Int = 50) -> [GameEvent] {
    lock.lock()
    defer { lock.unlock() }
    return Array(events.suffix(limit))
  }
  func count(_ name: EventName) -> Int {
    lock.lock()
    defer { lock.unlock() }
    return events.filter { $0.name == name }.count
  }
}

final class OrbitParticleFactory {
  static func landingBurst(at point: CGPoint, color: UIColor, in scene: SKNode) {
    let group = SKNode()
    group.position = point
    group.zPosition = 20
    scene.addChild(group)
    for index in 0..<12 {
      let particle = SKShapeNode(circleOfRadius: CGFloat(index % 3 + 1))
      particle.fillColor = color
      particle.strokeColor = .clear
      particle.position = .zero
      group.addChild(particle)
      let angle = CGFloat(index) / 12 * .pi * 2
      let distance = CGFloat(20 + index % 4 * 8)
      let destination = CGPoint(x: cos(angle) * distance, y: sin(angle) * distance)
      let move = SKAction.move(to: destination, duration: 0.34 + Double(index % 3) * 0.04)
      let fade = SKAction.fadeOut(withDuration: 0.34)
      particle.run(SKAction.group([move, fade]))
    }
    group.run(SKAction.sequence([SKAction.wait(forDuration: 0.5), SKAction.removeFromParent()]))
  }

  static func orbitTrail(at point: CGPoint, color: UIColor, in scene: SKNode) {
    let dot = SKShapeNode(circleOfRadius: 2.5)
    dot.fillColor = color.withAlphaComponent(0.5)
    dot.strokeColor = .clear
    dot.position = point
    dot.zPosition = 12
    scene.addChild(dot)
    dot.run(
      SKAction.sequence([
        SKAction.scale(to: 0.2, duration: 0.25), SKAction.fadeOut(withDuration: 0.3),
        SKAction.removeFromParent(),
      ]))
  }

  static func rotateFlash(in node: SKNode, color: UIColor) {
    let flash = SKShapeNode(circleOfRadius: 135)
    flash.fillColor = .clear
    flash.strokeColor = color.withAlphaComponent(0.5)
    flash.lineWidth = 3
    flash.zPosition = 9
    node.addChild(flash)
    flash.run(
      SKAction.sequence([
        SKAction.scale(to: 1.08, duration: 0.12), SKAction.fadeOut(withDuration: 0.24),
        SKAction.removeFromParent(),
      ]))
  }
}

struct CollisionReport {
  let tile: TileKind
  let other: String
  let impulse: CGFloat
  let point: CGPoint
  let time: TimeInterval
}

final class CollisionHistory {
  private(set) var reports: [CollisionReport] = []
  func append(_ report: CollisionReport) {
    reports.append(report)
    if reports.count > 200 { reports.removeFirst(reports.count - 200) }
  }
  func count(for kind: TileKind) -> Int { reports.filter { $0.tile == kind }.count }
  func strongest(for kind: TileKind) -> CollisionReport? {
    reports.filter { $0.tile == kind }.max { $0.impulse < $1.impulse }
  }
  func clear() { reports.removeAll() }
}

struct ReplayFrame {
  let time: TimeInterval
  let angle: CGFloat
  let positions: [CGPoint]
}

final class ReplayBuffer {
  private(set) var frames: [ReplayFrame] = []
  private var recording = false
  func begin() {
    frames.removeAll()
    recording = true
  }
  func append(time: TimeInterval, angle: CGFloat, positions: [CGPoint]) {
    guard recording else { return }
    frames.append(ReplayFrame(time: time, angle: angle, positions: positions))
    if frames.count > 3600 { frames.removeFirst(600) }
  }
  func end() { recording = false }
  var duration: TimeInterval { frames.last?.time ?? 0 }
  func frame(at time: TimeInterval) -> ReplayFrame? { frames.last { $0.time <= time } }
  func export() -> [[String: Any]] {
    frames.map {
      [
        "time": $0.time, "angle": $0.angle,
        "positions": $0.positions.map { ["x": $0.x, "y": $0.y] },
      ]
    }
  }
}

struct ScoreBreakdown {
  let completion: Int
  let efficiency: Int
  let patience: Int
  let style: Int
  var total: Int { completion + efficiency + patience + style }
}

enum ScoreCalculator {
  static func score(
    level: LevelDefinition, rotations: Int, elapsed: TimeInterval, landed: Int, bumperUsed: Bool
  ) -> ScoreBreakdown {
    let completion = landed == level.tileTypes.count ? 1000 : landed * 120
    let efficiency = max(0, 500 - max(0, rotations - level.recommendedTurns) * 80)
    let patience = elapsed < 8 ? 80 : elapsed < 18 ? 140 : 220
    let style = bumperUsed ? 80 : 180
    return ScoreBreakdown(
      completion: completion, efficiency: efficiency, patience: patience, style: style)
  }
}
