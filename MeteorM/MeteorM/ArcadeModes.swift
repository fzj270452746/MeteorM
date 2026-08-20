import SpriteKit
import UIKit

enum ArcadeModeID: String, CaseIterable, Codable {
  case constellationRush
  case satelliteRelay
  case eclipseSurvival
  case shardCircuit
  case zenLaboratory
  case weeklyExpedition

  var title: String {
    switch self {
    case .constellationRush: return "CONSTELLATION RUSH"
    case .satelliteRelay: return "SATELLITE RELAY"
    case .eclipseSurvival: return "ECLIPSE SURVIVAL"
    case .shardCircuit: return "SHARD CIRCUIT"
    case .zenLaboratory: return "ZEN LABORATORY"
    case .weeklyExpedition: return "WEEKLY EXPEDITION"
    }
  }

  var tagline: String {
    switch self {
    case .constellationRush: return "Link the sky before time fades"
    case .satelliteRelay: return "Carry one fragile orbit between worlds"
    case .eclipseSurvival: return "Stay alive while gravity goes dark"
    case .shardCircuit: return "Build a route through every fragment"
    case .zenLaboratory: return "Experiment without failure or timers"
    case .weeklyExpedition: return "A seven-stage seeded planetary journey"
    }
  }

  var detail: String {
    switch self {
    case .constellationRush:
      return
        "Targets appear in a changing constellation. Consecutive correct landings grow a score multiplier, while a wrong landing resets the chain."
    case .satelliteRelay:
      return
        "A persistent satellite keeps its integrity between stages. Gentle routes preserve it; impacts and outer-ring travel damage it."
    case .eclipseSurvival:
      return
        "Sections of the planet periodically disappear from view. Memorize hazards during light windows and survive as the eclipse grows."
    case .shardCircuit:
      return
        "There is no fixed target order. Your score comes from drawing the shortest continuous route through every shard."
    case .zenLaboratory:
      return
        "Select terrain, gravity strength and tile weight. There is no failure state, so this mode is ideal for learning physics."
    case .weeklyExpedition:
      return
        "Seven deterministic stages combine mechanics from every unlocked chapter. One score is stored for the entire week."
    }
  }

  var accent: UIColor {
    switch self {
    case .constellationRush: return Theme.gold
    case .satelliteRelay: return Theme.mint
    case .eclipseSurvival: return UIColor(red: 0.72, green: 0.50, blue: 0.98, alpha: 1)
    case .shardCircuit: return Theme.coral
    case .zenLaboratory: return UIColor(red: 0.46, green: 0.84, blue: 0.94, alpha: 1)
    case .weeklyExpedition: return .white
    }
  }
}

struct ArcadeModeDefinition {
  let id: ArcadeModeID
  let minimumStars: Int
  let stageCount: Int
  let startingTime: TimeInterval?
  let startingIntegrity: Int?
  let scoreMultiplier: Double
  let allowsAssists: Bool
  let allowsRelics: Bool
  let mechanics: [NovelMechanic]
  var title: String { id.title }
  var isEndless: Bool { stageCount == 0 }
}

enum ArcadeModeCatalog {
  static let all: [ArcadeModeDefinition] = [
    ArcadeModeDefinition(
      id: .constellationRush, minimumStars: 6, stageCount: 5, startingTime: 75,
      startingIntegrity: nil, scoreMultiplier: 1.35, allowsAssists: false, allowsRelics: true,
      mechanics: [.constellation, .pulseGate, .echoTile]),
    ArcadeModeDefinition(
      id: .satelliteRelay, minimumStars: 18, stageCount: 6, startingTime: nil,
      startingIntegrity: 100, scoreMultiplier: 1.5, allowsAssists: true, allowsRelics: true,
      mechanics: [.escort, .movingBarrier, .pressurePlate]),
    ArcadeModeDefinition(
      id: .eclipseSurvival, minimumStars: 36, stageCount: 0, startingTime: nil,
      startingIntegrity: 3, scoreMultiplier: 1.8, allowsAssists: false, allowsRelics: false,
      mechanics: [.tideWindow, .gravityWell, .movingBarrier]),
    ArcadeModeDefinition(
      id: .shardCircuit, minimumStars: 12, stageCount: 4, startingTime: 90, startingIntegrity: nil,
      scoreMultiplier: 1.25, allowsAssists: true, allowsRelics: true,
      mechanics: [.shardHunt, .gravityWell, .pulseGate]),
    ArcadeModeDefinition(
      id: .zenLaboratory, minimumStars: 0, stageCount: 1, startingTime: nil, startingIntegrity: nil,
      scoreMultiplier: 0, allowsAssists: true, allowsRelics: false,
      mechanics: [.gravityWell, .movingBarrier, .pressurePlate, .echoTile]),
    ArcadeModeDefinition(
      id: .weeklyExpedition, minimumStars: 45, stageCount: 7, startingTime: nil,
      startingIntegrity: 100, scoreMultiplier: 2, allowsAssists: false, allowsRelics: true,
      mechanics: NovelMechanic.allCases),
  ]

  static func definition(_ id: ArcadeModeID) -> ArcadeModeDefinition {
    all.first { $0.id == id } ?? all[0]
  }
}

struct ArcadeSeed: Codable, Hashable {
  let mode: ArcadeModeID
  let period: Int
  let salt: Int
  var signature: String { "\(mode.rawValue.uppercased())-\(period)-\(salt)" }
}

enum ArcadeSeedFactory {
  static func seed(for mode: ArcadeModeID, date: Date = Date()) -> ArcadeSeed {
    let calendar = Calendar(identifier: .iso8601)
    let day = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
    let week = calendar.component(.weekOfYear, from: date)
    let period = mode == .weeklyExpedition ? week : day
    return ArcadeSeed(
      mode: mode, period: period, salt: abs(mode.rawValue.hashValue ^ period) % 100_000)
  }
}

