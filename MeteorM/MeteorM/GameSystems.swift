import AVFoundation
import SpriteKit
import UIKit

enum GameSound: String, CaseIterable {
  case menuOpen
  case rotate
  case tileDrop
  case tileBounce
  case targetLock
  case levelComplete
  case levelFailed
  case button
  case achievement
}

final class Soundscape {
  static let shared = Soundscape()
  private var players: [GameSound: TonePlayer] = [:]
  private var isPrepared = false
  private init() {}

  func prepare() {
    guard !isPrepared else { return }
    isPrepared = true
    try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
    try? AVAudioSession.sharedInstance().setActive(true)
  }

  func play(_ sound: GameSound) {
    guard SettingsStore.shared.soundEnabled else { return }
    prepare()
    let frequency: Double
    switch sound {
    case .rotate: frequency = 420
    case .tileDrop: frequency = 180
    case .tileBounce: frequency = 680
    case .targetLock: frequency = 840
    case .levelComplete: frequency = 980
    case .levelFailed: frequency = 120
    case .menuOpen: frequency = 500
    case .button: frequency = 560
    case .achievement: frequency = 1200
    }
    let duration = sound == .levelComplete ? 0.22 : 0.08
    let player = TonePlayer(frequency: frequency, duration: duration)
    players[sound] = player
    player.play()
  }
}

final class TonePlayer: NSObject, AVAudioPlayerDelegate {
  private let player: AVAudioPlayer?
  init(frequency: Double, duration: Double) {
    let sampleRate = 44_100.0
    let count = Int(sampleRate * duration)
    var data = Data(count: count * 2)
    data.withUnsafeMutableBytes { buffer in
      let samples = buffer.bindMemory(to: Int16.self)
      for index in 0..<count {
        let envelope = min(1.0, Double(index) / 500.0) * min(1.0, Double(count - index) / 1200.0)
        let value = sin(Double(index) / sampleRate * frequency * Double.pi * 2) * 0.16 * envelope
        samples[index] = Int16(value * Double(Int16.max))
      }
    }
    var header = Data()
    header.append(contentsOf: Array("RIFF".utf8))
    var fileSize = UInt32(36 + data.count).littleEndian
    header.append(Data(bytes: &fileSize, count: 4))
    header.append(contentsOf: Array("WAVEfmt ".utf8))
    var subchunk = UInt32(16).littleEndian
    header.append(Data(bytes: &subchunk, count: 4))
    var format = UInt16(1).littleEndian
    var channels = UInt16(1).littleEndian
    var rate = UInt32(sampleRate).littleEndian
    var bytesPerSecond = UInt32(sampleRate * 2).littleEndian
    var block = UInt16(2).littleEndian
    var bits = UInt16(16).littleEndian
    header.append(Data(bytes: &format, count: 2))
    header.append(Data(bytes: &channels, count: 2))
    header.append(Data(bytes: &rate, count: 4))
    header.append(Data(bytes: &bytesPerSecond, count: 4))
    header.append(Data(bytes: &block, count: 2))
    header.append(Data(bytes: &bits, count: 2))
    header.append(contentsOf: Array("data".utf8))
    var dataSize = UInt32(data.count).littleEndian
    header.append(Data(bytes: &dataSize, count: 4))
    header.append(data)
    player = try? AVAudioPlayer(data: header)
    super.init()
    player?.delegate = self
  }
  func play() { player?.play() }
}

final class HapticFeedback {
  static let shared = HapticFeedback()
  private let light = UIImpactFeedbackGenerator(style: .light)
  private let medium = UIImpactFeedbackGenerator(style: .medium)
  private let heavy = UIImpactFeedbackGenerator(style: .heavy)
  private let success = UINotificationFeedbackGenerator()
  private init() {}
  func prepare() {
    light.prepare()
    medium.prepare()
    heavy.prepare()
    success.prepare()
  }
  func rotate() {
    guard SettingsStore.shared.hapticsEnabled else { return }
    light.impactOccurred()
  }
  func bounce() {
    guard SettingsStore.shared.hapticsEnabled else { return }
    medium.impactOccurred()
  }
  func lock() {
    guard SettingsStore.shared.hapticsEnabled else { return }
    success.notificationOccurred(.success)
  }
  func fail() {
    guard SettingsStore.shared.hapticsEnabled else { return }
    heavy.impactOccurred()
  }
}

