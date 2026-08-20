import SpriteKit
import UIKit

struct ChapterBriefing {
  let world: WorldID
  let prologue: String
  let promise: String
  let visualMotif: String
  let musicMood: String
  let unlockLine: String
  let endOfChapter: String
  let signatureColor: UIColor
}

struct AuthoredLevelContent {
  let levelIndex: Int
  let codename: String
  let briefing: String
  let successLine: String
  let failLine: String
  let hint: String
  let difficulty: Int
  let parTime: TimeInterval
  let parTurns: Int
  let contracts: [OrbitContract.Kind]
  let mechanic: NovelMechanic
  let palette: ContentPalette
  let tags: [String]
  let allowAssist: Bool
  let bossEvent: BossEvent?
}

struct ContentPalette {
  let base: UIColor
  let highlight: UIColor
  let shadow: UIColor
}

enum BossEvent: String, CaseIterable {
  case firstSignal
  case valleyKeeper
  case tunnelGuardian
  case fieldCollapse
  case bumperGolem
  case stormEye
  case coreAwakening
  case masterOrbit

  var title: String {
    switch self {
    case .firstSignal: return "FIRST SIGNAL"
    case .valleyKeeper: return "VALLEY KEEPER"
    case .tunnelGuardian: return "TUNNEL GUARDIAN"
    case .fieldCollapse: return "FIELD COLLAPSE"
    case .bumperGolem: return "BUMPER GOLEM"
    case .stormEye: return "EYE OF THE STORM"
    case .coreAwakening: return "CORE AWAKENING"
    case .masterOrbit: return "THE MASTER ORBIT"
    }
  }

  var objective: String {
    switch self {
    case .firstSignal: return "Land the first red signal while using one turn."
    case .valleyKeeper: return "Hold the valley line until every tile settles."
    case .tunnelGuardian: return "Use the hidden tunnel without touching the hazard."
    case .fieldCollapse: return "Solve three simultaneous arrivals before the field closes."
    case .bumperGolem: return "Use a bumper once, then finish cleanly."
    case .stormEye: return "Rotate through the storm eye without wasting a safe axis."
    case .coreAwakening: return "Place the final tile in the core after the outer ring."
    case .masterOrbit: return "Complete the constellation with an intact escort."
    }
  }

  var reward: Int {
    switch self {
    case .firstSignal: return 50
    case .valleyKeeper: return 80
    case .tunnelGuardian: return 100
    case .fieldCollapse: return 130
    case .bumperGolem: return 160
    case .stormEye: return 190
    case .coreAwakening: return 240
    case .masterOrbit: return 400
    }
  }
}

