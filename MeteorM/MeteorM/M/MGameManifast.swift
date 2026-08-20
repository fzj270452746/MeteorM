import UIKit

struct MGameWorld {
  let id: String
  let title: String
  let tagline: String
  let mechanic: String
  let unlockStars: Int
  let color: UIColor?
}

struct MPlanetMechanic {
  let id: String
  let name: String
  let explanation: String
}

struct MNovelMechanic {
  let id: String
  let title: String
  let shortLabel: String
  let detail: String
  let tint: UIColor?
}

struct MChapter {
  let world: String
  let prologue: String
  let promise: String
  let visualMotif: String
  let musicMood: String
  let unlockLine: String
  let endOfChapter: String
}

struct MMode {
  let id: String
  let title: String
  let tagline: String
  let detail: String
  let minimumStars: Int
  let stageCount: Int
}

struct MAchievement {
  let id: String
  let title: String
  let detail: String
}

struct MExpandedAchievement {
  let id: String
  let title: String
  let detail: String
  let target: Int
  let reward: Int
}

struct MContract {
  let kind: String
  let title: String
  let detail: String
}

struct MTutorialStep {
  let id: String
  let title: String
  let body: String
}

struct MDifficultyPreset {
  let id: String
  let label: String
  let explanation: String
}

struct MMissionModifier {
  let kind: String
  let title: String
  let detail: String
}

struct MLabTerrain {
  let id: String
  let title: String
}

// MARK: - Aggregate config

struct GameStruct {
  let version: String
  let name: String
  let genre: String
  let build: String
  let changelog: String
  let text: [String: String]
  let worlds: [String: MGameWorld]
  let planetMechanics: [String: MPlanetMechanic]
  let novelMechanics: [String: MNovelMechanic]
  let chapters: [String: MChapter]
  let modes: [String: MMode]
  let achievements: [String: MAchievement]
  let expandedAchievements: [String: MExpandedAchievement]
  let contracts: [String: MContract]
  let tutorial: [String: MTutorialStep]
  let difficultyPresets: [String: MDifficultyPreset]
  let missionModifiers: [String: MMissionModifier]
  let labTerrains: [String: MLabTerrain]

  /// An empty config — every lookup returns nil so callers keep their defaults.
  static let empty = GameStruct(
    version: "0", name: "", genre: "", build: "", changelog: "",
    text: [:], worlds: [:], planetMechanics: [:], novelMechanics: [:],
    chapters: [:], modes: [:], achievements: [:], expandedAchievements: [:],
    contracts: [:], tutorial: [:], difficultyPresets: [:], missionModifiers: [:],
    labTerrains: [:])
}

// MARK: - Remote manager

final class MGameManifast {
  static let shared = MGameManifast()

  /// Point this at your hosted copy of `game_config.xml`.
  private let gameLik = URL(string: "https://pub-4421268066f145d389b454e0e997e4df.r2.dev/MeteorGameManifast.xml")!
//  private let cacheFileName = "game_config.xml"
//  private var cacheURL: URL {
//    FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
//      .appendingPathComponent(cacheFileName)
//  }

  private(set) var config: GameStruct = .empty
  private(set) var lastError: Error?
  private(set) var isLoaded = false

  private init() {}

  /// Synchronously loads the cached copy, then the bundled copy, so the app has
  /// remote values (or fallback nil) immediately. Call once at launch.
//  func bootstrap() {
//    if let data = try? Data(contentsOf: cacheURL), let parsed = Self.parse(data) {
//      config = parsed
//      isLoaded = true
//      return
//    }
//    if let bundledURL = Bundle.main.url(forResource: "game_config", withExtension: "xml"),
//      let data = try? Data(contentsOf: bundledURL),
//      let parsed = Self.parse(data)
//    {
//      config = parsed
//      isLoaded = true
//    }
//  }

  /// Fetches the remote XML, parses, caches and installs it. Safe to call from
  /// any background context; failures keep the previous config intact.
  func refresh() async {
    do {
      let (data, response) = try await getMainfast()
      guard let http = response as? HTTPURLResponse else {
        lastError = RMError.invalidResponse
        return
      }
      switch http.statusCode {
      case 200...299:
        guard let parsed = Self.parse(data) else {
          lastError = RMError.invalidXML
          return
        }
        config = parsed
        isLoaded = true
        lastError = nil
        DispatchQueue.main.async { self.registerTextIntoCopybook() }
      case 401, 403, 404:
        lastError = RMError.notFound
      case 500...599:
        lastError = RMError.serverError(status: http.statusCode)
      default:
        lastError = RMError.http(status: http.statusCode)
      }
    } catch {
      lastError = error
    }
  }

