import SpriteKit
import UIKit

struct PlayerProfile: Codable, Equatable {
  var displayName: String
  var createdAt: Date
  var lastSeenAt: Date
  var totalPlayTime: TimeInterval
  var totalRotations: Int
  var totalLandings: Int
  var totalFailures: Int
  var longestStreak: Int
  var currentStreak: Int
  var favoriteMechanic: NovelMechanic?
  var selectedPalette: String
  var onboardingVersion: Int
  var flags: Set<String>

  static let initial = PlayerProfile(
    displayName: "ORBITER", createdAt: Date(), lastSeenAt: Date(), totalPlayTime: 0,
    totalRotations: 0, totalLandings: 0, totalFailures: 0, longestStreak: 0, currentStreak: 0,
    favoriteMechanic: nil, selectedPalette: "mint", onboardingVersion: 1, flags: [])
}

final class PlayerProfileStore {
  static let shared = PlayerProfileStore()
  private let defaults = UserDefaults.standard
  private let key = "meteor.player.profile"
  private init() {}

  var profile: PlayerProfile {
    get {
      guard let data = defaults.data(forKey: key),
        let value = try? JSONDecoder().decode(PlayerProfile.self, from: data)
      else { return .initial }
      return value
    }
    set { if let data = try? JSONEncoder().encode(newValue) { defaults.set(data, forKey: key) } }
  }

  func updateName(_ name: String) {
    var value = profile
    value.displayName =
      name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      ? "ORBITER" : String(name.prefix(18))
    value.lastSeenAt = Date()
    profile = value
  }
  func recordPlaytime(_ value: TimeInterval) {
    var current = profile
    current.totalPlayTime += max(0, value)
    current.lastSeenAt = Date()
    profile = current
  }
  func recordRotation() {
    var current = profile
    current.totalRotations += 1
    profile = current
  }
  func recordLanding(mechanic: NovelMechanic?) {
    var current = profile
    current.totalLandings += 1
    if let mechanic { current.favoriteMechanic = mechanic }
    profile = current
  }
  func recordFailure() {
    var current = profile
    current.totalFailures += 1
    current.currentStreak = 0
    profile = current
  }
  func recordSuccess() {
    var current = profile
    current.currentStreak += 1
    current.longestStreak = max(current.longestStreak, current.currentStreak)
    profile = current
  }
  func addFlag(_ flag: String) {
    var current = profile
    current.flags.insert(flag)
    profile = current
  }
  func hasFlag(_ flag: String) -> Bool { profile.flags.contains(flag) }
  func reset() { defaults.removeObject(forKey: key) }
}

struct GhostFrame: Codable, Equatable {
  let time: TimeInterval
  let angle: CGFloat
  let tilePositions: [CGPointCodable]
  let landed: Int
  let score: Int
}

struct CGPointCodable: Codable, Equatable {
  let x: Double
  let y: Double
  init(_ point: CGPoint) {
    x = Double(point.x)
    y = Double(point.y)
  }
  var point: CGPoint { CGPoint(x: x, y: y) }
}

struct GhostRun: Codable, Equatable {
  let level: Int
  let rating: Int
  let score: Int
  let rotations: Int
  let duration: TimeInterval
  let frames: [GhostFrame]
  let createdAt: Date
  var identifier: String { "ghost-\(level)-\(Int(createdAt.timeIntervalSince1970))" }
}

final class GhostRecorder {
  private(set) var frames: [GhostFrame] = []
  private var recording = false
  private var elapsed: TimeInterval = 0
  func begin() {
    frames.removeAll()
    elapsed = 0
    recording = true
  }
  func tick(delta: TimeInterval, angle: CGFloat, tiles: [CGPoint], landed: Int, score: Int) {
    guard recording else { return }
    elapsed += max(0, delta)
    frames.append(
      GhostFrame(
        time: elapsed, angle: angle, tilePositions: tiles.map { CGPointCodable($0) },
        landed: landed,
        score: score))
    if frames.count > 3600 { frames.removeFirst(600) }
  }
  func finish(level: Int, rating: Int, rotations: Int, score: Int) -> GhostRun {
    recording = false
    return GhostRun(
      level: level, rating: rating, score: score, rotations: rotations, duration: elapsed,
      frames: frames, createdAt: Date())
  }
  func reset() {
    frames.removeAll()
    recording = false
    elapsed = 0
  }
}