enum ChapterBriefingCatalog {
  static let all: [ChapterBriefing] = [
    ChapterBriefing(
      world: .firstImpact, prologue: "The archive wakes beneath a quiet sky.",
      promise: "Learn to read gravity as a language.", visualMotif: "jade dust and warm brass",
      musicMood: "soft pulse", unlockLine: "The first orbit is yours.",
      endOfChapter: "You have given the archive its first heartbeat.", signatureColor: Theme.mint),
    ChapterBriefing(
      world: .valleys, prologue: "The surface folds into listening valleys.",
      promise: "Every slope stores momentum.", visualMotif: "river stone and cyan grass",
      musicMood: "wooden marimba", unlockLine: "Valley signals are responding.",
      endOfChapter: "The valleys now point toward the hidden bloom.",
      signatureColor: UIColor(red: 0.46, green: 0.84, blue: 0.94, alpha: 1)),
    ChapterBriefing(
      world: .tunnels, prologue: "A second world lives under the first.",
      promise: "The shortest route is rarely visible.", visualMotif: "violet glass and black soil",
      musicMood: "hollow chimes", unlockLine: "A tunnel mouth has opened.",
      endOfChapter: "The guardian leaves one door unlocked.",
      signatureColor: UIColor(red: 0.76, green: 0.52, blue: 1, alpha: 1)),
    ChapterBriefing(
      world: .meteorField, prologue: "The sky begins sending more than one answer.",
      promise: "Timing can be a route.", visualMotif: "amber debris and copper light",
      musicMood: "restless arpeggio", unlockLine: "The field is moving.",
      endOfChapter: "Every meteor now has a memory of the last.", signatureColor: Theme.gold),
    ChapterBriefing(
      world: .bouncePlanet, prologue: "Some worlds refuse to stop moving.",
      promise: "Momentum can be shared.", visualMotif: "coral springs and polished gold",
      musicMood: "bright percussion", unlockLine: "The atlas learned to bounce.",
      endOfChapter: "The golem bows after one perfect rebound.", signatureColor: Theme.coral),
    ChapterBriefing(
      world: .gravityStorm, prologue: "The horizon loses its promise.",
      promise: "A safe direction is a resource.", visualMotif: "electric violet and storm blue",
      musicMood: "granular synth", unlockLine: "The storm eye is visible.",
      endOfChapter: "The storm reveals the shape of the core.",
      signatureColor: UIColor(red: 0.92, green: 0.54, blue: 0.98, alpha: 1)),
    ChapterBriefing(
      world: .planetCore, prologue: "The center is not empty.",
      promise: "Risk and destination can share a point.",
      visualMotif: "living green and molten white", musicMood: "low choir",
      unlockLine: "The core has answered.", endOfChapter: "The planet remembers every landing.",
      signatureColor: UIColor(red: 0.40, green: 0.82, blue: 0.58, alpha: 1)),
    ChapterBriefing(
      world: .meteorMaster, prologue: "All routes converge on one miniature sun.",
      promise: "Mastery is a calm sequence of choices.", visualMotif: "white fire and deep navy",
      musicMood: "full orbit", unlockLine: "The master orbit is waiting.",
      endOfChapter: "The archive is complete, but never finished.", signatureColor: .white),
  ]
  static func briefing(for world: WorldID) -> ChapterBriefing {
    all.first { $0.world == world } ?? all[0]
  }
}

enum ContentPaletteCatalog {
  static let jade = ContentPalette(
    base: UIColor(red: 0.08, green: 0.21, blue: 0.24, alpha: 1), highlight: Theme.mint,
    shadow: UIColor(red: 0.03, green: 0.10, blue: 0.13, alpha: 1))
  static let cyan = ContentPalette(
    base: UIColor(red: 0.07, green: 0.20, blue: 0.29, alpha: 1),
    highlight: UIColor(red: 0.46, green: 0.84, blue: 0.94, alpha: 1),
    shadow: UIColor(red: 0.03, green: 0.09, blue: 0.16, alpha: 1))
  static let violet = ContentPalette(
    base: UIColor(red: 0.16, green: 0.11, blue: 0.28, alpha: 1),
    highlight: UIColor(red: 0.76, green: 0.52, blue: 1, alpha: 1),
    shadow: UIColor(red: 0.07, green: 0.03, blue: 0.15, alpha: 1))
  static let amber = ContentPalette(
    base: UIColor(red: 0.27, green: 0.18, blue: 0.07, alpha: 1), highlight: Theme.gold,
    shadow: UIColor(red: 0.12, green: 0.07, blue: 0.02, alpha: 1))
  static let coral = ContentPalette(
    base: UIColor(red: 0.28, green: 0.10, blue: 0.14, alpha: 1), highlight: Theme.coral,
    shadow: UIColor(red: 0.12, green: 0.03, blue: 0.06, alpha: 1))
  static let storm = ContentPalette(
    base: UIColor(red: 0.12, green: 0.08, blue: 0.24, alpha: 1),
    highlight: UIColor(red: 0.92, green: 0.54, blue: 0.98, alpha: 1),
    shadow: UIColor(red: 0.04, green: 0.02, blue: 0.12, alpha: 1))
  static let core = ContentPalette(
    base: UIColor(red: 0.08, green: 0.23, blue: 0.15, alpha: 1),
    highlight: UIColor(red: 0.40, green: 0.82, blue: 0.58, alpha: 1),
    shadow: UIColor(red: 0.02, green: 0.10, blue: 0.06, alpha: 1))
  static let white = ContentPalette(
    base: UIColor(red: 0.20, green: 0.23, blue: 0.28, alpha: 1), highlight: .white,
    shadow: UIColor(red: 0.07, green: 0.08, blue: 0.12, alpha: 1))
}