struct ArcadeStage {
  let index: Int
  let sourceLevelIndex: Int
  let title: String
  let mechanic: NovelMechanic
  let secondaryMechanic: NovelMechanic?
  let timeBonus: TimeInterval
  let scoreTarget: Int
  let integrityCost: Int
  let layoutRotation: CGFloat
  let mirrored: Bool
  let rewardDust: Int
}

enum ArcadeStageGenerator {
  static func stages(for definition: ArcadeModeDefinition, seed: ArcadeSeed) -> [ArcadeStage] {
    let count = definition.isEndless ? 20 : definition.stageCount
    return (0..<count).map { index in
      let source =
        abs(seed.salt + index * 17 + definition.id.rawValue.count * 7) % LevelCatalog.all.count
      let primary = definition.mechanics[(seed.salt + index) % definition.mechanics.count]
      let secondary =
        index >= 2
        ? definition.mechanics[(seed.salt + index * 3 + 1) % definition.mechanics.count] : nil
      return ArcadeStage(
        index: index, sourceLevelIndex: source,
        title: stageTitle(mode: definition.id, index: index), mechanic: primary,
        secondaryMechanic: secondary == primary ? nil : secondary,
        timeBonus: 8 + Double(index % 4) * 2, scoreTarget: 900 + index * 320,
        integrityCost: 4 + index * 2, layoutRotation: CGFloat((seed.salt + index) % 4) * .pi / 2,
        mirrored: (seed.salt + index).isMultiple(of: 2), rewardDust: 20 + index * 8)
    }
  }

  private static func stageTitle(mode: ArcadeModeID, index: Int) -> String {
    let words: [ArcadeModeID: [String]] = [
      .constellationRush: [
        "FIRST LINK", "GOLDEN ARC", "FALLING CROWN", "QUICK SIGNAL", "FINAL STAR",
      ],
      .satelliteRelay: [
        "HANDOFF", "LOW ORBIT", "FRAGILE SKY", "SIGNAL BRIDGE", "SAFE HARBOR", "LAST RELAY",
      ],
      .eclipseSurvival: ["PENUMBRA", "UMBRA", "DARK RIM", "NIGHT CURRENT", "BLACK SUN"],
      .shardCircuit: ["OPEN CIRCUIT", "COPPER TRACE", "VIOLET LOOP", "CLOSED CIRCUIT"],
      .zenLaboratory: ["OPEN TABLE"],
      .weeklyExpedition: [
        "MONDAY SIGNAL", "VALLEY CAMP", "TUNNEL CAMP", "FIELD CAMP", "STORM CAMP", "CORE CAMP",
        "SUMMIT",
      ],
    ]
    let choices = words[mode] ?? ["ORBIT"]
    return choices[index % choices.count]
  }
}

enum ArcadeRunPhase: String, Codable {
  case ready
  case briefing
  case active
  case stageComplete
  case intermission
  case runComplete
  case runFailed
}

struct ArcadeRunSnapshot {
  let mode: ArcadeModeID
  let phase: ArcadeRunPhase
  let stageIndex: Int
  let totalStages: Int
  let score: Int
  let multiplier: Double
  let remainingTime: TimeInterval?
  let integrity: Int?
  let combo: Int
  let collected: Int
  let target: Int
  let lastMessage: String
}

enum ArcadeRunEvent {
  case snapshot(ArcadeRunSnapshot)
  case stageStarted(ArcadeStage)
  case stageCompleted(ArcadeStage, Int)
  case comboChanged(Int)
  case timeChanged(TimeInterval)
  case integrityChanged(Int)
  case reward(Int)
  case runCompleted(ArcadeResult)
  case runFailed(String)
}

struct ArcadeResult: Codable {
  let mode: ArcadeModeID
  let seed: ArcadeSeed
  let score: Int
  let stagesCleared: Int
  let bestCombo: Int
  let remainingTime: TimeInterval?
  let integrity: Int?
  let duration: TimeInterval
  let date: Date
  let rewardDust: Int
}

final class ArcadeRunCoordinator {
  let definition: ArcadeModeDefinition
  let seed: ArcadeSeed
  let stages: [ArcadeStage]
  private(set) var phase: ArcadeRunPhase = .ready
  private(set) var stageIndex = 0
  private(set) var score = 0
  private(set) var multiplier: Double = 1
  private(set) var remainingTime: TimeInterval?
  private(set) var integrity: Int?
  private(set) var combo = 0
  private(set) var bestCombo = 0
  private(set) var collected = 0
  private(set) var target = 1
  private(set) var elapsed: TimeInterval = 0
  private(set) var lastMessage = "READY"
  var onEvent: ((ArcadeRunEvent) -> Void)?

  init(mode: ArcadeModeID, date: Date = Date()) {
    definition = ArcadeModeCatalog.definition(mode)
    seed = ArcadeSeedFactory.seed(for: mode, date: date)
    stages = ArcadeStageGenerator.stages(for: definition, seed: seed)
    remainingTime = definition.startingTime
    integrity = definition.startingIntegrity
  }

  func begin() {
    guard phase == .ready else { return }
    phase = .briefing
    startCurrentStage()
  }

  func update(delta: TimeInterval) {
    guard phase == .active else { return }
    let safeDelta = min(0.1, max(0, delta))
    elapsed += safeDelta
    if let current = remainingTime {
      remainingTime = max(0, current - safeDelta)
      if Int(current) != Int(remainingTime ?? 0) { onEvent?(.timeChanged(remainingTime ?? 0)) }
      if remainingTime == 0 {
        fail("THE ORBIT CLOCK EXPIRED")
        return
      }
    }
    emitSnapshot()
  }