final class GhostLibrary {
  static let shared = GhostLibrary()
  private let defaults = UserDefaults.standard
  private let key = "meteor.ghosts"
  private init() {}
  private var ghosts: [GhostRun] {
    guard let data = defaults.data(forKey: key),
      let values = try? JSONDecoder().decode([GhostRun].self, from: data)
    else { return [] }
    return values
  }
  func save(_ ghost: GhostRun) {
    var values = ghosts.filter { $0.level != ghost.level }
    values.append(ghost)
    values = Array(values.sorted { $0.createdAt > $1.createdAt }.prefix(120))
    if let data = try? JSONEncoder().encode(values) { defaults.set(data, forKey: key) }
  }
  func ghost(for level: Int) -> GhostRun? { ghosts.first { $0.level == level } }
  func delete(level: Int) {
    let values = ghosts.filter { $0.level != level }
    if let data = try? JSONEncoder().encode(values) { defaults.set(data, forKey: key) }
  }
  var count: Int { ghosts.count }
  var totalFrames: Int { ghosts.reduce(0) { $0 + $1.frames.count } }
  func reset() { defaults.removeObject(forKey: key) }
}

final class GhostPlaybackController {
  private(set) var ghost: GhostRun?
  private(set) var elapsed: TimeInterval = 0
  private(set) var isPlaying = false
  var onFrame: ((GhostFrame) -> Void)?
  var onFinish: (() -> Void)?
  func load(_ ghost: GhostRun) {
    self.ghost = ghost
    elapsed = 0
    isPlaying = false
  }
  func play() {
    guard ghost != nil else { return }
    elapsed = 0
    isPlaying = true
  }
  func pause() { isPlaying = false }
  func stop() {
    isPlaying = false
    elapsed = 0
  }
  func update(delta: TimeInterval) {
    guard isPlaying, let ghost else { return }
    elapsed += max(0, delta)
    if let frame = ghost.frames.last(where: { $0.time <= elapsed }) { onFrame?(frame) }
    if elapsed >= ghost.duration {
      isPlaying = false
      onFinish?()
    }
  }
  func frame(at progress: CGFloat) -> GhostFrame? {
    guard let ghost else { return nil }
    let time = max(0, min(1, progress)) * ghost.duration
    return ghost.frames.last { $0.time <= time } ?? ghost.frames.first
  }
}

enum DifficultyAxis: String, CaseIterable, Codable {
  case gravityStrength
  case spawnDensity
  case hazardRadius
  case targetRadius
  case turnPressure
  case timePressure
  case terrainMotion
  case visualNoise
}

struct DifficultyProfile: Codable, Equatable {
  var level: Int
  var axes: [DifficultyAxis: Double]
  var label: String
  var explanation: String
  var isAssistMode: Bool
  var isChallengeMode: Bool
  func value(_ axis: DifficultyAxis) -> Double { axes[axis] ?? 1 }
}

enum DifficultyPresets {
  static let story = DifficultyProfile(
    level: 0, axes: Dictionary(uniqueKeysWithValues: DifficultyAxis.allCases.map { ($0, 1) }),
    label: "STORY", explanation: "The authored campaign curve.", isAssistMode: false,
    isChallengeMode: false)
  static let explorer = DifficultyProfile(
    level: -1,
    axes: Dictionary(
      uniqueKeysWithValues: DifficultyAxis.allCases.map { ($0, $0 == .hazardRadius ? 0.72 : 0.82) }),
    label: "EXPLORER", explanation: "A forgiving route for learning new mechanics.",
    isAssistMode: true, isChallengeMode: false)
  static let overdrive = DifficultyProfile(
    level: 2,
    axes: Dictionary(
      uniqueKeysWithValues: DifficultyAxis.allCases.map { ($0, $0 == .targetRadius ? 0.7 : 1.28) }),
    label: "OVERDRIVE", explanation: "Small targets, faster motion and harsher hazards.",
    isAssistMode: false, isChallengeMode: true)
  static func forLevel(_ index: Int) -> DifficultyProfile {
    let world = Double(index / 15)
    let phase = Double(index % 15) / 15
    var axes = Dictionary(
      uniqueKeysWithValues: DifficultyAxis.allCases.map { ($0, 1 + world * 0.08 + phase * 0.12) })
    axes[.targetRadius] = max(0.68, 1 - world * 0.025 - phase * 0.08)
    axes[.timePressure] = 1 + max(0, world - 2) * 0.12
    return DifficultyProfile(
      level: index, axes: axes, label: world < 2 ? "CALIBRATION" : world < 5 ? "ACTIVE" : "EXPERT",
      explanation: "Adaptive story profile for level \(index + 1).", isAssistMode: false,
      isChallengeMode: world >= 6)
  }
}