final class SettingsStore {
  static let shared = SettingsStore()
  private let defaults = UserDefaults.standard
  private init() {}
  var soundEnabled: Bool {
    get { defaults.object(forKey: "meteor.sound") as? Bool ?? true }
    set { defaults.set(newValue, forKey: "meteor.sound") }
  }
  var hapticsEnabled: Bool {
    get { defaults.object(forKey: "meteor.haptics") as? Bool ?? true }
    set { defaults.set(newValue, forKey: "meteor.haptics") }
  }
  var showTutorial: Bool {
    get { defaults.object(forKey: "meteor.tutorial") as? Bool ?? true }
    set { defaults.set(newValue, forKey: "meteor.tutorial") }
  }
  var reducedMotion: Bool {
    get { defaults.object(forKey: "meteor.motion") as? Bool ?? false }
    set { defaults.set(newValue, forKey: "meteor.motion") }
  }
  var playerName: String {
    get { defaults.string(forKey: "meteor.player") ?? "ORBITER" }
    set { defaults.set(newValue, forKey: "meteor.player") }
  }
  func reset() {
    ["meteor.sound", "meteor.haptics", "meteor.tutorial", "meteor.motion", "meteor.player"].forEach
    { defaults.removeObject(forKey: $0) }
  }
}

enum AchievementID: String, CaseIterable {
  case firstImpact
  case threeStars
  case cleanOrbit
  case fiveInARow
  case gravityStudent
  case bounceMaster
  case tunnelRunner
  case worldOne
  case worldTwo
  case meteorMaster
  var title: String {
    switch self {
    case .firstImpact: return "FIRST IMPACT"
    case .threeStars: return "PERFECT ORBIT"
    case .cleanOrbit: return "CLEAN ORBIT"
    case .fiveInARow: return "FIVE IN A ROW"
    case .gravityStudent: return "GRAVITY STUDENT"
    case .bounceMaster: return "BOUNCE MASTER"
    case .tunnelRunner: return "TUNNEL RUNNER"
    case .worldOne: return "FIRST WORLD"
    case .worldTwo: return "VALLEY WALKER"
    case .meteorMaster: return "METEOR MASTER"
    }
  }
  var detail: String {
    switch self {
    case .firstImpact: return "Land your first Mahjong tile"
    case .threeStars: return "Earn three stars on a level"
    case .cleanOrbit: return "Complete a level without a failure"
    case .fiveInARow: return "Complete five levels in a row"
    case .gravityStudent: return "Use five planet rotations"
    case .bounceMaster: return "Trigger a bumper bounce"
    case .tunnelRunner: return "Clear a tunnel level"
    case .worldOne: return "Clear the First Impact world"
    case .worldTwo: return "Reach the Valley Signal world"
    case .meteorMaster: return "Reach 120 stars"
    }
  }
}

final class AchievementStore {
  static let shared = AchievementStore()
  private let defaults = UserDefaults.standard
  private let key = "meteor.achievements"
  private init() {}
  private var raw: [String] { defaults.stringArray(forKey: key) ?? [] }
  func has(_ id: AchievementID) -> Bool { raw.contains(id.rawValue) }
  @discardableResult func unlock(_ id: AchievementID) -> Bool {
    guard !has(id) else { return false }
    var values = raw
    values.append(id.rawValue)
    defaults.set(values, forKey: key)
    Soundscape.shared.play(.achievement)
    HapticFeedback.shared.lock()
    return true
  }
  var count: Int { raw.count }
  func all() -> [(AchievementID, Bool)] { AchievementID.allCases.map { ($0, has($0)) } }
}

struct LevelAttempt {
  let level: Int
  let rotations: Int
  let elapsed: TimeInterval
  let rating: Int
  let failed: Bool
  let bumperUsed: Bool
}

final class SessionStore {
  static let shared = SessionStore()
  private let defaults = UserDefaults.standard
  private let key = "meteor.attempts"
  private init() {}
  private var values: [[String: Any]] { defaults.array(forKey: key) as? [[String: Any]] ?? [] }
  func record(_ attempt: LevelAttempt) {
    var entries = values
    entries.append([
      "level": attempt.level, "rotations": attempt.rotations, "elapsed": attempt.elapsed,
      "rating": attempt.rating, "failed": attempt.failed, "bumper": attempt.bumperUsed,
      "date": Date().timeIntervalSince1970,
    ])
    defaults.set(Array(entries.suffix(250)), forKey: key)
  }
  func bestTime(for level: Int) -> TimeInterval? {
    values.filter { ($0["level"] as? Int) == level && ($0["failed"] as? Bool) == false }.compactMap
    { $0["elapsed"] as? TimeInterval }.min()
  }
  func bestRotations(for level: Int) -> Int? {
    values.filter { ($0["level"] as? Int) == level && ($0["failed"] as? Bool) == false }.compactMap
    { $0["rotations"] as? Int }.min()
  }
  func totalAttempts() -> Int { values.count }
}