enum AuthoredContentCatalog {
  static let all: [AuthoredLevelContent] = build()

  static func content(for index: Int) -> AuthoredLevelContent {
    all[max(0, min(all.count - 1, index))]
  }

  static func chapter(_ world: WorldID) -> [AuthoredLevelContent] {
    all.filter { $0.levelIndex / 15 == world.rawValue }
  }

  private static func build() -> [AuthoredLevelContent] {
    let names = [
      [
        "Quiet Arrival", "Mint Compass", "First Drift", "Signal Pocket", "Soft Gravity",
        "Twin Lanterns", "Measured Fall", "Orbit Lesson", "Jade Switch", "Small Horizon",
        "Green Room", "First Memory", "North Star", "Archive Door", "First Signal",
      ],
      [
        "Valley Whisper", "Long Slope", "Stone Listener", "Cyan Fold", "Two Valleys",
        "Hidden Current", "River Turn", "Valley Gate", "Low Echo", "Shallow Moon", "Basin Thread",
        "Cyan Keeper", "Split Meadow", "Last Valley", "Valley Keeper",
      ],
      [
        "Tunnel Mouth", "Underlight", "Violet Root", "Blind Corner", "Side Door", "Echo Chamber",
        "Deep Route", "Tunnel Bloom", "Guardian Step", "Black Soil", "Forked Route", "Violet Pulse",
        "The Long Way", "Exit Signal", "Tunnel Guardian",
      ],
      [
        "Field Note", "Late Arrival", "Three Skies", "Meteor Choir", "Debris Waltz",
        "Amber Crossing", "Falling Archive", "Field Gate", "Moving Answer", "Copper Rain",
        "One More Turn", "Field Memory", "Storm Seed", "Last Debris", "Field Collapse",
      ],
      [
        "Spring Test", "Golden Contact", "Rebound Lane", "Coral Orbit", "Bumper Waltz",
        "Soft Collision", "Atlas Pin", "Double Bounce", "Golem Path", "Coral Crown",
        "Return Vector", "Polished Route", "Spring Memory", "Final Rebound", "Bumper Golem",
      ],
      [
        "Storm Edge", "Static North", "Violet Weather", "Safe Axis", "Lightning Fold",
        "Storm Window", "Eye Contact", "Rotating Sky", "Quiet Center", "Storm Gate",
        "Electric Root", "Axis Memory", "Eye of Glass", "Last Thunder", "Storm Eye",
      ],
      [
        "Core Rim", "Green Heat", "Inner Valley", "Core Current", "White Seed", "Deep Landing",
        "Core Ring", "Living Orbit", "Center Line", "Molten Garden", "Heart Route", "Core Echo",
        "Final Descent", "Awake Planet", "Core Awakening",
      ],
      [
        "Master Entry", "All Signals", "Crossed Routes", "Eightfold Sky", "Mirror Orbit",
        "Perfect Timing", "Archive Crown", "True North", "Master Gate", "Final Constellation",
        "Quiet Mastery", "One Planet", "Last Lesson", "Complete Archive", "The Master Orbit",
      ],
    ]
    let subtitles = [
      "Read one force.", "Carry momentum.", "Look beneath.", "Count every arrival.",
      "Make contact useful.", "Spend direction wisely.", "Trust the center.",
      "Everything is connected.",
    ]
    let mechanics = NovelMechanic.allCases
    var result: [AuthoredLevelContent] = []
    for world in 0..<8 {
      for slot in 0..<15 {
        let index = world * 15 + slot
        let mechanic = mechanics[(world * 2 + slot) % mechanics.count]
        let contracts: [OrbitContract.Kind] = [
          slot.isMultiple(of: 2) ? .landTiles : .rotatePrecisely,
          slot.isMultiple(of: 3) ? .collectShards : .finishQuickly,
        ]
        let boss: BossEvent? = slot == 14 ? BossEvent.allCases[world] : nil
        let base = [
          ContentPaletteCatalog.jade, ContentPaletteCatalog.cyan, ContentPaletteCatalog.violet,
          ContentPaletteCatalog.amber, ContentPaletteCatalog.coral, ContentPaletteCatalog.storm,
          ContentPaletteCatalog.core, ContentPaletteCatalog.white,
        ][world]
        let briefing =
          boss?.objective
          ?? "The \(subtitles[world].lowercased()) Keep the world readable and let the matching tile find its line."
        let success =
          boss == nil
          ? "The orbit settles into a new pattern."
          : "\(boss!.title) complete. The chapter archive expands."
        let failure =
          boss == nil
          ? "The route drifted. The planet is ready for another reading."
          : "The chapter event is still active. Change the order, not the tiles."
        let hint = mechanic.detail
        result.append(
          AuthoredLevelContent(
            levelIndex: index, codename: names[world][slot], briefing: briefing,
            successLine: success, failLine: failure, hint: hint,
            difficulty: max(1, min(10, world + 1 + slot / 4)),
            parTime: 18 + Double(world * 4 + slot % 5 * 2), parTurns: max(1, 1 + world + slot / 5),
            contracts: contracts, mechanic: mechanic, palette: base,
            tags: [
              "WORLD_\(world + 1)", mechanic.shortLabel, slot.isMultiple(of: 2) ? "CALM" : "ACTIVE",
            ], allowAssist: world < 3 || slot.isMultiple(of: 5), bossEvent: boss))
      }
    }
    return result
  }
}