final class DifficultyDirector {
  private(set) var profile = DifficultyPresets.story
  private(set) var recentResults: [Bool] = []
  func configure(level: Int, assist: Bool = false, challenge: Bool = false) {
    profile =
      challenge
      ? DifficultyPresets.overdrive
      : assist ? DifficultyPresets.explorer : DifficultyPresets.forLevel(level)
    recentResults.removeAll()
  }
  func register(success: Bool, rotations: Int, elapsed: TimeInterval) {
    recentResults.append(success)
    if recentResults.count > 8 { recentResults.removeFirst() }
    adapt()
  }
  private func adapt() {
    let failures = recentResults.filter { !$0 }.count
    let wins = recentResults.count - failures
    if failures >= 3 {
      profile.axes[.hazardRadius] = max(0.68, profile.value(.hazardRadius) - 0.04)
      profile.axes[.targetRadius] = min(1.15, profile.value(.targetRadius) + 0.04)
    } else if wins >= 5 && profile.isChallengeMode == false {
      profile.axes[.terrainMotion] = min(1.35, profile.value(.terrainMotion) + 0.03)
      profile.axes[.turnPressure] = min(1.25, profile.value(.turnPressure) + 0.02)
    }
  }
  var trend: String {
    let failures = recentResults.filter { !$0 }.count
    if failures >= 3 { return "CALMING ROUTE" }
    if recentResults.count > 3 && failures == 0 { return "PUSHING FRONTIER" }
    return "CALIBRATING"
  }
  func reset() {
    profile = DifficultyPresets.story
    recentResults.removeAll()
  }
}

struct InputProfile: Codable, Equatable {
  var rotationMode: RotationInputMode
  var swipeThreshold: CGFloat
  var swipeCooldown: TimeInterval
  var tapZones: Bool
  var holdToPreview: Bool
  var hapticIntensity: CGFloat
  var announceObjectives: Bool
  var announceWarnings: Bool
  var colorblindMode: ColorblindMode
  var reduceFlashes: Bool
  static let standard = InputProfile(
    rotationMode: .cardinal, swipeThreshold: 45, swipeCooldown: 0.18, tapZones: true,
    holdToPreview: true, hapticIntensity: 1, announceObjectives: true, announceWarnings: true,
    colorblindMode: .none, reduceFlashes: false)
}

enum RotationInputMode: String, Codable, CaseIterable { case cardinal, smooth, adaptive }
enum ColorblindMode: String, Codable, CaseIterable {
  case none, deuteranopia, protanopia, tritanopia
}

final class InputProfileStore {
  static let shared = InputProfileStore()
  private let defaults = UserDefaults.standard
  private let key = "meteor.input.profile"
  private init() {}
  var profile: InputProfile {
    get {
      guard let data = defaults.data(forKey: key),
        let value = try? JSONDecoder().decode(InputProfile.self, from: data)
      else { return .standard }
      return value
    }
    set { if let data = try? JSONEncoder().encode(newValue) { defaults.set(data, forKey: key) } }
  }
  func update(_ block: (inout InputProfile) -> Void) {
    var value = profile
    block(&value)
    profile = value
  }
  func reset() { defaults.removeObject(forKey: key) }
}

final class AccessibleGestureRouter {
  private(set) var lastInputDate: Date = .distantPast
  private(set) var suppressedInputs = 0
  var onRotate: ((CGFloat) -> Void)?
  var onPreview: (() -> Void)?
  func receive(_ gesture: InputGesture) {
    let profile = InputProfileStore.shared.profile
    let now = Date()
    guard now.timeIntervalSince(lastInputDate) >= profile.swipeCooldown else {
      suppressedInputs += 1
      return
    }
    switch gesture.direction {
    case .left:
      onRotate?(-.pi / 2)
      lastInputDate = now
    case .right:
      onRotate?(.pi / 2)
      lastInputDate = now
    case .up where profile.holdToPreview:
      onPreview?()
      lastInputDate = now
    default: break
    }
  }
  func reset() {
    lastInputDate = .distantPast
    suppressedInputs = 0
  }
}