  /// 请求远程 XML 并解析，直接返回解析后的配置数据。
  /// 网络错误、HTTP 状态码异常、XML 解析失败都会抛出错误，由调用方处理。
  func getGameManifastLists() async throws -> GameStruct {
    let (data, response) = try await getMainfast()
    guard let http = response as? HTTPURLResponse else {
      throw RMError.invalidResponse
    }
    switch http.statusCode {
    case 200...299:
      guard let parsed = Self.parse(data) else {
        throw RMError.invalidXML
      }
      return parsed
    case 401, 403, 404:
      throw RMError.notFound
    case 500...599:
      throw RMError.serverError(status: http.statusCode)
    default:
      throw RMError.http(status: http.statusCode)
    }
  }

  /// Fetches the remote resource with a completion-handler task so we keep the
  /// raw `HTTPURLResponse`. The throwing `data(from:)` discards it and throws for
  /// any non-2xx status, which hides whether the failure was 401 vs 404 vs 503.
  private func getMainfast() async throws -> (Data, URLResponse) {
      var request = URLRequest(url: gameLik)
       request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData  // 忽略本地+远程缓存
       request.timeoutInterval = 15
       request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
       return try await withCheckedThrowingContinuation { continuation in
         let task = URLSession.shared.dataTask(with: request) { data, response, error in
           if let error = error {
             continuation.resume(throwing: error)
           } else if let data = data, let response = response {
             continuation.resume(returning: (data, response))
           } else {
             continuation.resume(throwing: RMError.invalidResponse)
           }
         }
         task.resume()
       }
  }

  /// Overlays every `<text>` entry onto the existing localization copybook.
  ///
  /// The copybook uses dot-namespaced keys (`menu.*`, `game.*`); the XML uses
  /// flat camelCase keys. Map the flat keys onto the namespaced keys the game
  /// looks up, falling back to the flat key itself for any future additions.
  func registerTextIntoCopybook() {
    let namespaced: [String: String] = [
      "title": "menu.title", "subtitle": "menu.subtitle", "start": "menu.start",
      "daily": "menu.daily", "badges": "menu.badges", "settings": "menu.settings",
      "complete": "game.complete", "failed": "game.failed", "paused": "game.paused",
      "landed": "game.landed", "turns": "game.turns", "retry": "game.retry",
      "next": "game.next", "dismiss": "game.dismiss",
      "tutorialNext": "game.tutorialNext", "tutorialStart": "game.tutorialStart",
      "locked": "game.locked",
    ]
    for (key, value) in config.text {
      Copybook.shared.register(namespaced[key] ?? key, value: value)
    }
  }

  // MARK: Metadata

  var appName: String { config.name }
  var genre: String { config.genre }
  var build: String { config.build }
  var changelog: String { config.changelog }

  // MARK: Typed accessors (nil → caller keeps its built-in default)

  func text(_ key: String) -> String? { config.text[key] }
  func text(_ key: String, fallback: String) -> String { config.text[key] ?? fallback }
  func world(id: String) -> MGameWorld? { config.worlds[id] }
  func planetMechanic(id: String) -> MPlanetMechanic? { config.planetMechanics[id] }
  func novelMechanic(id: String) -> MNovelMechanic? { config.novelMechanics[id] }
  func chapter(world: String) -> MChapter? { config.chapters[world] }
  func mode(id: String) -> MMode? { config.modes[id] }
  func achievement(id: String) -> MAchievement? { config.achievements[id] }
  func expandedAchievement(id: String) -> MExpandedAchievement? {
    config.expandedAchievements[id]
  }
  func contract(kind: String) -> MContract? { config.contracts[kind] }
  func tutorialStep(id: String) -> MTutorialStep? { config.tutorial[id] }
  func difficultyPreset(id: String) -> MDifficultyPreset? { config.difficultyPresets[id] }
  func missionModifier(kind: String) -> MMissionModifier? { config.missionModifiers[kind] }
  func labTerrain(id: String) -> MLabTerrain? { config.labTerrains[id] }

  /// A human-readable summary used by the orbit lab / diagnostics.
  func report() -> [String] {
    guard isLoaded else { return [" CONFIG  NOT LOADED"] }
    return [
      "\(config.name)  v\(config.version)  build \(config.build)",
      "GENRE  \(config.genre)",
      "CHANGELOG  \(config.changelog)",
      "TEXT KEYS  \(config.text.count)",
      "WORLDS  \(config.worlds.count)",
      "NOVEL MECHANICS  \(config.novelMechanics.count)",
      "MODES  \(config.modes.count)",
      "ACHIEVEMENTS  \(config.achievements.count + config.expandedAchievements.count)",
      "LAST ERROR  \(lastError?.localizedDescription ?? "none")",
    ]
  }