  func registerRotation(precise: Bool) {
    guard phase == .active else { return }
    if precise {
      score += Int(8 * multiplier)
      lastMessage = "PRECISE TURN"
    } else {
      multiplier = max(1, multiplier - 0.15)
      combo = 0
      lastMessage = "WIDE TURN"
    }
    emitSnapshot()
  }

  func registerLanding(correct: Bool, speed: CGFloat) {
    guard phase == .active else { return }
    if correct {
      collected += 1
      combo += 1
      bestCombo = max(bestCombo, combo)
      multiplier = min(8, multiplier + 0.25)
      let velocityBonus = max(0, 120 - Int(speed * 4))
      score += Int(Double(180 + velocityBonus) * multiplier * definition.scoreMultiplier)
      lastMessage = "LINK \(combo)"
      onEvent?(.comboChanged(combo))
      if collected >= target { completeStage() }
    } else {
      combo = 0
      multiplier = 1
      score = max(0, score - 80)
      lastMessage = "CHAIN BROKEN"
      damageIntegrity(8)
    }
    emitSnapshot()
  }

  func registerShard(routeDistance: CGFloat) {
    guard phase == .active else { return }
    collected += 1
    combo += 1
    bestCombo = max(bestCombo, combo)
    let routeBonus = max(10, 150 - Int(routeDistance))
    score += Int(Double(routeBonus) * multiplier * definition.scoreMultiplier)
    multiplier = min(6, multiplier + 0.18)
    lastMessage = "CIRCUIT +\(routeBonus)"
    if collected >= target { completeStage() }
    emitSnapshot()
  }

  func registerHazard() {
    guard phase == .active else { return }
    combo = 0
    multiplier = 1
    score = max(0, score - 140)
    damageIntegrity(currentStage.integrityCost)
    lastMessage = "HAZARD CONTACT"
    emitSnapshot()
  }

  func registerEscortIntegrity(_ value: Int) {
    guard definition.id == .satelliteRelay || definition.id == .weeklyExpedition else { return }
    integrity = min(integrity ?? value, value)
    if value <= 0 { fail("THE RELAY SATELLITE WAS LOST") }
    onEvent?(.integrityChanged(value))
  }

  func addTime(_ value: TimeInterval) {
    guard remainingTime != nil else { return }
    remainingTime = (remainingTime ?? 0) + value
    lastMessage = "+\(Int(value)) SECONDS"
    onEvent?(.timeChanged(remainingTime ?? 0))
  }

  func continueFromIntermission() {
    guard phase == .intermission else { return }
    startCurrentStage()
  }

  private var currentStage: ArcadeStage { stages[min(stageIndex, stages.count - 1)] }

  private func startCurrentStage() {
    guard stageIndex < stages.count else {
      finishRun()
      return
    }
    phase = .active
    collected = 0
    target = targetCount(for: currentStage)
    lastMessage = currentStage.title
    onEvent?(.stageStarted(currentStage))
    emitSnapshot()
  }

  private func completeStage() {
    guard phase == .active else { return }
    phase = .stageComplete
    let cleared = currentStage
    let stageScore = max(0, score - cleared.scoreTarget) + cleared.rewardDust
    score += Int(Double(cleared.scoreTarget) * definition.scoreMultiplier)
    addTime(cleared.timeBonus)
    OrbitEconomy.shared.dust += cleared.rewardDust
    onEvent?(.reward(cleared.rewardDust))
    onEvent?(.stageCompleted(cleared, stageScore))
    stageIndex += 1
    if stageIndex >= stages.count {
      finishRun()
    } else {
      phase = .intermission
      lastMessage = "STAGE CLEAR"
      emitSnapshot()
    }
  }

  private func targetCount(for stage: ArcadeStage) -> Int {
    switch definition.id {
    case .constellationRush: return 2 + stage.index
    case .satelliteRelay: return 2 + stage.index / 2
    case .eclipseSurvival: return 3 + stage.index / 3
    case .shardCircuit: return 4 + stage.index
    case .zenLaboratory: return 3
    case .weeklyExpedition: return 2 + stage.index / 2
    }
  }

  private func damageIntegrity(_ amount: Int) {
    guard let current = integrity else { return }
    integrity = max(0, current - amount)
    onEvent?(.integrityChanged(integrity ?? 0))
    if integrity == 0 { fail("ORBIT INTEGRITY REACHED ZERO") }
  }

  private func finishRun() {
    guard phase != .runComplete else { return }
    phase = .runComplete
    let reward = max(0, score / 250 + stageIndex * 15)
    let result = ArcadeResult(
      mode: definition.id, seed: seed, score: score, stagesCleared: stageIndex,
      bestCombo: bestCombo, remainingTime: remainingTime, integrity: integrity, duration: elapsed,
      date: Date(), rewardDust: reward)
    OrbitEconomy.shared.dust += reward
    ArcadeRecordStore.shared.record(result)
    onEvent?(.runCompleted(result))
    emitSnapshot()
  }

  private func fail(_ reason: String) {
    guard phase != .runFailed else { return }
    phase = .runFailed
    lastMessage = reason
    onEvent?(.runFailed(reason))
    let result = ArcadeResult(
      mode: definition.id, seed: seed, score: score, stagesCleared: stageIndex,
      bestCombo: bestCombo, remainingTime: remainingTime, integrity: integrity, duration: elapsed,
      date: Date(), rewardDust: 0)
    ArcadeRecordStore.shared.record(result)
    emitSnapshot()
  }

  private func emitSnapshot() {
    onEvent?(
      .snapshot(
        ArcadeRunSnapshot(
          mode: definition.id, phase: phase, stageIndex: stageIndex, totalStages: stages.count,
          score: score, multiplier: multiplier, remainingTime: remainingTime, integrity: integrity,
          combo: combo, collected: collected, target: target, lastMessage: lastMessage)))
  }
}

final class ArcadeRecordStore {
  static let shared = ArcadeRecordStore()
  private let defaults = UserDefaults.standard
  private let key = "meteor.arcade.records"
  private init() {}