struct ExpandedAchievement: Codable, Equatable {
  let id: String
  let title: String
  let detail: String
  let target: Int
  var progress: Int
  let reward: Int
  var complete: Bool { progress >= target }
}

enum ExpandedAchievementCatalog {
  static let all: [ExpandedAchievement] = [
    ExpandedAchievement(
      id: "ghost-author", title: "GHOST AUTHOR", detail: "Record a personal ghost run.", target: 1,
      progress: 0, reward: 60),
    ExpandedAchievement(
      id: "mode-tour", title: "MODE TOUR", detail: "Play every special mode.",
      target: ArcadeModeID.allCases.count, progress: 0, reward: 220),
    ExpandedAchievement(
      id: "shard-million", title: "SHARD CONSTELLATION", detail: "Collect 100 star shards.",
      target: 100, progress: 0, reward: 180),
    ExpandedAchievement(
      id: "quiet-lab", title: "QUIET LAB", detail: "Run a ten-minute laboratory experiment.",
      target: 600, progress: 0, reward: 140),
    ExpandedAchievement(
      id: "weekly-summit", title: "WEEKLY SUMMIT", detail: "Clear the weekly expedition.",
      target: 1, progress: 400, reward: 300),
    ExpandedAchievement(
      id: "combo-eight", title: "EIGHTFOLD LINK", detail: "Reach an eight landing combo.",
      target: 8, progress: 0, reward: 180),
    ExpandedAchievement(
      id: "archive-auditor", title: "ARCHIVE AUDITOR", detail: "Open the orbit lab diagnostics.",
      target: 1, progress: 0, reward: 80),
    ExpandedAchievement(
      id: "relic-collector", title: "RELIC COLLECTOR", detail: "Own six relics.", target: 6,
      progress: 0, reward: 240),
  ]
}

final class ExpandedAchievementStore {
  static let shared = ExpandedAchievementStore()
  private let defaults = UserDefaults.standard
  private let key = "meteor.achievements.expanded"
  private init() {}
  private var values: [ExpandedAchievement] {
    guard let data = defaults.data(forKey: key),
      let items = try? JSONDecoder().decode([ExpandedAchievement].self, from: data)
    else { return ExpandedAchievementCatalog.all }
    return items
  }
  var all: [ExpandedAchievement] { values }
  func advance(_ id: String, by amount: Int = 1) {
    var current = values
    guard let index = current.firstIndex(where: { $0.id == id }) else { return }
    current[index].progress = min(current[index].target, current[index].progress + amount)
    save(current)
  }
  func replace(_ value: ExpandedAchievement) {
    var current = values
    guard let index = current.firstIndex(where: { $0.id == value.id }) else { return }
    current[index] = value
    save(current)
  }
  func rewardIfComplete(_ id: String) -> Int {
    guard let item = values.first(where: { $0.id == id && $0.complete }), !claimed.contains(id)
    else { return 0 }
    var current = claimed
    current.insert(id)
    defaults.set(Array(current), forKey: "meteor.achievements.expanded.claimed")
    OrbitEconomy.shared.dust += item.reward
    return item.reward
  }
  private var claimed: Set<String> {
    Set(defaults.stringArray(forKey: "meteor.achievements.expanded.claimed") ?? [])
  }
  private func save(_ value: [ExpandedAchievement]) {
    if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key) }
  }
  func reset() {
    defaults.removeObject(forKey: key)
    defaults.removeObject(forKey: "meteor.achievements.expanded.claimed")
  }
}

struct ModeUsageRecord: Codable, Equatable {
  let mode: ArcadeModeID
  var runs: Int
  var completions: Int
  var totalScore: Int
  var bestScore: Int
  var bestCombo: Int
  var lastPlayed: Date
}