struct DailyChallenge {
  let dayKey: String
  let title: String
  let detail: String
  let requiredStars: Int
  let reward: Int
}

final class DailyChallengeStore {
  static let shared = DailyChallengeStore()
  private let defaults = UserDefaults.standard
  private init() {}
  var challenge: DailyChallenge {
    let calendar = Calendar.current
    let components = calendar.dateComponents([.year, .month, .day], from: Date())
    let key = "\(components.year ?? 0)-\(components.month ?? 0)-\(components.day ?? 0)"
    let seed = abs(key.hashValue)
    let choices = [
      ("SLOW BURN", "Finish any meteor with three or fewer turns.", 3),
      ("DOUBLE IMPACT", "Land two tiles in one attempt.", 4),
      ("PATIENT PILOT", "Finish a meteor without using a bumper.", 3),
      ("STORM WATCH", "Clear a level from the Gravity Storm world.", 5),
      ("PERFECT ARC", "Earn three stars on any unlocked meteor.", 3),
    ]
    let selected = choices[seed % choices.count]
    return DailyChallenge(
      dayKey: key, title: selected.0, detail: selected.1, requiredStars: selected.2,
      reward: 25 + seed % 76)
  }
  var isClaimed: Bool { defaults.string(forKey: "meteor.daily.claimed") == challenge.dayKey }
  func claim() { defaults.set(challenge.dayKey, forKey: "meteor.daily.claimed") }
}

enum TutorialStep: Int, CaseIterable {
  case welcome
  case watch
  case rotate
  case target
  case finish
  var title: String {
    switch self {
    case .welcome: return "WELCOME TO ORBIT"
    case .watch: return "WATCH THE SKY"
    case .rotate: return "ROTATE THE PLANET"
    case .target: return "FIND THE TARGET"
    case .finish: return "YOU ARE READY"
    }
  }
  var body: String {
    switch self {
    case .welcome: return "Mahjong Meteor is a puzzle about gravity, timing and tiny worlds."
    case .watch: return "Tiles fall into the planet from above. You never drag a tile."
    case .rotate: return "Swipe left or right, or tap the orbit buttons, to change gravity."
    case .target: return "Guide the matching tile into its glowing target zone."
    case .finish: return "Every turn changes the whole world. Make each one count."
    }
  }
}

final class TutorialStore {
  static let shared = TutorialStore()
  private let defaults = UserDefaults.standard
  private init() {}
  var hasSeenTutorial: Bool { defaults.bool(forKey: "meteor.tutorial.seen") }
  func markSeen() { defaults.set(true, forKey: "meteor.tutorial.seen") }
  func reset() { defaults.removeObject(forKey: "meteor.tutorial.seen") }
}

struct OrbitColor {
  let name: String
  let color: UIColor
  let identifier: String
}

enum OrbitPalette {
  static let colors = [
    OrbitColor(name: "MINT", color: Theme.mint, identifier: "mint"),
    OrbitColor(name: "CORAL", color: Theme.coral, identifier: "coral"),
    OrbitColor(name: "GOLD", color: Theme.gold, identifier: "gold"),
    OrbitColor(
      name: "VIOLET", color: UIColor(red: 0.62, green: 0.46, blue: 0.98, alpha: 1),
      identifier: "violet"),
    OrbitColor(
      name: "ICE", color: UIColor(red: 0.48, green: 0.82, blue: 1, alpha: 1), identifier: "ice"),
  ]
}

final class DebugReporter {
  static let shared = DebugReporter()
  private init() {}
  func snapshot(level: Int, rotations: Int, landed: Int, total: Int) -> String {
    "LEVEL \(level + 1) | TURNS \(rotations) | LANDED \(landed)/\(total)"
  }
  func diagnostics() -> [String] {
    [
      "Sound: \(SettingsStore.shared.soundEnabled ? "ON" : "OFF")",
      "Haptics: \(SettingsStore.shared.hapticsEnabled ? "ON" : "OFF")",
      "Achievements: \(AchievementStore.shared.count)",
      "Attempts: \(SessionStore.shared.totalAttempts())",
      "Daily: \(DailyChallengeStore.shared.challenge.title)",
    ]
  }
}