  private var records: [ArcadeResult] {
    guard let data = defaults.data(forKey: key),
      let values = try? JSONDecoder().decode([ArcadeResult].self, from: data)
    else { return [] }
    return values
  }

  func record(_ result: ArcadeResult) {
    var values = records
    values.append(result)
    values = Array(values.sorted { $0.date > $1.date }.prefix(200))
    if let data = try? JSONEncoder().encode(values) { defaults.set(data, forKey: key) }
  }

  func bestScore(for mode: ArcadeModeID) -> Int {
    records.filter { $0.mode == mode }.map(\.score).max() ?? 0
  }
  func bestCombo(for mode: ArcadeModeID) -> Int {
    records.filter { $0.mode == mode }.map(\.bestCombo).max() ?? 0
  }
  func bestStages(for mode: ArcadeModeID) -> Int {
    records.filter { $0.mode == mode }.map(\.stagesCleared).max() ?? 0
  }
  func recent(for mode: ArcadeModeID, limit: Int = 10) -> [ArcadeResult] {
    Array(records.filter { $0.mode == mode }.prefix(limit))
  }
  func percentile(score: Int, mode: ArcadeModeID) -> Double {
    let values = records.filter { $0.mode == mode }.map(\.score)
    guard !values.isEmpty else { return 1 }
    return Double(values.filter { $0 <= score }.count) / Double(values.count)
  }
  var totalRuns: Int { records.count }
  var totalScore: Int { records.reduce(0) { $0 + $1.score } }
  func reset() { defaults.removeObject(forKey: key) }
}

struct WeeklyExpeditionState: Codable {
  let seed: ArcadeSeed
  var stage: Int
  var score: Int
  var integrity: Int
  var completed: Bool
  var lastUpdated: Date
}

final class WeeklyExpeditionStore {
  static let shared = WeeklyExpeditionStore()
  private let defaults = UserDefaults.standard
  private let key = "meteor.weekly.state"
  private init() {}

  var state: WeeklyExpeditionState {
    let seed = ArcadeSeedFactory.seed(for: .weeklyExpedition)
    guard let data = defaults.data(forKey: key),
      let value = try? JSONDecoder().decode(WeeklyExpeditionState.self, from: data),
      value.seed == seed
    else {
      return WeeklyExpeditionState(
        seed: seed, stage: 0, score: 0, integrity: 100, completed: false, lastUpdated: Date())
    }
    return value
  }

  func update(stage: Int, score: Int, integrity: Int, completed: Bool) {
    let value = WeeklyExpeditionState(
      seed: ArcadeSeedFactory.seed(for: .weeklyExpedition), stage: stage, score: score,
      integrity: integrity, completed: completed, lastUpdated: Date())
    if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key) }
  }

  func reset() { defaults.removeObject(forKey: key) }
}

// MARK: - Eclipse Memory Game

struct EclipseState {
  let phase: CGFloat
  let visibility: CGFloat
  let cycle: Int
  let warning: Bool
}

final class EclipseController {
  private(set) var elapsed: TimeInterval = 0
  private(set) var cycle = 0
  var period: TimeInterval = 8
  var minimumVisibility: CGFloat = 0.08
  var onChange: ((EclipseState) -> Void)?

  func update(delta: TimeInterval) {
    elapsed += max(0, min(0.1, delta))
    let raw = elapsed.truncatingRemainder(dividingBy: period) / period
    let nextCycle = Int(elapsed / period)
    cycle = nextCycle
    let wave = (cos(raw * Double.pi * 2) + 1) / 2
    let visibility = minimumVisibility + CGFloat(wave) * (1 - minimumVisibility)
    onChange?(
      EclipseState(
        phase: CGFloat(raw), visibility: visibility, cycle: cycle, warning: visibility < 0.3))
  }

  func reset() {
    elapsed = 0
    cycle = 0
  }
}

final class EclipseMaskNode: SKNode {
  private let shade = SKShapeNode(circleOfRadius: 136)
  private let rim = SKShapeNode(circleOfRadius: 139)
  override init() {
    super.init()
    shade.fillColor = Theme.ink
    shade.strokeColor = .clear
    shade.zPosition = 50
    rim.fillColor = .clear
    rim.strokeColor = UIColor(red: 0.72, green: 0.50, blue: 0.98, alpha: 0.7)
    rim.lineWidth = 3
    rim.zPosition = 51
    addChild(shade)
    addChild(rim)
    alpha = 0
  }
  required init?(coder: NSCoder) { fatalError() }
  func apply(_ state: EclipseState) {
    alpha = 1 - state.visibility
    rim.alpha = state.warning ? 1 : 0.3
  }
}

// MARK: - Zen Laboratory

enum LaboratoryTerrain: String, CaseIterable {
  case emptySphere
  case valleyPair
  case tunnelLoop
  case bumperGarden
  case wellArray
  case movingMaze

  var title: String {
    switch self {
    case .emptySphere: return "EMPTY SPHERE"
    case .valleyPair: return "VALLEY PAIR"
    case .tunnelLoop: return "TUNNEL LOOP"
    case .bumperGarden: return "BUMPER GARDEN"
    case .wellArray: return "WELL ARRAY"
    case .movingMaze: return "MOVING MAZE"
    }
  }
}

struct LaboratoryConfiguration: Equatable {
  var terrain: LaboratoryTerrain = .emptySphere
  var gravityStrength: CGFloat = 4.2
  var tileMass: CGFloat = 1
  var friction: CGFloat = 0.6
  var restitution: CGFloat = 0.2
  var tileCount: Int = 1
  var showVectors = true
  var showTrails = true
  var freezeOnContact = false
}