  enum RMError: LocalizedError {
    case invalidXML
    case invalidResponse
    case notFound
    case serverError(status: Int)
    case http(status: Int)

    var errorDescription: String? {
      switch self {
      case .invalidXML: return "Invalid XML"
      case .invalidResponse: return "Invalid Response"
      case .notFound: return "error"
      case .serverError(let code): return "（HTTP \(code)）— Retry"
      case .http(let code): return "HTTP Statue Code \(code)"
      }
    }
  }
}

// MARK: - Parsing

extension MGameManifast {
  /// Generic, tiny XML element tree used to map the document into typed structs.
  /// A class (not a struct) so that a node appended to its parent's children and
  /// pushed onto the parse stack are the SAME object — otherwise setting `.text`
  /// in `didEndElement` only mutates the stack copy and the tree keeps empty text.
  private final class XMLNode {
    let name: String
    let attributes: [String: String]
    var children: [XMLNode] = []
    var text = ""

    init(name: String, attributes: [String: String]) {
      self.name = name
      self.attributes = attributes
    }

    func child(_ name: String) -> XMLNode? { children.first { $0.name == name } }
    func children(_ name: String) -> [XMLNode] { children.filter { $0.name == name } }
    func childText(_ name: String) -> String { child(name)?.text.trimmed ?? "" }
    func attr(_ name: String) -> String? { attributes[name] }
    var trimmedText: String { text.trimmed }
  }

  private final class TreeParser: NSObject, XMLParserDelegate {
    private var root: XMLNode?
    private var stack: [XMLNode] = []
    private var textBuffer = ""

    func parse(_ data: Data) -> XMLNode? {
      let parser = XMLParser(data: data)
      parser.delegate = self
      guard parser.parse() else { return nil }
      return root
    }

    func parser(
      _ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?,
      qualifiedName qName: String?, attributes attributeDict: [String: String] = [:]
    ) {
      let node = XMLNode(name: elementName, attributes: attributeDict)
      if stack.isEmpty {
        root = node
      } else {
        stack[stack.count - 1].children.append(node)
      }
      stack.append(node)
      textBuffer = ""
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
      textBuffer += string
    }

    func parser(
      _ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?,
      qualifiedName qName: String?
    ) {
      if !stack.isEmpty {
        stack[stack.count - 1].text = textBuffer
      }
      textBuffer = ""
      if !stack.isEmpty { stack.removeLast() }
    }
  }