final class ModeUsageStore {
  static let shared = ModeUsageStore()
  private let defaults = UserDefaults.standard
  private let key = "meteor.mode.usage"
  private init() {}
  private var records: [ModeUsageRecord] {
    guard let data = defaults.data(forKey: key),
      let values = try? JSONDecoder().decode([ModeUsageRecord].self, from: data)
    else { return [] }
    return values
  }
  func record(_ result: ArcadeResult) {
    var current = records
    let existing = current.first { $0.mode == result.mode }
    var value =
      existing
      ?? ModeUsageRecord(
        mode: result.mode, runs: 0, completions: 0, totalScore: 0, bestScore: 0, bestCombo: 0,
        lastPlayed: Date())
    value.runs += 1
    value.completions +=
      result.stagesCleared == ArcadeModeCatalog.definition(result.mode).stageCount
        && !ArcadeModeCatalog.definition(result.mode).isEndless ? 1 : 0
    value.totalScore += result.score
    value.bestScore = max(value.bestScore, result.score)
    value.bestCombo = max(value.bestCombo, result.bestCombo)
    value.lastPlayed = result.date
    current.removeAll { $0.mode == result.mode }
    current.append(value)
    save(current)
  }
  func record(for mode: ArcadeModeID) -> ModeUsageRecord? { records.first { $0.mode == mode } }
  var mostPlayed: ArcadeModeID? { records.max { $0.runs < $1.runs }?.mode }
  private func save(_ value: [ModeUsageRecord]) {
    if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key) }
  }
}

struct NotificationPreference: Codable, Equatable {
  var dailyOrbit: Bool = true
  var contracts: Bool = true
  var weeklyExpedition: Bool = true
  var streakReminder: Bool = true
  var achievementUnlocks: Bool = true
  var quietHoursStart: Int = 22
  var quietHoursEnd: Int = 8
}

final class NotificationPreferenceStore {
  static let shared = NotificationPreferenceStore()
  private let defaults = UserDefaults.standard
  private init() {}
  var preference: NotificationPreference {
    get {
      guard let data = defaults.data(forKey: "meteor.notifications"),
        let value = try? JSONDecoder().decode(NotificationPreference.self, from: data)
      else { return NotificationPreference() }
      return value
    }
    set {
      if let data = try? JSONEncoder().encode(newValue) {
        defaults.set(data, forKey: "meteor.notifications")
      }
    }
  }
  func update(_ block: (inout NotificationPreference) -> Void) {
    var value = preference
    block(&value)
    preference = value
  }
  func isQuiet(hour: Int) -> Bool {
    let value = preference
    if value.quietHoursStart > value.quietHoursEnd {
      return hour >= value.quietHoursStart || hour < value.quietHoursEnd
    }
    return hour >= value.quietHoursStart && hour < value.quietHoursEnd
  }
}

struct SessionDigest {
  let date: Date
  let duration: TimeInterval
  let levels: Int
  let stars: Int
  let score: Int
  let failures: Int
  let modes: Set<ArcadeModeID>
}

final class SessionDigestBuilder {
  private let startedAt = Date()
  private var levels = 0
  private var stars = 0
  private var score = 0
  private var failures = 0
  private var modes: Set<ArcadeModeID> = []
  func level(rating: Int, score: Int) {
    levels += 1
    stars += rating
    self.score += score
  }
  func failure() { failures += 1 }
  func mode(_ mode: ArcadeModeID) { modes.insert(mode) }
  func finish() -> SessionDigest {
    let digest = SessionDigest(
      date: Date(), duration: Date().timeIntervalSince(startedAt), levels: levels, stars: stars,
      score: score, failures: failures, modes: modes)
    PlayerProfileStore.shared.recordPlaytime(digest.duration)
    return digest
  }
}

struct ProductDiagnostics {
  let swiftLineCount: Int
  let levels: Int
  let authoredLevels: Int
  let novelRules: Int
  let arcadeModes: Int
  let relics: Int
  let achievements: Int
  let validationFindings: Int
  let ghostRuns: Int
  let modeRuns: Int
  let notes: [String]
}

enum ProductDiagnosticsBuilder {
  static func build(lineCount: Int) -> ProductDiagnostics {
    let findings = OfficeContentValidator.summary()
    return ProductDiagnostics(
      swiftLineCount: lineCount, levels: LevelCatalog.all.count,
      authoredLevels: AuthoredContentCatalog.all.count,
      novelRules: NovelLevelRuleCatalog.all().count, arcadeModes: ArcadeModeID.allCases.count,
      relics: RelicID.allCases.count,
      achievements: AchievementID.allCases.count + ExpandedAchievementCatalog.all.count,
      validationFindings: findings["total"] ?? 0, ghostRuns: GhostLibrary.shared.count,
      modeRuns: ArcadeRecordStore.shared.totalRuns,
      notes: [
        "Challenge", "Funny", "All mode seeds are deterministic",
        "Physics remains player-controlled through planet rotation",
      ])
  }
}