final class LaboratoryStore {
  static let shared = LaboratoryStore()
  private let defaults = UserDefaults.standard
  private init() {}
  var configuration: LaboratoryConfiguration {
    get {
      LaboratoryConfiguration(
        terrain: LaboratoryTerrain(rawValue: defaults.string(forKey: "meteor.lab.terrain") ?? "")
          ?? .emptySphere,
        gravityStrength: CGFloat(defaults.object(forKey: "meteor.lab.gravity") as? Double ?? 4.2),
        tileMass: CGFloat(defaults.object(forKey: "meteor.lab.mass") as? Double ?? 1),
        friction: CGFloat(defaults.object(forKey: "meteor.lab.friction") as? Double ?? 0.6),
        restitution: CGFloat(defaults.object(forKey: "meteor.lab.bounce") as? Double ?? 0.2),
        tileCount: defaults.object(forKey: "meteor.lab.count") as? Int ?? 1,
        showVectors: defaults.object(forKey: "meteor.lab.vectors") as? Bool ?? true,
        showTrails: defaults.object(forKey: "meteor.lab.trails") as? Bool ?? true,
        freezeOnContact: defaults.object(forKey: "meteor.lab.freeze") as? Bool ?? false)
    }
    set {
      defaults.set(newValue.terrain.rawValue, forKey: "meteor.lab.terrain")
      defaults.set(Double(newValue.gravityStrength), forKey: "meteor.lab.gravity")
      defaults.set(Double(newValue.tileMass), forKey: "meteor.lab.mass")
      defaults.set(Double(newValue.friction), forKey: "meteor.lab.friction")
      defaults.set(Double(newValue.restitution), forKey: "meteor.lab.bounce")
      defaults.set(newValue.tileCount, forKey: "meteor.lab.count")
      defaults.set(newValue.showVectors, forKey: "meteor.lab.vectors")
      defaults.set(newValue.showTrails, forKey: "meteor.lab.trails")
      defaults.set(newValue.freezeOnContact, forKey: "meteor.lab.freeze")
    }
  }
}

struct LaboratoryMeasurement {
  let time: TimeInterval
  let velocity: CGVector
  let angularVelocity: CGFloat
  let position: CGPoint
  let kineticEnergy: CGFloat
}

final class LaboratoryNotebook {
  private(set) var measurements: [LaboratoryMeasurement] = []
  func append(time: TimeInterval, body: SKPhysicsBody, position: CGPoint) {
    let speedSquared = body.velocity.dx * body.velocity.dx + body.velocity.dy * body.velocity.dy
    let energy = 0.5 * body.mass * speedSquared
    measurements.append(
      LaboratoryMeasurement(
        time: time, velocity: body.velocity, angularVelocity: body.angularVelocity,
        position: position, kineticEnergy: energy))
    if measurements.count > 1800 { measurements.removeFirst(300) }
  }
  var peakSpeed: CGFloat { measurements.map { hypot($0.velocity.dx, $0.velocity.dy) }.max() ?? 0 }
  var peakEnergy: CGFloat { measurements.map(\.kineticEnergy).max() ?? 0 }
  var distance: CGFloat {
    guard measurements.count > 1 else { return 0 }
    return zip(measurements, measurements.dropFirst()).reduce(0) {
      $0 + hypot($1.1.position.x - $1.0.position.x, $1.1.position.y - $1.0.position.y)
    }
  }
  func reset() { measurements.removeAll() }
}

// MARK: - Mode Portal UI

final class ArcadePortalViewController: UIViewController {
  var onPlay: ((ArcadeModeID) -> Void)?
  private let progress = ProgressStore()
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink
    build()
  }

  private func build() {
    let title = UILabel()
    title.text = "ORBIT MODES"
    title.textColor = .white
    title.font = UIFont.systemFont(ofSize: 27, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(title)
    let subtitle = UILabel()
    subtitle.text = "NEW RULES BEYOND THE CAMPAIGN"
    subtitle.textColor = Theme.coral
    subtitle.font = UIFont.monospacedSystemFont(ofSize: 10, weight: .black)
    subtitle.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(subtitle)
    let close = UIButton(type: .system)
    close.setTitle("CLOSE", for: .normal)
    close.setTitleColor(.white, for: .normal)
    close.backgroundColor = Theme.panel
    close.layer.cornerRadius = 12
    close.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 10, weight: .black)
    close.addTarget(self, action: #selector(closePressed), for: .touchUpInside)
    close.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(close)
    let summary = UILabel()
    summary.text =
      "\(ArcadeRecordStore.shared.totalRuns) RUNS  •  \(ArcadeRecordStore.shared.totalScore) TOTAL SCORE"
    summary.textColor = Theme.muted
    summary.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .bold)
    summary.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(summary)
    let scroll = UIScrollView()
    scroll.showsVerticalScrollIndicator = false
    scroll.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(scroll)
    let stack = UIStackView()
    stack.axis = .vertical
    stack.spacing = 12
    stack.translatesAutoresizingMaskIntoConstraints = false
    scroll.addSubview(stack)
    for definition in ArcadeModeCatalog.all {
      let unlocked = totalStars >= definition.minimumStars
      let card = ArcadeModeCard(
        definition: definition, unlocked: unlocked,
        bestScore: ArcadeRecordStore.shared.bestScore(for: definition.id))
      card.onPlay = { [weak self] id in self?.onPlay?(id) }
      stack.addArrangedSubview(card)
    }
    NSLayoutConstraint.activate([
      title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 22),
      title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      subtitle.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 5),
      subtitle.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      close.centerYAnchor.constraint(equalTo: title.centerYAnchor),
      close.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      close.widthAnchor.constraint(equalToConstant: 82),
      close.heightAnchor.constraint(equalToConstant: 36),
      summary.topAnchor.constraint(equalTo: subtitle.bottomAnchor, constant: 14),
      summary.leadingAnchor.constraint(equalTo: subtitle.leadingAnchor),
      scroll.topAnchor.constraint(equalTo: summary.bottomAnchor, constant: 14),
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

  private var totalStars: Int {
    (0..<LevelCatalog.all.count).reduce(0) { $0 + progress.rating(for: $1) }
  }
  @objc private func closePressed() { dismiss(animated: true) }
}