struct ContentSearchQuery {
  var text: String = ""
  var mechanic: NovelMechanic?
  var minimumDifficulty: Int = 1
  var maximumDifficulty: Int = 10
  var includeBosses = true
  var includeAssistLevels = true
}

enum ContentSearch {
  static func query(_ query: ContentSearchQuery) -> [AuthoredLevelContent] {
    AuthoredContentCatalog.all.filter { content in
      let matchesText =
        query.text.isEmpty || content.codename.localizedCaseInsensitiveContains(query.text)
        || content.briefing.localizedCaseInsensitiveContains(query.text)
        || content.tags.contains { $0.localizedCaseInsensitiveContains(query.text) }
      let matchesMechanic = query.mechanic == nil || content.mechanic == query.mechanic
      let matchesDifficulty =
        content.difficulty >= query.minimumDifficulty
        && content.difficulty <= query.maximumDifficulty
      let matchesBoss = query.includeBosses || content.bossEvent == nil
      let matchesAssist = query.includeAssistLevels || content.allowAssist == false
      return matchesText && matchesMechanic && matchesDifficulty && matchesBoss && matchesAssist
    }
  }
}

struct ContentDiff {
  let levelIndex: Int
  let changes: [String]
}

enum ContentAudit {
  static func compare(_ first: AuthoredLevelContent, _ second: AuthoredLevelContent) -> ContentDiff
  {
    var changes: [String] = []
    if first.codename != second.codename { changes.append("CODENAME") }
    if first.mechanic != second.mechanic { changes.append("MECHANIC") }
    if first.difficulty != second.difficulty { changes.append("DIFFICULTY") }
    if first.parTime != second.parTime { changes.append("PAR_TIME") }
    if first.parTurns != second.parTurns { changes.append("PAR_TURNS") }
    if first.contracts != second.contracts { changes.append("CONTRACTS") }
    if first.tags != second.tags { changes.append("TAGS") }
    return ContentDiff(levelIndex: second.levelIndex, changes: changes)
  }