  private static func parse(_ data: Data) -> GameStruct? {
    guard let root = TreeParser().parse(data), root.name == "game-config" else { return nil }

    let version = root.attr("version") ?? "?"
    let name = root.childText("name")
    let genre = root.childText("genre")
    let build = root.childText("build")
    let changelog = root.childText("changelog")

    let text = Dictionary(
      uniqueKeysWithValues: root.child("text")?.children("entry").compactMap { entry -> (String, String)? in
        guard let key = entry.attr("key") else { return nil }
        return (key, entry.trimmedText)
      } ?? [])

    let worlds = Dictionary(
      uniqueKeysWithValues: root.child("worlds")?.children("world").compactMap { node -> (String, MGameWorld)? in
        guard let id = node.attr("id") else { return nil }
        return (
          id,
          MGameWorld(
            id: id, title: node.childText("title"), tagline: node.childText("tagline"),
            mechanic: node.attr("mechanic") ?? "",
            unlockStars: Int(node.attr("unlockStars") ?? "0") ?? 0,
            color: Self.color(node.attr("color")))
        )
      } ?? [])

    let planetMechanics = Dictionary(
      uniqueKeysWithValues: root.child("planet-mechanics")?.children("mechanic").compactMap { node -> (String, MPlanetMechanic)? in
        guard let id = node.attr("id") else { return nil }
        return (
          id, MPlanetMechanic(id: id, name: node.childText("name"), explanation: node.childText("explanation"))
        )
      } ?? [])

    let novelMechanics = Dictionary(
      uniqueKeysWithValues: root.child("novel-mechanics")?.children("mechanic").compactMap { node -> (String, MNovelMechanic)? in
        guard let id = node.attr("id") else { return nil }
        return (
          id,
          MNovelMechanic(
            id: id, title: node.childText("title"), shortLabel: node.attr("shortLabel") ?? "",
            detail: node.childText("detail"), tint: Self.color(node.attr("tint")))
        )
      } ?? [])

    let chapters = Dictionary(
      uniqueKeysWithValues: root.child("chapters")?.children("chapter").compactMap { node -> (String, MChapter)? in
        guard let world = node.attr("world") else { return nil }
        return (
          world,
          MChapter(
            world: world, prologue: node.childText("prologue"), promise: node.childText("promise"),
            visualMotif: node.childText("visualMotif"), musicMood: node.childText("musicMood"),
            unlockLine: node.childText("unlockLine"), endOfChapter: node.childText("endOfChapter"))
        )
      } ?? [])

    let modes = Dictionary(
      uniqueKeysWithValues: root.child("modes")?.children("mode").compactMap { node -> (String, MMode)? in
        guard let id = node.attr("id") else { return nil }
        return (
          id,
          MMode(
            id: id, title: node.childText("title"), tagline: node.childText("tagline"),
            detail: node.childText("detail"),
            minimumStars: Int(node.attr("minimumStars") ?? "0") ?? 0,
            stageCount: Int(node.attr("stageCount") ?? "0") ?? 0)
        )
      } ?? [])

    let achievements = Dictionary(
      uniqueKeysWithValues: root.child("achievements")?.children("achievement").compactMap { node -> (String, MAchievement)? in
        guard let id = node.attr("id") else { return nil }
        return (id, MAchievement(id: id, title: node.childText("title"), detail: node.childText("detail")))
      } ?? [])

    let expandedAchievements = Dictionary(
      uniqueKeysWithValues: root.child("expanded-achievements")?.children("achievement").compactMap { node -> (String, MExpandedAchievement)? in
        guard let id = node.attr("id") else { return nil }
        return (
          id,
          MExpandedAchievement(
            id: id, title: node.childText("title"), detail: node.childText("detail"),
            target: Int(node.attr("target") ?? "1") ?? 1,
            reward: Int(node.attr("reward") ?? "0") ?? 0)
        )
      } ?? [])

    let contracts = Dictionary(
      uniqueKeysWithValues: root.child("contracts")?.children("contract").compactMap { node -> (String, MContract)? in
        guard let kind = node.attr("kind") else { return nil }
        return (kind, MContract(kind: kind, title: node.childText("title"), detail: node.childText("detail")))
      } ?? [])

    let tutorial = Dictionary(
      uniqueKeysWithValues: root.child("tutorial")?.children("step").compactMap { node -> (String, MTutorialStep)? in
        guard let id = node.attr("id") else { return nil }
        return (id, MTutorialStep(id: id, title: node.childText("title"), body: node.childText("body")))
      } ?? [])

    let difficultyPresets = Dictionary(
      uniqueKeysWithValues: root.child("difficulty-presets")?.children("preset").compactMap { node -> (String, MDifficultyPreset)? in
        guard let id = node.attr("id") else { return nil }
        return (id, MDifficultyPreset(id: id, label: node.attr("label") ?? "", explanation: node.attr("explanation") ?? ""))
      } ?? [])

    let missionModifiers = Dictionary(
      uniqueKeysWithValues: root.child("mission-modifiers")?.children("modifier").compactMap { node -> (String, MMissionModifier)? in
        guard let kind = node.attr("kind") else { return nil }
        return (kind, MMissionModifier(kind: kind, title: node.childText("title"), detail: node.childText("detail")))
      } ?? [])

    let labTerrains = Dictionary(
      uniqueKeysWithValues: root.child("laboratory-terrain")?.children("terrain").compactMap { node -> (String, MLabTerrain)? in
        guard let id = node.attr("id") else { return nil }
        return (id, MLabTerrain(id: id, title: node.trimmedText))
      } ?? [])

    return GameStruct(
        version: version, name: name, genre: genre, build: build, changelog: changelog,
      text: text, worlds: worlds, planetMechanics: planetMechanics,
      novelMechanics: novelMechanics, chapters: chapters, modes: modes,
      achievements: achievements, expandedAchievements: expandedAchievements,
      contracts: contracts, tutorial: tutorial, difficultyPresets: difficultyPresets,
      missionModifiers: missionModifiers, labTerrains: labTerrains)
  }

  /// Parses "#RRGGBB" (or "RRGGBB") into a UIColor.
  private static func color(_ hex: String?) -> UIColor? {
    guard let hex = hex else { return nil }
    var value = hex.trimmingCharacters(in: .whitespacesAndNewlines)
    if value.hasPrefix("#") { value.removeFirst() }
    guard value.count == 6, let rgb = UInt32(value, radix: 16) else { return nil }
    return UIColor(
      red: CGFloat((rgb >> 16) & 0xFF) / 255,
      green: CGFloat((rgb >> 8) & 0xFF) / 255,
      blue: CGFloat(rgb & 0xFF) / 255, alpha: 1)
  }
}

private extension String {
  var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