private final class ArcadeModeCard: UIControl {
  let definition: ArcadeModeDefinition
  var onPlay: ((ArcadeModeID) -> Void)?
  init(definition: ArcadeModeDefinition, unlocked: Bool, bestScore: Int) {
    self.definition = definition
    super.init(frame: .zero)
    backgroundColor = unlocked ? Theme.panel : Theme.panel.withAlphaComponent(0.48)
    layer.cornerRadius = 17
    layer.borderWidth = 1
    layer.borderColor =
      unlocked ? definition.id.accent.withAlphaComponent(0.42).cgColor : Theme.dim.cgColor
    heightAnchor.constraint(equalToConstant: 178).isActive = true
    isUserInteractionEnabled = unlocked
    let mode = UILabel()
    mode.text = "SPECIAL MODE"
    mode.textColor = definition.id.accent
    mode.font = UIFont.monospacedSystemFont(ofSize: 8, weight: .black)
    mode.translatesAutoresizingMaskIntoConstraints = false
    addSubview(mode)
    let title = UILabel()
    title.text = definition.title
    title.textColor = unlocked ? .white : Theme.muted
    title.font = UIFont.systemFont(ofSize: 18, weight: .black)
    title.translatesAutoresizingMaskIntoConstraints = false
    addSubview(title)
    let tagline = UILabel()
    tagline.text = definition.id.tagline
    tagline.textColor = Theme.muted
    tagline.font = UIFont.systemFont(ofSize: 10, weight: .semibold)
    tagline.translatesAutoresizingMaskIntoConstraints = false
    addSubview(tagline)
    let mechanics = UILabel()
    mechanics.text = definition.mechanics.prefix(3).map(\.shortLabel).joined(separator: "  •  ")
    mechanics.textColor = definition.id.accent
    mechanics.font = UIFont.monospacedSystemFont(ofSize: 8, weight: .bold)
    mechanics.translatesAutoresizingMaskIntoConstraints = false
    addSubview(mechanics)
    let score = UILabel()
    score.text = unlocked ? "BEST  \(bestScore)" : "UNLOCK AT \(definition.minimumStars) STARS"
    score.textColor = unlocked ? Theme.gold : Theme.dim
    score.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .black)
    score.translatesAutoresizingMaskIntoConstraints = false
    addSubview(score)
    let play = UILabel()
    play.text = unlocked ? "ENTER MODE  ›" : "LOCKED"
    play.textColor = unlocked ? definition.id.accent : Theme.dim
    play.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .black)
    play.translatesAutoresizingMaskIntoConstraints = false
    addSubview(play)
    NSLayoutConstraint.activate([
      mode.topAnchor.constraint(equalTo: topAnchor, constant: 16),
      mode.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 17),
      title.topAnchor.constraint(equalTo: mode.bottomAnchor, constant: 7),
      title.leadingAnchor.constraint(equalTo: mode.leadingAnchor),
      tagline.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 5),
      tagline.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      tagline.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -15),
      mechanics.topAnchor.constraint(equalTo: tagline.bottomAnchor, constant: 18),
      mechanics.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      score.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      score.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -17),
      play.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -17),
      play.centerYAnchor.constraint(equalTo: score.centerYAnchor),
    ])
    addTarget(self, action: #selector(pressed), for: .touchUpInside)
    accessibilityLabel =
      "\(definition.title). \(definition.id.tagline). \(unlocked ? "Unlocked" : "Locked at \(definition.minimumStars) stars")"
  }
  required init?(coder: NSCoder) { fatalError() }
  @objc private func pressed() { onPlay?(definition.id) }
}