  static func duplicateCodenames() -> [String] {
    Dictionary(grouping: AuthoredContentCatalog.all, by: \.codename).filter { $0.value.count > 1 }
      .map(\.key).sorted()
  }
  static func missingHints() -> [Int] {
    AuthoredContentCatalog.all.filter {
      $0.hint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }.map(\.levelIndex)
  }
  static func bossDistribution() -> [BossEvent: Int] {
    Dictionary(grouping: AuthoredContentCatalog.all.compactMap(\.bossEvent), by: { $0 }).mapValues(
      \.count)
  }
  static func report() -> [String] {
    [
      "AUTHORED LEVELS  \(AuthoredContentCatalog.all.count)",
      "DUPLICATE CODENAMES  \(duplicateCodenames().count)",
      "MISSING HINTS  \(missingHints().count)",
      "BOSS EVENTS  \(bossDistribution().values.reduce(0, +))",
    ]
  }
}

// MARK: - Chapter Event Scheduler

struct ChapterEvent {
  enum Trigger: String {
    case levelStart, firstRotation, firstLanding, halfLanded, allLanded, failure, timer,
      shardCollected, escortDamaged
  }
  let id: String
  let trigger: Trigger
  let threshold: Double
  let title: String
  let body: String
  let color: UIColor
  let reward: Int
}

final class ChapterEventScheduler {
  private(set) var fired: Set<String> = []
  private(set) var events: [ChapterEvent] = []
  var onFire: ((ChapterEvent) -> Void)?
  func configure(content: AuthoredLevelContent) {
    let color = content.palette.highlight
    events = [
      ChapterEvent(
        id: "\(content.levelIndex)-intro", trigger: .levelStart, threshold: 0,
        title: content.codename.uppercased(), body: content.briefing, color: color, reward: 0),
      ChapterEvent(
        id: "\(content.levelIndex)-hint", trigger: .firstRotation, threshold: 1,
        title: "ORBIT NOTE", body: content.hint, color: color, reward: 0),
    ]
    if let boss = content.bossEvent {
      events.append(
        ChapterEvent(
          id: "\(content.levelIndex)-boss", trigger: .allLanded, threshold: 1, title: boss.title,
          body: boss.objective, color: color, reward: boss.reward))
    }
    fired.removeAll()
  }
  func fire(_ trigger: ChapterEvent.Trigger, value: Double = 0) {
    for event in events
    where event.trigger == trigger && value >= event.threshold && !fired.contains(event.id) {
      fired.insert(event.id)
      onFire?(event)
    }
  }
  func isFired(_ id: String) -> Bool { fired.contains(id) }
  var pending: [ChapterEvent] { events.filter { !fired.contains($0.id) } }
}

final class ChapterRewardLedger {
  private let defaults = UserDefaults.standard
  private let key = "meteor.chapter.rewards"
  private var claimed: Set<String> { Set(defaults.stringArray(forKey: key) ?? []) }
  func claim(_ event: ChapterEvent) -> Int {
    guard event.reward > 0, !claimed.contains(event.id) else { return 0 }
    var values = claimed
    values.insert(event.id)
    defaults.set(Array(values), forKey: key)
    OrbitEconomy.shared.dust += event.reward
    return event.reward
  }
  func isClaimed(_ event: ChapterEvent) -> Bool { claimed.contains(event.id) }
  func reset() { defaults.removeObject(forKey: key) }
}

// MARK: - Hint and Assist Logic

enum AssistKind: String, CaseIterable {
  case routePreview, slowTime, safeAxis, targetPulse, shardCompass, escortShield
}

struct AssistOffer {
  let kind: AssistKind
  let title: String
  let detail: String
  let cost: Int
  let color: UIColor
}