final class ArcadeBriefingViewController: UIViewController {
  let mode: ArcadeModeID
  var onStart: ((ArcadeModeID) -> Void)?
  init(mode: ArcadeModeID) {
    self.mode = mode
    super.init(nibName: nil, bundle: nil)
  }
  required init?(coder: NSCoder) { fatalError() }
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink
    build()
  }

  private func build() {
    let definition = ArcadeModeCatalog.definition(mode)
    let seed = ArcadeSeedFactory.seed(for: mode)
    let title = UILabel()
    title.text = definition.title
    title.textColor = .white
    title.font = UIFont.systemFont(ofSize: 28, weight: .black)
    title.numberOfLines = 0
    title.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(title)
    let tag = UILabel()
    tag.text = seed.signature
    tag.textColor = mode.accent
    tag.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .black)
    tag.numberOfLines = 0
    tag.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(tag)
    let detail = UILabel()
    detail.text = mode.detail
    detail.textColor = Theme.muted
    detail.font = UIFont.systemFont(ofSize: 14, weight: .medium)
    detail.numberOfLines = 0
    detail.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(detail)
    let rules = UIStackView()
    rules.axis = .vertical
    rules.spacing = 10
    rules.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(rules)
    let entries = [
      "STAGES": definition.isEndless ? "ENDLESS" : "\(definition.stageCount)",
      "START TIME": definition.startingTime.map { "\(Int($0)) SEC" } ?? "UNTIMED",
      "INTEGRITY": definition.startingIntegrity.map(String.init) ?? "N/A",
      "RELICS": definition.allowsRelics ? "ENABLED" : "DISABLED",
      "ASSISTS": definition.allowsAssists ? "ENABLED" : "DISABLED",
    ]
    for key in entries.keys.sorted() {
      let row = UILabel()
      row.text = "\(key)     \(entries[key] ?? "")"
      row.textColor = Theme.muted
      row.font = UIFont.monospacedSystemFont(ofSize: 10, weight: .bold)
      row.backgroundColor = Theme.panel
      row.layer.cornerRadius = 8
      row.clipsToBounds = true
      row.heightAnchor.constraint(equalToConstant: 36).isActive = true
      rules.addArrangedSubview(row)
    }
    let start = UIButton(type: .system)
    start.setTitle("START MODE", for: .normal)
    start.setTitleColor(Theme.ink, for: .normal)
    start.backgroundColor = mode.accent
    start.layer.cornerRadius = 14
    start.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .black)
    start.addTarget(self, action: #selector(startPressed), for: .touchUpInside)
    start.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(start)
    let close = UIButton(type: .system)
    close.setTitle("NOT NOW", for: .normal)
    close.setTitleColor(.white, for: .normal)
    close.backgroundColor = Theme.panel
    close.layer.cornerRadius = 14
    close.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .black)
    close.addTarget(self, action: #selector(closePressed), for: .touchUpInside)
    close.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(close)
    NSLayoutConstraint.activate([
      title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 38),
      title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
      title.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
      tag.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 8),
      tag.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      tag.trailingAnchor.constraint(equalTo: title.trailingAnchor),
      detail.topAnchor.constraint(equalTo: tag.bottomAnchor, constant: 24),
      detail.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      detail.trailingAnchor.constraint(equalTo: title.trailingAnchor),
      rules.topAnchor.constraint(equalTo: detail.bottomAnchor, constant: 28),
      rules.leadingAnchor.constraint(equalTo: title.leadingAnchor),
      rules.trailingAnchor.constraint(equalTo: title.trailingAnchor),
      start.bottomAnchor.constraint(equalTo: close.topAnchor, constant: -10),
      start.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      start.widthAnchor.constraint(equalToConstant: 230),
      start.heightAnchor.constraint(equalToConstant: 50),
      close.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -22),
      close.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      close.widthAnchor.constraint(equalToConstant: 230),
      close.heightAnchor.constraint(equalToConstant: 46),
    ])
  }

  @objc private func startPressed() { onStart?(mode) }
  @objc private func closePressed() { dismiss(animated: true) }
}

final class ArcadeRunViewController: UIViewController {
  private let coordinator: ArcadeRunCoordinator
  private let sceneView = ArcadeOrbitView()
  private let stageLabel = UILabel()
  private let scoreLabel = UILabel()
  private let objectiveLabel = UILabel()
  private let messageLabel = UILabel()
  private var timer: CADisplayLink?
  private var lastTime: CFTimeInterval = 0

  init(mode: ArcadeModeID) {
    coordinator = ArcadeRunCoordinator(mode: mode)
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) { fatalError() }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = Theme.ink
    build()
    coordinator.onEvent = { [weak self] event in self?.handle(event) }
    coordinator.begin()
    let displayLink = CADisplayLink(target: self, selector: #selector(tick(_:)))
    displayLink.add(to: .main, forMode: .common)
    timer = displayLink
  }

  deinit { timer?.invalidate() }

  private func build() {
    let accent = coordinator.definition.id.accent
    stageLabel.textColor = accent
    stageLabel.font = UIFont.monospacedSystemFont(ofSize: 10, weight: .black)
    stageLabel.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(stageLabel)
    scoreLabel.textColor = .white
    scoreLabel.font = UIFont.monospacedSystemFont(ofSize: 13, weight: .black)
    scoreLabel.textAlignment = .right
    scoreLabel.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(scoreLabel)
    sceneView.accent = accent
    sceneView.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(sceneView)
    objectiveLabel.textColor = Theme.muted
    objectiveLabel.font = UIFont.monospacedSystemFont(ofSize: 10, weight: .bold)
    objectiveLabel.textAlignment = .center
    objectiveLabel.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(objectiveLabel)
    messageLabel.textColor = accent
    messageLabel.font = UIFont.systemFont(ofSize: 20, weight: .black)
    messageLabel.textAlignment = .center
    messageLabel.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(messageLabel)

    let controls = UIStackView()
    controls.axis = .horizontal
    controls.spacing = 12
    controls.distribution = .fillEqually
    controls.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(controls)
    let left = runButton("↺ ROTATE", accent: Theme.panel)
    left.addAction(UIAction { [weak self] _ in self?.rotate(-1) }, for: .touchUpInside)
    let land = runButton("LAND", accent: accent)
    land.addAction(UIAction { [weak self] _ in self?.land() }, for: .touchUpInside)
    let right = runButton("ROTATE ↻", accent: Theme.panel)
    right.addAction(UIAction { [weak self] _ in self?.rotate(1) }, for: .touchUpInside)
    controls.addArrangedSubview(left)
    controls.addArrangedSubview(land)
    controls.addArrangedSubview(right)
    let close = runButton("END RUN", accent: Theme.panel)
    close.addTarget(self, action: #selector(closePressed), for: .touchUpInside)
    view.addSubview(close)

    NSLayoutConstraint.activate([
      stageLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 18),
      stageLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      scoreLabel.centerYAnchor.constraint(equalTo: stageLabel.centerYAnchor),
      scoreLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
      sceneView.topAnchor.constraint(equalTo: stageLabel.bottomAnchor, constant: 28),
      sceneView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      sceneView.widthAnchor.constraint(equalToConstant: 320),
      sceneView.heightAnchor.constraint(equalToConstant: 380),
      objectiveLabel.topAnchor.constraint(equalTo: sceneView.bottomAnchor, constant: 14),
      objectiveLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
      objectiveLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
      messageLabel.topAnchor.constraint(equalTo: objectiveLabel.bottomAnchor, constant: 12),
      messageLabel.leadingAnchor.constraint(equalTo: objectiveLabel.leadingAnchor),
      messageLabel.trailingAnchor.constraint(equalTo: objectiveLabel.trailingAnchor),
      controls.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
      controls.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
      controls.bottomAnchor.constraint(equalTo: close.topAnchor, constant: -10),
      controls.heightAnchor.constraint(equalToConstant: 48),
      close.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      close.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
      close.widthAnchor.constraint(equalToConstant: 150),
      close.heightAnchor.constraint(equalToConstant: 38),
    ])
  }