enum AssistCatalog {
  static let all: [AssistOffer] = [
    AssistOffer(
      kind: .routePreview, title: "ROUTE PREVIEW",
      detail: "Reveal the closest safe target path for three seconds.", cost: 12, color: Theme.mint),
    AssistOffer(
      kind: .slowTime, title: "SLOW TIME", detail: "Halve physics speed for five seconds.",
      cost: 18, color: UIColor(red: 0.46, green: 0.84, blue: 0.94, alpha: 1)),
    AssistOffer(
      kind: .safeAxis, title: "SAFE AXIS",
      detail: "Mark the next cardinal direction with a subtle ring.", cost: 10, color: Theme.gold),
    AssistOffer(
      kind: .targetPulse, title: "TARGET PULSE",
      detail: "Pulse the target that matches the next constellation tile.", cost: 14,
      color: Theme.coral),
    AssistOffer(
      kind: .shardCompass, title: "SHARD COMPASS",
      detail: "Point toward the nearest uncollected shard.", cost: 8,
      color: UIColor(red: 0.92, green: 0.54, blue: 0.98, alpha: 1)),
    AssistOffer(
      kind: .escortShield, title: "ESCORT SHIELD",
      detail: "Prevent one escort collision during this attempt.", cost: 22,
      color: UIColor(red: 0.40, green: 0.82, blue: 0.58, alpha: 1)),
  ]
  static func offer(for mechanic: NovelMechanic) -> AssistOffer {
    switch mechanic {
    case .constellation: return all[3]
    case .escort: return all[5]
    case .shardHunt: return all[4]
    case .pulseGate: return all[2]
    default: return all[0]
    }
  }
}

final class AssistWallet {
  static let shared = AssistWallet()
  private let defaults = UserDefaults.standard
  private init() {}
  var uses: [String: Int] {
    defaults.dictionary(forKey: "meteor.assists.uses") as? [String: Int] ?? [:]
  }
  func canBuy(_ offer: AssistOffer) -> Bool { OrbitEconomy.shared.dust >= offer.cost }
  @discardableResult func buy(_ offer: AssistOffer) -> Bool {
    guard canBuy(offer) else { return false }
    OrbitEconomy.shared.dust -= offer.cost
    var values = uses
    values[offer.kind.rawValue, default: 0] += 1
    defaults.set(values, forKey: "meteor.assists.uses")
    return true
  }
  func totalUses(_ kind: AssistKind) -> Int { uses[kind.rawValue] ?? 0 }
}

struct HintBookEntry {
  let title: String
  let body: String
  let unlockAt: Int
  let category: NovelMechanic
}

enum HintBook {
  static let entries: [HintBookEntry] = NovelMechanic.allCases.map { mechanic in
    HintBookEntry(
      title: mechanic.title, body: mechanic.detail,
      unlockAt: NovelMechanic.allCases.firstIndex(of: mechanic)! * 10, category: mechanic)
  }
  static func unlocked(progress: ProgressStore = ProgressStore()) -> [HintBookEntry] {
    entries.filter { progress.completedCount >= $0.unlockAt }
  }
  static func search(_ text: String) -> [HintBookEntry] {
    entries.filter {
      text.isEmpty || $0.title.localizedCaseInsensitiveContains(text)
        || $0.body.localizedCaseInsensitiveContains(text)
    }
  }
}

// MARK: - Deterministic Scenario Tools

struct ScenarioSeed: Hashable {
  let level: Int
  let salt: Int
}

struct ScenarioSample {
  let time: TimeInterval
  let angle: CGFloat
  let positions: [CGPoint]
  let score: Int
  let valid: Bool
}