  private func runButton(_ title: String, accent: UIColor) -> UIButton {
    let button = UIButton(type: .system)
    button.setTitle(title, for: .normal)
    button.setTitleColor(accent == Theme.panel ? .white : Theme.ink, for: .normal)
    button.backgroundColor = accent
    button.layer.cornerRadius = 12
    button.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .black)
    button.translatesAutoresizingMaskIntoConstraints = false
    return button
  }

  private func rotate(_ direction: CGFloat) {
    sceneView.rotate(direction: direction)
    coordinator.registerRotation(precise: Bool.random())
    HapticFeedback.shared.rotate()
  }

  private func land() {
    let accuracy = sceneView.landingAccuracy
    if coordinator.definition.id == .shardCircuit {
      coordinator.registerShard(routeDistance: accuracy * 100)
    } else {
      coordinator.registerLanding(correct: accuracy < 0.62, speed: accuracy * 14)
    }
    sceneView.attemptLanding(success: accuracy < 0.62)
  }

  @objc private func tick(_ link: CADisplayLink) {
    let delta = lastTime == 0 ? 1.0 / 60.0 : min(0.1, link.timestamp - lastTime)
    lastTime = link.timestamp
    coordinator.update(delta: delta)
    sceneView.update(delta: delta)
  }

  private func handle(_ event: ArcadeRunEvent) {
    switch event {
    case .snapshot(let snapshot):
      stageLabel.text =
        "\(snapshot.mode.title)  •  STAGE \(min(snapshot.stageIndex + 1, snapshot.totalStages))/\(snapshot.totalStages)"
      scoreLabel.text = "\(snapshot.score)  ×\(String(format: "%.1f", snapshot.multiplier))"
      var status = "OBJECTIVE  \(snapshot.collected)/\(snapshot.target)"
      if let time = snapshot.remainingTime { status += "  •  \(Int(time))s" }
      if let integrity = snapshot.integrity { status += "  •  \(integrity)%" }
      objectiveLabel.text = status
      messageLabel.text = snapshot.lastMessage
    case .stageStarted(let stage): sceneView.configure(stage: stage)
    case .stageCompleted:
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak self] in
        self?.coordinator.continueFromIntermission()
      }
    case .runCompleted(let result): showResult(result: result, failed: false)
    case .runFailed: showResult(result: nil, failed: true)
    case .comboChanged, .timeChanged, .integrityChanged, .reward: break
    }
  }

  private func showResult(result: ArcadeResult?, failed: Bool) {
    timer?.invalidate()
    if let result { ModeUsageStore.shared.record(result) }
    let alert = UIAlertController(
      title: failed ? "RUN ENDED" : "MODE COMPLETE",
      message: result.map {
        "Score \($0.score) • Best combo \($0.bestCombo) • +\($0.rewardDust) dust"
      } ?? "The orbit could not continue.", preferredStyle: .alert)
    alert.addAction(
      UIAlertAction(title: "RETURN", style: .default) { [weak self] _ in
        self?.dismiss(animated: true)
      })
    present(alert, animated: true)
  }

  @objc private func closePressed() { dismiss(animated: true) }
}

private final class ArcadeOrbitView: UIView {
  var accent = Theme.mint
  private var angle: CGFloat = 0
  private var markerAngle: CGFloat = 0
  private var markerSpeed: CGFloat = 1.3
  var landingAccuracy: CGFloat { abs(sin(markerAngle - angle)) }
  override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext() else { return }
    let center = CGPoint(x: rect.midX, y: rect.midY)
    context.setFillColor(Theme.navy.cgColor)
    context.fillEllipse(in: CGRect(x: center.x - 132, y: center.y - 132, width: 264, height: 264))
    context.setStrokeColor(accent.withAlphaComponent(0.7).cgColor)
    context.setLineWidth(3)
    context.strokeEllipse(in: CGRect(x: center.x - 132, y: center.y - 132, width: 264, height: 264))
    context.saveGState()
    context.translateBy(x: center.x, y: center.y)
    context.rotate(by: angle)
    context.setFillColor(accent.withAlphaComponent(0.18).cgColor)
    context.fill(CGRect(x: -118, y: -9, width: 236, height: 18))
    context.setFillColor(Theme.gold.cgColor)
    context.fillEllipse(in: CGRect(x: -18, y: 92, width: 36, height: 36))
    context.restoreGState()
    let marker = CGPoint(x: center.x + cos(markerAngle) * 105, y: center.y + sin(markerAngle) * 105)
    context.setFillColor(UIColor.white.cgColor)
    context.fillEllipse(in: CGRect(x: marker.x - 13, y: marker.y - 17, width: 26, height: 34))
  }
  func configure(stage: ArcadeStage) {
    angle = stage.layoutRotation
    markerSpeed = 1.1 + CGFloat(stage.index) * 0.08
    setNeedsDisplay()
  }
  func rotate(direction: CGFloat) {
    angle += direction * .pi / 2
    UIView.animate(withDuration: 0.2) {
      self.transform = CGAffineTransform(rotationAngle: direction * 0.03)
    } completion: { _ in
      self.transform = .identity
      self.setNeedsDisplay()
    }
  }
  func update(delta: TimeInterval) {
    markerAngle += markerSpeed * CGFloat(delta)
    setNeedsDisplay()
  }
  func attemptLanding(success: Bool) {
    backgroundColor = (success ? Theme.mint : Theme.coral).withAlphaComponent(0.08)
    UIView.animate(withDuration: 0.3) { self.backgroundColor = .clear }
  }
}