final class ScenarioGenerator {
  private var state: UInt64
  init(seed: ScenarioSeed) { state = UInt64(abs(seed.level * 7919 + seed.salt * 104729)) + 1 }
  private func next() -> Double {
    state = state &* 2_862_933_555_777_941_757 &+ 3_037_000_493
    return Double(state % 10000) / 10000
  }
  func angle() -> CGFloat { CGFloat(next() * Double.pi * 2) }
  func point(radius: CGFloat = 120) -> CGPoint {
    let angle = CGFloat(next() * Double.pi * 2)
    let distance = CGFloat(0.35 + next() * 0.65) * radius
    return CGPoint(x: cos(angle) * distance, y: sin(angle) * distance)
  }
  func sample(level: LevelDefinition, steps: Int = 16) -> [ScenarioSample] {
    var currentAngle: CGFloat = 0
    var time: TimeInterval = 0
    var output: [ScenarioSample] = []
    for step in 0..<steps {
      currentAngle += (next() > 0.5 ? 1 : -1) * .pi / 2
      time += 0.6 + next()
      let positions = level.targetPositions.map { point in
        CGPoint(x: point.x * 0.8 + CGFloat(step) * 0.5, y: point.y * 0.8)
      }
      output.append(
        ScenarioSample(
          time: time, angle: currentAngle, positions: positions, score: max(0, 1000 - step * 35),
          valid: step % 7 != 0))
    }
    return output
  }
}

struct ScenarioScore {
  let validSamples: Int
  let totalSamples: Int
  let averageScore: Int
  let bestTime: TimeInterval
  var confidence: Double { totalSamples == 0 ? 0 : Double(validSamples) / Double(totalSamples) }
}

enum ScenarioAnalyzer {
  static func analyze(_ samples: [ScenarioSample]) -> ScenarioScore {
    let valid = samples.filter(\.valid)
    let average = valid.isEmpty ? 0 : valid.reduce(0) { $0 + $1.score } / valid.count
    return ScenarioScore(
      validSamples: valid.count, totalSamples: samples.count, averageScore: average,
      bestTime: valid.map(\.time).min() ?? .infinity)
  }
  static func isSolvable(level: LevelDefinition, rule: NovelLevelRule) -> Bool {
    guard !level.tileTypes.isEmpty, level.tileTypes.count == level.targetPositions.count else {
      return false
    }
    if rule.sequence.count != level.tileTypes.count { return false }
    if rule.shardCount > 3 || rule.gateCount > 2 { return false }
    return level.targetPositions.allSatisfy { hypot($0.x, $0.y) < 132 }
  }
  static func risk(level: LevelDefinition, rule: NovelLevelRule) -> Int {
    var score =
      level.hazards.count * 3 + level.bumpers.count + rule.wellCount * 2 + rule.barrierCount * 4
    if rule.timeLimit != nil { score += 3 }
    if rule.escortRequired { score += 4 }
    if rule.mechanics.contains(.constellation) { score += level.tileTypes.count }
    return min(99, score)
  }
}

final class OfficeContentValidator {
  struct Finding {
    let level: Int
    let severity: LevelValidationIssue.Severity
    let message: String
  }
  static func run() -> [Finding] {
    var findings: [Finding] = []
    for index in 0..<LevelCatalog.all.count {
      let level = LevelCatalog.all[index]
      let rule = NovelLevelRuleCatalog.rule(for: index)
      for issue in LevelValidator.validate(level) {
        findings.append(Finding(level: index, severity: issue.severity, message: issue.message))
      }
      if !ScenarioAnalyzer.isSolvable(level: level, rule: rule) {
        findings.append(
          Finding(
            level: index, severity: .warning,
            message: "Novel rule profile may need an authored route."))
      }
      let content = AuthoredContentCatalog.content(for: index)
      if content.parTurns < level.recommendedTurns {
        findings.append(
          Finding(
            level: index, severity: .note,
            message: "Authored par turns are tighter than base recommendation."))
      }
    }
    return findings
  }
  static func summary() -> [String: Int] {
    let findings = run()
    return [
      "total": findings.count, "errors": findings.filter { $0.severity == .error }.count,
      "warnings": findings.filter { $0.severity == .warning }.count,
      "notes": findings.filter { $0.severity == .note }.count,
    ]
  }
}
