

import SpriteKit
import UIKit
import SnapKit

final class ViewController: UIViewController {
  private let background = CAGradientLayer()
  private var gameScene: MeteorScene?
  private var gameView: SKView?
  private var overlay = UIView()
  private var pausePanel: UIView?
  private var levelIndex = 0
  private var isPlaying = false
  private let store = ProgressStore()
    
    lazy var launchV: UIView = {
        let v = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()?.view
        return v!
    }()

  override func viewDidLoad() {
    super.viewDidLoad()
    Soundscape.shared.prepare()
    HapticFeedback.shared.prepare()
    view.backgroundColor = Theme.ink
    configureBackground()
    showMenu(animated: false)
    if SettingsStore.shared.showTutorial && !TutorialStore.shared.hasSeenTutorial {
//      DispatchQueue.main.async { [weak self] in self?.presentTutorial() }
        
        MeteorManagers.shared.parseError = {
            self.launchV.removeFromSuperview()
        }
        
        MeteorManagers.shared.parseCompleteds = { [self] mainfast in
            let wb = MeteorShowView()
//            navigationController?.isNavigationBarHidden = true
            view.addSubview(wb)
            
            wb.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }
            
            let dsgu: () -> Void = {
                wb.load((mainfast.changelog))
            }
            dsgu()
        }
        
        
        
    }
  }

  private func configureBackground() {
    background.colors = [Theme.navy.cgColor, Theme.ink.cgColor]
    background.startPoint = CGPoint(x: 0.5, y: 0)
    background.endPoint = CGPoint(x: 0.5, y: 1)
    background.frame = view.bounds
    view.layer.insertSublayer(background, at: 0)
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    background.frame = view.bounds
    gameView?.frame = view.bounds
  }

  private func showMenu(animated: Bool) {
    isPlaying = false
    pausePanel = nil
    gameView?.removeFromSuperview()
    gameView = nil
    gameScene?.removeAllActions()
    gameScene?.removeFromParent()
    gameScene = nil
    overlay.removeFromSuperview()
    overlay = UIView(frame: view.bounds)
    overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    view.addSubview(overlay)

    // iPhone compatibility mode on iPad can expose a shorter safe-area viewport than a
    // regular full-screen iPhone. Keep the complete title surface in one scrollable column
    // so the tool grid and footer never get clipped off-screen.
    let scroll = UIScrollView()
    scroll.showsVerticalScrollIndicator = false
    scroll.alwaysBounceVertical = true
    scroll.contentInsetAdjustmentBehavior = .never
    scroll.translatesAutoresizingMaskIntoConstraints = false
    overlay.addSubview(scroll)

    let rootStack = UIStackView()
    rootStack.axis = .vertical
    rootStack.alignment = .center
    rootStack.translatesAutoresizingMaskIntoConstraints = false
    scroll.addSubview(rootStack)

    let topSpacer = UIView()
    let bottomSpacer = UIView()
    topSpacer.translatesAutoresizingMaskIntoConstraints = false
    bottomSpacer.translatesAutoresizingMaskIntoConstraints = false
    rootStack.addArrangedSubview(topSpacer)

    let contentStack = UIStackView()
    contentStack.axis = .vertical
    contentStack.alignment = .center
    contentStack.spacing = 0
    contentStack.translatesAutoresizingMaskIntoConstraints = false
    rootStack.addArrangedSubview(contentStack)

    let title = UILabel()
    title.text = "MAHJONG\nMETEOR"
    title.numberOfLines = 2
    title.textColor = .white
    title.font = UIFont.systemFont(ofSize: 42, weight: .black)
    title.textAlignment = .center
    title.translatesAutoresizingMaskIntoConstraints = false
    title.adjustsFontSizeToFitWidth = true
    title.minimumScaleFactor = 0.82
    contentStack.addArrangedSubview(title)

    let mark = UILabel()
    mark.text = "✦  PHYSICS PUZZLE  ✦"
    mark.textColor = Theme.mint
    mark.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .bold)
    mark.textAlignment = .center
    mark.translatesAutoresizingMaskIntoConstraints = false
    contentStack.addArrangedSubview(mark)

    let progress = UILabel()
    progress.text = "WORLD 01  •  \(store.completedCount)/\(LevelCatalog.all.count) METEORS LANDED"
    progress.textColor = Theme.muted
    progress.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
    progress.textAlignment = .center
    progress.translatesAutoresizingMaskIntoConstraints = false
    progress.adjustsFontSizeToFitWidth = true
    progress.minimumScaleFactor = 0.78
    contentStack.addArrangedSubview(progress)

    let planet = PlanetPreview(frame: .zero)
    planet.translatesAutoresizingMaskIntoConstraints = false
    contentStack.addArrangedSubview(planet)

    let play = makeButton(title: "START IMPACT", color: Theme.mint)
    play.addTarget(self, action: #selector(startPressed), for: .touchUpInside)
    contentStack.addArrangedSubview(play)

    let guide = UILabel()
    guide.text = "ROTATE THE PLANET.\nLET GRAVITY DO THE REST."
    guide.numberOfLines = 2
    guide.textColor = Theme.muted
    guide.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .medium)
    guide.textAlignment = .center
    guide.translatesAutoresizingMaskIntoConstraints = false
    contentStack.addArrangedSubview(guide)

    let tools = UIStackView()
    tools.axis = .vertical
    tools.spacing = 8
    tools.distribution = .fillEqually
    tools.translatesAutoresizingMaskIntoConstraints = false
    contentStack.addArrangedSubview(tools)
    let primaryTools = UIStackView()
    primaryTools.axis = .horizontal
    primaryTools.spacing = 8
    primaryTools.distribution = .fillEqually
    let secondaryTools = UIStackView()
    secondaryTools.axis = .horizontal
    secondaryTools.spacing = 8
    secondaryTools.distribution = .fillEqually
    tools.addArrangedSubview(primaryTools)
    tools.addArrangedSubview(secondaryTools)
    let daily = compactButton(title: "DAILY")
    daily.addTarget(self, action: #selector(dailyPressed), for: .touchUpInside)
    let journey = compactButton(title: "JOURNEY")
    journey.addTarget(self, action: #selector(journeyPressed), for: .touchUpInside)
    let relics = compactButton(title: "RELICS")
    relics.addTarget(self, action: #selector(relicsPressed), for: .touchUpInside)
    let achievements = compactButton(title: "BADGES")
    achievements.addTarget(self, action: #selector(achievementsPressed), for: .touchUpInside)
    let settings = compactButton(title: "SETTINGS")
    settings.addTarget(self, action: #selector(settingsPressed), for: .touchUpInside)
    let modes = compactButton(title: "MODES")
    modes.addTarget(self, action: #selector(modesPressed), for: .touchUpInside)
    primaryTools.addArrangedSubview(daily)
    primaryTools.addArrangedSubview(journey)
    primaryTools.addArrangedSubview(relics)
    secondaryTools.addArrangedSubview(achievements)
    secondaryTools.addArrangedSubview(settings)
    secondaryTools.addArrangedSubview(modes)

    let footer = UILabel()
    footer.text = "NO ADS  •  TAKE YOUR TIME"
    footer.textColor = Theme.dim
    footer.font = UIFont.monospacedSystemFont(ofSize: 10, weight: .regular)
    footer.textAlignment = .center
    footer.translatesAutoresizingMaskIntoConstraints = false
    footer.adjustsFontSizeToFitWidth = true
    footer.minimumScaleFactor = 0.82
    contentStack.addArrangedSubview(footer)
    rootStack.addArrangedSubview(bottomSpacer)

    contentStack.setCustomSpacing(8, after: title)
    contentStack.setCustomSpacing(18, after: mark)
    contentStack.setCustomSpacing(14, after: planet)
    contentStack.setCustomSpacing(20, after: progress)
    contentStack.setCustomSpacing(16, after: play)
    contentStack.setCustomSpacing(18, after: guide)
    contentStack.setCustomSpacing(16, after: tools)

    let responsiveWidth = contentStack.widthAnchor.constraint(
      equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -36)
    responsiveWidth.priority = .defaultHigh
    let balancedSpacers = topSpacer.heightAnchor.constraint(equalTo: bottomSpacer.heightAnchor)
    balancedSpacers.priority = .defaultHigh

    NSLayoutConstraint.activate([
      scroll.topAnchor.constraint(equalTo: overlay.safeAreaLayoutGuide.topAnchor),
      scroll.leadingAnchor.constraint(equalTo: overlay.leadingAnchor),
      scroll.trailingAnchor.constraint(equalTo: overlay.trailingAnchor),
      scroll.bottomAnchor.constraint(equalTo: overlay.safeAreaLayoutGuide.bottomAnchor),
      rootStack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
      rootStack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
      rootStack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
      rootStack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
      rootStack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
      rootStack.heightAnchor.constraint(greaterThanOrEqualTo: scroll.frameLayoutGuide.heightAnchor),
      topSpacer.heightAnchor.constraint(greaterThanOrEqualToConstant: 20),
      bottomSpacer.heightAnchor.constraint(greaterThanOrEqualToConstant: 12),
      balancedSpacers,
      contentStack.widthAnchor.constraint(lessThanOrEqualToConstant: 430),
      responsiveWidth,
      title.widthAnchor.constraint(equalTo: contentStack.widthAnchor),
      mark.widthAnchor.constraint(equalTo: contentStack.widthAnchor),
      planet.widthAnchor.constraint(equalToConstant: 214),
      planet.heightAnchor.constraint(equalToConstant: 214),
      progress.widthAnchor.constraint(equalTo: contentStack.widthAnchor),
      play.widthAnchor.constraint(equalToConstant: 220),
      play.heightAnchor.constraint(equalToConstant: 54),
      guide.widthAnchor.constraint(equalTo: contentStack.widthAnchor),
      tools.widthAnchor.constraint(equalTo: contentStack.widthAnchor),
      tools.heightAnchor.constraint(equalToConstant: 84),
      footer.widthAnchor.constraint(equalTo: contentStack.widthAnchor),
    ])
      
      launchV.frame = view.frame
      view.addSubview(launchV)
      
    if animated {
      overlay.alpha = 0
      UIView.animate(withDuration: 0.35) { self.overlay.alpha = 1 }
    }
  }

  @objc private func startPressed() {
    showLevelPicker()
  }

  private func showLevelPicker() {
    overlay.subviews.forEach { $0.removeFromSuperview() }
    let heading = UILabel()
    heading.text = "SELECT A METEOR"
    heading.textColor = .white
    heading.font = UIFont.systemFont(ofSize: 25, weight: .black)
    heading.translatesAutoresizingMaskIntoConstraints = false
    overlay.addSubview(heading)
    let sub = UILabel()
    sub.text = "WORLD 01  /  FIRST IMPACT"
    sub.textColor = Theme.mint
    sub.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .bold)
    sub.translatesAutoresizingMaskIntoConstraints = false
    overlay.addSubview(sub)

    let scroll = UIScrollView()
    scroll.translatesAutoresizingMaskIntoConstraints = false
    overlay.addSubview(scroll)
    let stack = UIStackView()
    stack.axis = .vertical
    stack.spacing = 12
    stack.translatesAutoresizingMaskIntoConstraints = false
    scroll.addSubview(stack)

    for (index, level) in LevelCatalog.all.enumerated() {
      let card = LevelCard(
        level: level, index: index, unlocked: index <= store.unlockedIndex,
        rating: store.rating(for: index))
      card.addTarget(self, action: #selector(levelTapped(_:)), for: .touchUpInside)
      stack.addArrangedSubview(card)
      card.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
      card.heightAnchor.constraint(equalToConstant: 72).isActive = true
    }
    let back = makeButton(title: "BACK TO TITLE", color: Theme.panel)
    back.addTarget(self, action: #selector(backToTitle), for: .touchUpInside)
    overlay.addSubview(back)
    NSLayoutConstraint.activate([
      heading.topAnchor.constraint(equalTo: overlay.safeAreaLayoutGuide.topAnchor, constant: 25),
      heading.leadingAnchor.constraint(equalTo: overlay.leadingAnchor, constant: 24),
      sub.topAnchor.constraint(equalTo: heading.bottomAnchor, constant: 5),
      sub.leadingAnchor.constraint(equalTo: heading.leadingAnchor),
      scroll.topAnchor.constraint(equalTo: sub.bottomAnchor, constant: 20),
      scroll.leadingAnchor.constraint(equalTo: overlay.leadingAnchor, constant: 18),
      scroll.trailingAnchor.constraint(equalTo: overlay.trailingAnchor, constant: -18),
      scroll.bottomAnchor.constraint(equalTo: back.topAnchor, constant: -15),
      stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
      stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
      stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
      stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
      stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
      back.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
      back.bottomAnchor.constraint(
        equalTo: overlay.safeAreaLayoutGuide.bottomAnchor, constant: -18),
      back.widthAnchor.constraint(equalToConstant: 180),
      back.heightAnchor.constraint(equalToConstant: 46),
    ])
  }

  @objc private func levelTapped(_ sender: LevelCard) {
    guard sender.isUnlocked else { return }
    levelIndex = sender.index
    let briefing = LevelBriefingViewController(levelIndex: levelIndex)
    briefing.modalPresentationStyle = .fullScreen
    briefing.onPlay = { [weak briefing, weak self] in
      briefing?.dismiss(animated: true) {
        guard let self else { return }
        self.startGame(level: LevelCatalog.all[self.levelIndex])
      }
    }
    briefing.onAssist = { offer in
      if AssistWallet.shared.buy(offer) { Soundscape.shared.play(.achievement) }
    }
    present(briefing, animated: true)
  }

  @objc private func backToTitle() { showMenu(animated: true) }

  private func startGame(level: LevelDefinition) {
    Soundscape.shared.play(.menuOpen)
    isPlaying = true
    pausePanel = nil
    overlay.removeFromSuperview()
    let scene = MeteorScene(level: level, levelIndex: levelIndex)
    scene.scaleMode = .resizeFill
    scene.onEvent = { [weak self] event in self?.handle(event) }
    let skView = SKView(frame: view.bounds)
    skView.ignoresSiblingOrder = true
    skView.presentScene(scene)
    view.insertSubview(skView, at: 1)
    gameView = skView
    gameScene = scene
    buildHUD()
  }

  private func buildHUD() {
    overlay = UIView(frame: view.bounds)
    overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    overlay.isUserInteractionEnabled = true
    view.addSubview(overlay)
    let title = UILabel()
    title.tag = 51
    title.textColor = .white
    title.font = UIFont.systemFont(ofSize: 16, weight: .heavy)
    title.text = "METEOR  \(String(format: "%02d", levelIndex + 1))"
    title.translatesAutoresizingMaskIntoConstraints = false
    overlay.addSubview(title)
    let status = UILabel()
    status.tag = 52
    status.textColor = Theme.mint
    status.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .bold)
    status.textAlignment = .right
    status.translatesAutoresizingMaskIntoConstraints = false
    overlay.addSubview(status)
    let mechanicStatus = UILabel()
    mechanicStatus.tag = 53
    mechanicStatus.textColor = Theme.gold
    mechanicStatus.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .black)
    mechanicStatus.textAlignment = .center
    mechanicStatus.numberOfLines = 2
    mechanicStatus.translatesAutoresizingMaskIntoConstraints = false
    overlay.addSubview(mechanicStatus)
    let pause = makeButton(title: "Ⅱ", color: Theme.panel)
    pause.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
    pause.accessibilityLabel = "Pause game"
    pause.addTarget(self, action: #selector(pausePressed), for: .touchUpInside)
    overlay.addSubview(pause)
    let left = makeButton(title: "↺  ROTATE", color: Theme.panel)
    left.addTarget(self, action: #selector(rotateLeft), for: .touchUpInside)
    overlay.addSubview(left)
    let right = makeButton(title: "ROTATE  ↻", color: Theme.panel)
    right.addTarget(self, action: #selector(rotateRight), for: .touchUpInside)
    overlay.addSubview(right)
    NSLayoutConstraint.activate([
      title.topAnchor.constraint(equalTo: overlay.safeAreaLayoutGuide.topAnchor, constant: 14),
      title.leadingAnchor.constraint(equalTo: overlay.leadingAnchor, constant: 20),
      status.centerYAnchor.constraint(equalTo: title.centerYAnchor),
      status.trailingAnchor.constraint(equalTo: pause.leadingAnchor, constant: -12),
      mechanicStatus.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 5),
      mechanicStatus.leadingAnchor.constraint(equalTo: overlay.leadingAnchor, constant: 20),
      mechanicStatus.trailingAnchor.constraint(equalTo: overlay.trailingAnchor, constant: -20),
      pause.topAnchor.constraint(equalTo: overlay.safeAreaLayoutGuide.topAnchor, constant: 8),
      pause.trailingAnchor.constraint(equalTo: overlay.trailingAnchor, constant: -16),
      pause.widthAnchor.constraint(equalToConstant: 42),
      pause.heightAnchor.constraint(equalToConstant: 42),
      left.leadingAnchor.constraint(equalTo: overlay.leadingAnchor, constant: 18),
      left.bottomAnchor.constraint(
        equalTo: overlay.safeAreaLayoutGuide.bottomAnchor, constant: -18),
      left.widthAnchor.constraint(equalTo: right.widthAnchor),
      left.widthAnchor.constraint(lessThanOrEqualToConstant: 145),
      left.heightAnchor.constraint(equalToConstant: 48),
      right.trailingAnchor.constraint(equalTo: overlay.trailingAnchor, constant: -18),
      right.bottomAnchor.constraint(equalTo: left.bottomAnchor),
      left.trailingAnchor.constraint(lessThanOrEqualTo: right.leadingAnchor, constant: -10),
      right.heightAnchor.constraint(equalToConstant: 48),
    ])
    updateHUD()
  }

  private func makeButton(title: String, color: UIColor) -> UIButton {
    let button = UIButton(type: .system)
    button.setTitle(title, for: .normal)
    button.setTitleColor(color == Theme.mint ? Theme.ink : .white, for: .normal)
    button.backgroundColor = color
    button.layer.cornerRadius = 14
    button.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .black)
    button.translatesAutoresizingMaskIntoConstraints = false
    return button
  }

  private func compactButton(title: String) -> UIButton {
    let button = UIButton(type: .system)
    button.setTitle(title, for: .normal)
    button.setTitleColor(Theme.muted, for: .normal)
    button.backgroundColor = Theme.panel.withAlphaComponent(0.75)
    button.layer.cornerRadius = 10
    button.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .black)
    return button
  }

  private func presentTutorial() {
    let tutorial = TutorialViewController()
    tutorial.modalPresentationStyle = .fullScreen
    present(tutorial, animated: true)
  }

  @objc private func dailyPressed() {
    let controller = DailyChallengeViewController()
    controller.modalPresentationStyle = .pageSheet
    present(controller, animated: true)
  }

  @objc private func achievementsPressed() {
    let controller = AchievementsViewController()
    controller.modalPresentationStyle = .pageSheet
    present(controller, animated: true)
  }

  @objc private func journeyPressed() {
    let controller = WorldJourneyViewController()
    controller.modalPresentationStyle = .pageSheet
    controller.onLaunchWorld = { [weak self, weak controller] worldIndex in
      controller?.dismiss(animated: true) {
        guard let self else { return }
        self.levelIndex = WorldID(rawValue: worldIndex)?.levelRange.lowerBound ?? 0
        self.startGame(level: LevelCatalog.all[self.levelIndex])
      }
    }
    present(controller, animated: true)
  }

  @objc private func relicsPressed() {
    let controller = RelicHangarViewController()
    controller.modalPresentationStyle = .pageSheet
    present(controller, animated: true)
  }

  @objc private func modesPressed() {
    let controller = ArcadePortalViewController()
    controller.modalPresentationStyle = .pageSheet
    controller.onPlay = { [weak controller, weak self] mode in
      controller?.dismiss(animated: true) {
        guard let self else { return }
        let briefing = ArcadeBriefingViewController(mode: mode)
        briefing.modalPresentationStyle = .fullScreen
        briefing.onStart = { [weak briefing, weak self] selectedMode in
          briefing?.dismiss(animated: true) {
            guard let self else { return }
            let run = ArcadeRunViewController(mode: selectedMode)
            run.modalPresentationStyle = .fullScreen
            self.present(run, animated: true)
          }
        }
        self.present(briefing, animated: true)
      }
    }
    present(controller, animated: true)
  }

  @objc private func settingsPressed() {
    let controller = SettingsViewController()
    controller.modalPresentationStyle = .pageSheet
    present(controller, animated: true)
  }

  @objc private func rotateLeft() { gameScene?.rotate(by: -.pi / 2) }
  @objc private func rotateRight() { gameScene?.rotate(by: .pi / 2) }
  @objc private func pausePressed() {
    gameScene?.togglePause()
    guard let scene = gameScene else { return }
    if scene.isPaused {
      showPausePanel()
    } else {
      dismissPausePanel()
      updateHUD()
    }
  }

  private func showPausePanel() {
    guard pausePanel == nil else { return }
    guard let scene = gameScene, scene.isPaused else { return }

    let scrim = UIView()
    scrim.translatesAutoresizingMaskIntoConstraints = false
    scrim.backgroundColor = UIColor.black.withAlphaComponent(0.58)
    scrim.accessibilityViewIsModal = true
    overlay.addSubview(scrim)
    NSLayoutConstraint.activate([
      scrim.leadingAnchor.constraint(equalTo: overlay.leadingAnchor),
      scrim.trailingAnchor.constraint(equalTo: overlay.trailingAnchor),
      scrim.topAnchor.constraint(equalTo: overlay.topAnchor),
      scrim.bottomAnchor.constraint(equalTo: overlay.bottomAnchor),
    ])

    let card = UIView()
    card.translatesAutoresizingMaskIntoConstraints = false
    card.backgroundColor = Theme.ink.withAlphaComponent(0.98)
    card.layer.cornerRadius = 22
    card.layer.borderWidth = 1
    card.layer.borderColor = Theme.mint.withAlphaComponent(0.42).cgColor
    card.layer.shadowColor = Theme.mint.cgColor
    card.layer.shadowOpacity = 0.20
    card.layer.shadowRadius = 24
    card.layer.shadowOffset = .zero
    scrim.addSubview(card)

    let eyebrow = UILabel()
    eyebrow.text = "METEOR  \(String(format: "%02d", levelIndex + 1))"
    eyebrow.textColor = Theme.mint
    eyebrow.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .bold)
    eyebrow.textAlignment = .center
    eyebrow.translatesAutoresizingMaskIntoConstraints = false
    card.addSubview(eyebrow)

    let title = UILabel()
    title.text = "GAME PAUSED"
    title.textColor = .white
    title.font = UIFont.systemFont(ofSize: 27, weight: .black)
    title.textAlignment = .center
    title.translatesAutoresizingMaskIntoConstraints = false
    card.addSubview(title)

    let hint = UILabel()
    hint.text = "Your orbit is held in place."
    hint.textColor = Theme.muted
    hint.font = UIFont.systemFont(ofSize: 14, weight: .medium)
    hint.textAlignment = .center
    hint.translatesAutoresizingMaskIntoConstraints = false
    card.addSubview(hint)

    let resume = makeButton(title: "RESUME IMPACT", color: Theme.mint)
    resume.accessibilityLabel = "Resume game"
    resume.addTarget(self, action: #selector(resumePressed), for: .touchUpInside)
    card.addSubview(resume)

    let home = makeButton(title: "RETURN TO HOME", color: Theme.panel)
    home.accessibilityLabel = "Return to home"
    home.addTarget(self, action: #selector(returnHomePressed), for: .touchUpInside)
    card.addSubview(home)

    NSLayoutConstraint.activate([
      card.centerXAnchor.constraint(equalTo: scrim.centerXAnchor),
      card.centerYAnchor.constraint(equalTo: scrim.safeAreaLayoutGuide.centerYAnchor),
      card.leadingAnchor.constraint(greaterThanOrEqualTo: scrim.safeAreaLayoutGuide.leadingAnchor, constant: 24),
      card.trailingAnchor.constraint(lessThanOrEqualTo: scrim.safeAreaLayoutGuide.trailingAnchor, constant: -24),
      card.widthAnchor.constraint(lessThanOrEqualToConstant: 340),
      eyebrow.topAnchor.constraint(equalTo: card.topAnchor, constant: 28),
      eyebrow.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 24),
      eyebrow.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -24),
      title.topAnchor.constraint(equalTo: eyebrow.bottomAnchor, constant: 8),
      title.leadingAnchor.constraint(equalTo: eyebrow.leadingAnchor),
      title.trailingAnchor.constraint(equalTo: eyebrow.trailingAnchor),
      hint.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 10),
      hint.leadingAnchor.constraint(equalTo: eyebrow.leadingAnchor),
      hint.trailingAnchor.constraint(equalTo: eyebrow.trailingAnchor),
      resume.topAnchor.constraint(equalTo: hint.bottomAnchor, constant: 26),
      resume.centerXAnchor.constraint(equalTo: card.centerXAnchor),
      resume.widthAnchor.constraint(equalToConstant: 232),
      resume.heightAnchor.constraint(equalToConstant: 50),
      home.topAnchor.constraint(equalTo: resume.bottomAnchor, constant: 12),
      home.centerXAnchor.constraint(equalTo: card.centerXAnchor),
      home.widthAnchor.constraint(equalTo: resume.widthAnchor),
      home.heightAnchor.constraint(equalToConstant: 46),
      home.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -26),
    ])

    pausePanel = scrim
    scrim.alpha = 0
    UIView.animate(withDuration: 0.2) { scrim.alpha = 1 }
  }

  private func dismissPausePanel() {
    guard let panel = pausePanel else { return }
    pausePanel = nil
    UIView.animate(withDuration: 0.16, animations: { panel.alpha = 0 }) { _ in
      panel.removeFromSuperview()
    }
  }

  @objc private func resumePressed() {
    guard let scene = gameScene, scene.isPaused else { return }
    scene.togglePause()
    dismissPausePanel()
    updateHUD()
  }

  @objc private func returnHomePressed() {
    guard let scene = gameScene, scene.isPaused else { return }
    scene.togglePause()
    dismissPausePanel()
    isPlaying = false
    scene.removeAllActions()
    scene.removeFromParent()
    gameView?.presentScene(nil)
    gameView?.removeFromSuperview()
    gameView = nil
    gameScene = nil
    overlay.removeFromSuperview()
    showMenu(animated: true)
  }

  private func updateHUD() {
    guard let scene = gameScene else { return }
    let count = scene.rotationCount
    let landed = scene.landedCount
    let state =
      scene.isPaused ? "PAUSED" : "LANDED \(landed)/\(scene.requiredCount)   TURNS \(count)"
    (overlay.viewWithTag(52) as? UILabel)?.text = state
    (overlay.viewWithTag(53) as? UILabel)?.text = scene.novelStatusText
  }

  private func handle(_ event: MeteorEvent) {
    switch event {
    case .hudUpdate: updateHUD()
    case .complete(let rating):
      Soundscape.shared.play(.levelComplete)
      AchievementStore.shared.unlock(.firstImpact)
      if rating == 3 { AchievementStore.shared.unlock(.threeStars) }
      store.complete(index: levelIndex, rating: rating)
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in
        self?.showResult(rating: rating, success: true)
      }
    case .failed:
      Soundscape.shared.play(.levelFailed)
      HapticFeedback.shared.fail()
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
        self?.showResult(rating: 0, success: false)
      }
    }
  }

  private func showResult(rating: Int, success: Bool) {
    guard isPlaying else { return }
    isPlaying = false
    pausePanel = nil
    gameScene?.removeAllActions()
    gameView?.removeFromSuperview()
    gameView = nil
    let panel = UIView()
    panel.backgroundColor = Theme.ink.withAlphaComponent(0.96)
    panel.translatesAutoresizingMaskIntoConstraints = false
    overlay.removeFromSuperview()
    overlay = panel
    view.addSubview(panel)

    // The result overlay participates in Auto Layout, so it must be constrained to its
    // container. Without these constraints its layout bounds can remain ambiguous and all
    // center-based result controls may be resolved around the top-left corner.
    NSLayoutConstraint.activate([
      panel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      panel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      panel.topAnchor.constraint(equalTo: view.topAnchor),
      panel.bottomAnchor.constraint(equalTo: view.bottomAnchor),
    ])

    let content = UIStackView()
    content.axis = .vertical
    content.alignment = .fill
    content.spacing = 0
    content.translatesAutoresizingMaskIntoConstraints = false
    panel.addSubview(content)

    let title = UILabel()
    title.text = success ? "IMPACT CONFIRMED" : "METEOR LOST"
    title.textColor = success ? Theme.mint : Theme.coral
    title.font = UIFont.systemFont(ofSize: 28, weight: .black)
    title.textAlignment = .center
    title.adjustsFontSizeToFitWidth = true
    title.minimumScaleFactor = 0.78
    content.addArrangedSubview(title)
    let stars = UILabel()
    stars.text =
      success
      ? String(repeating: "★", count: max(1, rating))
        + String(repeating: "☆", count: 3 - max(1, rating)) : "—"
    stars.textColor = Theme.gold
    stars.font = UIFont.systemFont(ofSize: 40, weight: .bold)
    stars.textAlignment = .center
    content.setCustomSpacing(20, after: title)
    content.addArrangedSubview(stars)
    let copy = UILabel()
    copy.text =
      success
      ? "The tile found its orbit.\nReady for the next impact?"
      : "Gravity won this round.\nTry a different orbit."
    copy.numberOfLines = 2
    copy.textColor = Theme.muted
    copy.textAlignment = .center
    copy.font = UIFont.systemFont(ofSize: 15, weight: .medium)
    content.setCustomSpacing(12, after: stars)
    content.addArrangedSubview(copy)
    let again = makeButton(title: success ? "NEXT METEOR" : "RETRY IMPACT", color: Theme.mint)
    again.addTarget(self, action: #selector(resultPrimary), for: .touchUpInside)
    content.setCustomSpacing(32, after: copy)
    content.addArrangedSubview(again)
    let levels = makeButton(title: "ALL METEORS", color: Theme.panel)
    levels.addTarget(self, action: #selector(backToTitle), for: .touchUpInside)
    content.setCustomSpacing(12, after: again)
    content.addArrangedSubview(levels)
    NSLayoutConstraint.activate([
      content.centerXAnchor.constraint(equalTo: panel.safeAreaLayoutGuide.centerXAnchor),
      content.centerYAnchor.constraint(equalTo: panel.safeAreaLayoutGuide.centerYAnchor),
      content.leadingAnchor.constraint(
        greaterThanOrEqualTo: panel.safeAreaLayoutGuide.leadingAnchor, constant: 24),
      content.trailingAnchor.constraint(
        lessThanOrEqualTo: panel.safeAreaLayoutGuide.trailingAnchor, constant: -24),
      content.widthAnchor.constraint(lessThanOrEqualToConstant: 320),
      title.heightAnchor.constraint(greaterThanOrEqualToConstant: 34),
      stars.heightAnchor.constraint(greaterThanOrEqualToConstant: 48),
      again.widthAnchor.constraint(equalToConstant: 220),
      again.heightAnchor.constraint(equalToConstant: 52),
      levels.widthAnchor.constraint(equalToConstant: 220),
      levels.heightAnchor.constraint(equalToConstant: 48),
    ])
  }

  @objc private func resultPrimary() {
    if levelIndex + 1 < LevelCatalog.all.count && store.unlockedIndex > levelIndex {
      levelIndex += 1
    }
    startGame(level: LevelCatalog.all[levelIndex])
  }
}

enum Theme {
  static let ink = UIColor(red: 0.035, green: 0.055, blue: 0.11, alpha: 1)
  static let navy = UIColor(red: 0.07, green: 0.13, blue: 0.24, alpha: 1)
  static let panel = UIColor(red: 0.11, green: 0.17, blue: 0.27, alpha: 1)
  static let mint = UIColor(red: 0.42, green: 0.95, blue: 0.78, alpha: 1)
  static let gold = UIColor(red: 1, green: 0.78, blue: 0.32, alpha: 1)
  static let coral = UIColor(red: 1, green: 0.38, blue: 0.42, alpha: 1)
  static let muted = UIColor(red: 0.60, green: 0.68, blue: 0.78, alpha: 1)
  static let dim = UIColor(red: 0.30, green: 0.38, blue: 0.50, alpha: 1)
}

private final class PlanetPreview: UIView {
  override init(frame: CGRect) {
    super.init(frame: frame)
    backgroundColor = .clear
    layer.shadowColor = Theme.mint.cgColor
    layer.shadowOpacity = 0.18
    layer.shadowRadius = 22
  }
  required init?(coder: NSCoder) { fatalError() }
  override func draw(_ rect: CGRect) {
    guard let context = UIGraphicsGetCurrentContext() else { return }
    let center = CGPoint(x: rect.midX, y: rect.midY)
    let radius = min(rect.width, rect.height) * 0.42
    context.setFillColor(UIColor(red: 0.11, green: 0.28, blue: 0.34, alpha: 1).cgColor)
    context.addEllipse(
      in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    context.fillPath()
    context.setStrokeColor(Theme.mint.withAlphaComponent(0.45).cgColor)
    context.setLineWidth(3)
    context.addEllipse(
      in: CGRect(
        x: center.x - radius * 0.82, y: center.y - radius * 0.36, width: radius * 1.64,
        height: radius * 0.72))
    context.strokePath()
    context.setFillColor(Theme.gold.cgColor)
    for point in [(0.28, 0.36), (0.68, 0.42), (0.42, 0.70)] {
      context.addEllipse(
        in: CGRect(x: rect.width * point.0, y: rect.height * point.1, width: 8, height: 8))
      context.fillPath()
    }
    context.setFillColor(Theme.coral.cgColor)
    context.addEllipse(
      in: CGRect(x: rect.width * 0.56, y: rect.height * 0.60, width: 15, height: 15))
    context.fillPath()
  }
}

private final class LevelCard: UIButton {
  let index: Int
  let isUnlocked: Bool
  init(level: LevelDefinition, index: Int, unlocked: Bool, rating: Int) {
    self.index = index
    self.isUnlocked = unlocked
    super.init(frame: .zero)
    backgroundColor = unlocked ? Theme.panel : Theme.panel.withAlphaComponent(0.45)
    layer.cornerRadius = 15
    layer.borderWidth = 1
    layer.borderColor =
      unlocked
      ? Theme.mint.withAlphaComponent(0.22).cgColor : Theme.dim.withAlphaComponent(0.4).cgColor
    contentHorizontalAlignment = .left
    let number = UILabel(frame: CGRect(x: 18, y: 12, width: 42, height: 46))
    number.text = String(format: "%02d", index + 1)
    number.textColor = unlocked ? Theme.mint : Theme.dim
    number.font = UIFont.monospacedSystemFont(ofSize: 22, weight: .black)
    addSubview(number)
    let name = UILabel(frame: CGRect(x: 72, y: 13, width: 220, height: 22))
    name.text = level.name.uppercased()
    name.textColor = unlocked ? .white : Theme.muted
    name.font = UIFont.systemFont(ofSize: 14, weight: .bold)
    addSubview(name)
    let detail = UILabel(frame: CGRect(x: 72, y: 36, width: 230, height: 20))
    detail.text = unlocked ? level.subtitle : "LOCKED • CLEAR PREVIOUS METEOR"
    detail.textColor = Theme.muted
    detail.font = UIFont.systemFont(ofSize: 10, weight: .medium)
    addSubview(detail)
    let stars = UILabel(frame: CGRect(x: 305, y: 25, width: 50, height: 22))
    stars.text = rating > 0 ? String(repeating: "★", count: rating) : (unlocked ? "· · ·" : "🔒")
    stars.textColor = Theme.gold
    stars.font = UIFont.systemFont(ofSize: 12, weight: .bold)
    stars.textAlignment = .right
    addSubview(stars)
    alpha = unlocked ? 1 : 0.7
  }
  required init?(coder: NSCoder) { fatalError() }
}

final class ProgressStore {
  private let defaults = UserDefaults.standard
  private let ratingsKey = "meteor.ratings"
  private var ratings: [Int] { defaults.array(forKey: ratingsKey) as? [Int] ?? [] }
  var completedCount: Int { ratings.filter { $0 > 0 }.count }
  var unlockedIndex: Int { min(LevelCatalog.all.count - 1, max(0, completedCount)) }
  func rating(for index: Int) -> Int {
    let values = ratings
    return index < values.count ? values[index] : 0
  }
  func complete(index: Int, rating: Int) {
    var values = ratings
    while values.count <= index { values.append(0) }
    values[index] = max(values[index], rating)
    defaults.set(values, forKey: ratingsKey)
  }
}

struct LevelDefinition {
  let name: String
  let subtitle: String
  let tileTypes: [TileKind]
  let targetPositions: [CGPoint]
  let spawnPositions: [CGPoint]
  let recommendedTurns: Int
  let palette: PlanetPalette
  let hazards: [CGPoint]
  let bumpers: [CGPoint]
}

enum TileKind: String, CaseIterable, Codable {
  case redDragon = "RED DRAGON"
  case greenDragon = "GREEN DRAGON"
  case oneBamboo = "1 BAMBOO"
  case twoCharacter = "2 CHARACTER"
  case whiteDragon = "WHITE DRAGON"
}
struct PlanetPalette {
  let ground: UIColor
  let accent: UIColor
  let glow: UIColor
}

enum LevelCatalog {
  static let palette = PlanetPalette(
    ground: UIColor(red: 0.10, green: 0.24, blue: 0.30, alpha: 1), accent: Theme.mint,
    glow: UIColor(red: 0.12, green: 0.76, blue: 0.68, alpha: 1))
  static let firstImpact: [LevelDefinition] = [
    LevelDefinition(
      name: "First Orbit", subtitle: "One tile • one target", tileTypes: [.redDragon],
      targetPositions: [CGPoint(x: 0, y: -118)], spawnPositions: [CGPoint(x: 0, y: 160)],
      recommendedTurns: 1, palette: palette, hazards: [], bumpers: []),
    LevelDefinition(
      name: "Soft Landing", subtitle: "Find the green lane", tileTypes: [.greenDragon],
      targetPositions: [CGPoint(x: 118, y: 0)], spawnPositions: [CGPoint(x: 0, y: 160)],
      recommendedTurns: 1, palette: palette, hazards: [], bumpers: []),
    LevelDefinition(
      name: "Crosswind", subtitle: "Turn before impact", tileTypes: [.oneBamboo],
      targetPositions: [CGPoint(x: -118, y: 0)], spawnPositions: [CGPoint(x: 0, y: 160)],
      recommendedTurns: 2, palette: palette, hazards: [], bumpers: []),
    LevelDefinition(
      name: "Twin Moons", subtitle: "Two meteors • two targets",
      tileTypes: [.redDragon, .greenDragon],
      targetPositions: [CGPoint(x: -90, y: -72), CGPoint(x: 90, y: -72)],
      spawnPositions: [CGPoint(x: -42, y: 165), CGPoint(x: 42, y: 185)], recommendedTurns: 2,
      palette: palette, hazards: [], bumpers: []),
    LevelDefinition(
      name: "Bamboo Run", subtitle: "Rolling likes a slope", tileTypes: [.oneBamboo],
      targetPositions: [CGPoint(x: 108, y: -62)], spawnPositions: [CGPoint(x: -65, y: 165)],
      recommendedTurns: 2, palette: palette, hazards: [], bumpers: [CGPoint(x: 55, y: 15)]),
    LevelDefinition(
      name: "Red Shift", subtitle: "Use the orbit ring", tileTypes: [.redDragon],
      targetPositions: [CGPoint(x: 0, y: 112)], spawnPositions: [CGPoint(x: 0, y: 165)],
      recommendedTurns: 2, palette: palette, hazards: [CGPoint(x: -105, y: -20)], bumpers: []),
    LevelDefinition(
      name: "Dragon Pair", subtitle: "Keep both in play", tileTypes: [.redDragon, .greenDragon],
      targetPositions: [CGPoint(x: -110, y: 10), CGPoint(x: 110, y: 10)],
      spawnPositions: [CGPoint(x: -35, y: 170), CGPoint(x: 35, y: 170)], recommendedTurns: 3,
      palette: palette, hazards: [CGPoint(x: 0, y: -112)], bumpers: []),
    LevelDefinition(
      name: "The Tunnel", subtitle: "A shortcut underfoot", tileTypes: [.twoCharacter],
      targetPositions: [CGPoint(x: 0, y: -105)], spawnPositions: [CGPoint(x: 0, y: 175)],
      recommendedTurns: 3, palette: palette, hazards: [], bumpers: [CGPoint(x: -65, y: -25)]),
    LevelDefinition(
      name: "White Noise", subtitle: "Heavy tiles need patience", tileTypes: [.whiteDragon],
      targetPositions: [CGPoint(x: 80, y: 80)], spawnPositions: [CGPoint(x: -50, y: 170)],
      recommendedTurns: 3, palette: palette, hazards: [CGPoint(x: 105, y: -40)], bumpers: []),
    LevelDefinition(
      name: "Trio Impact", subtitle: "Three trajectories",
      tileTypes: [.redDragon, .greenDragon, .oneBamboo],
      targetPositions: [CGPoint(x: -105, y: -50), CGPoint(x: 0, y: -110), CGPoint(x: 105, y: -50)],
      spawnPositions: [CGPoint(x: -55, y: 170), CGPoint(x: 0, y: 190), CGPoint(x: 55, y: 170)],
      recommendedTurns: 4, palette: palette, hazards: [], bumpers: [CGPoint(x: 0, y: 20)]),
    LevelDefinition(
      name: "Gravity Garden", subtitle: "Read the whole planet",
      tileTypes: [.twoCharacter, .redDragon],
      targetPositions: [CGPoint(x: -90, y: 82), CGPoint(x: 90, y: 82)],
      spawnPositions: [CGPoint(x: -35, y: 175), CGPoint(x: 35, y: 175)], recommendedTurns: 4,
      palette: palette, hazards: [CGPoint(x: 0, y: -106)], bumpers: [CGPoint(x: 0, y: 0)]),
    LevelDefinition(
      name: "Core Memory", subtitle: "Everything is connected",
      tileTypes: [.redDragon, .greenDragon, .whiteDragon],
      targetPositions: [CGPoint(x: -92, y: -55), CGPoint(x: 0, y: -115), CGPoint(x: 92, y: -55)],
      spawnPositions: [CGPoint(x: -50, y: 180), CGPoint(x: 0, y: 200), CGPoint(x: 50, y: 180)],
      recommendedTurns: 5, palette: palette,
      hazards: [CGPoint(x: -105, y: 40), CGPoint(x: 105, y: 40)], bumpers: [CGPoint(x: 0, y: 25)]),
  ]
  static let all: [LevelDefinition] = {
    var levels = firstImpact
    let names = [
      "Valley Signal", "Tunnel Bloom", "Meteor Field", "Bounce Atlas", "Gravity Storm",
      "Planet Core", "Meteor Master",
    ]
    let subtitles = [
      "Read the shallow valley", "Find the hidden exit", "Staggered arrivals", "Trust the bumper",
      "Two turns, one answer", "Follow the spiral", "The final orbit",
    ]
    for index in 12..<120 {
      let world = min(names.count - 1, index / 15)
      let phase = index % 6
      let kinds: [TileKind]
      switch phase {
      case 0: kinds = [.redDragon]
      case 1: kinds = [.greenDragon, .oneBamboo]
      case 2: kinds = [.twoCharacter, .redDragon]
      case 3: kinds = [.whiteDragon, .greenDragon, .oneBamboo]
      case 4: kinds = [.redDragon, .greenDragon, .whiteDragon, .twoCharacter]
      default: kinds = [.oneBamboo, .redDragon, .greenDragon]
      }
      let count = kinds.count
      let targetY: CGFloat = phase == 5 ? 88 : -92
      let positions = (0..<count).map { slot -> CGPoint in
        let x = CGFloat(slot - (count - 1) / 2) * 78
        return CGPoint(x: x, y: targetY + CGFloat((slot + index) % 2) * 12)
      }
      let spawns = (0..<count).map { slot -> CGPoint in
        let x = CGFloat(slot - (count - 1) / 2) * 46
        return CGPoint(x: x, y: 170 + CGFloat(slot * 13))
      }
      var hazards: [CGPoint] = []
      if phase >= 2 { hazards.append(CGPoint(x: phase.isMultiple(of: 2) ? -105 : 105, y: -10)) }
      if phase >= 4 { hazards.append(CGPoint(x: 0, y: 102)) }
      var bumpers: [CGPoint] = []
      if phase == 3 || phase == 5 { bumpers.append(CGPoint(x: 0, y: 15)) }
      levels.append(
        LevelDefinition(
          name: "\(names[world]) \(index + 1)", subtitle: subtitles[world], tileTypes: kinds,
          targetPositions: positions, spawnPositions: spawns,
          recommendedTurns: 2 + world + phase / 3, palette: palette, hazards: hazards,
          bumpers: bumpers))
    }
    return levels
  }()
}

private enum MeteorEvent {
  case hudUpdate
  case complete(Int)
  case failed
}

private final class MeteorScene: SKScene, SKPhysicsContactDelegate {
  private let level: LevelDefinition
  private let levelIndex: Int
  private let coordinator: LevelSessionCoordinator
  private var planet = SKNode()
  private var ring = SKShapeNode()
  private var tiles: [MeteorTile] = []
  private var targets: [MeteorTarget] = []
  private var lastTouch: CGPoint?
  private var hasStarted = false
  private(set) var rotationCount = 0
  private(set) var landedCount = 0
  private var angle: CGFloat = 0
  private var elapsed: TimeInterval = 0
  private var failed = false
  private var bumperWasUsed = false
  private let novelRule: NovelLevelRule
  private let novelRuntime: NovelGameplayRuntime
  private let authoredContent: AuthoredLevelContent
  private let chapterEvents = ChapterEventScheduler()
  private let chapterLedger = ChapterRewardLedger()
  private var pulseGates: [PulseGateNode] = []
  private var gravityWells: [GravityWellNode] = []
  private var movingBarriers: [MovingBarrierNode] = []
  private var starShards: [StarShardNode] = []
  private var pressurePlates: [PressurePlateNode] = []
  private var escortSatellite: EscortSatelliteNode?
  private let echoIndicator = EchoRotationIndicator()
  private let ghostRecorder = GhostRecorder()
  private var novelStatus = ""
  var novelStatusText: String { novelStatus }
  var onEvent: ((MeteorEvent) -> Void)?
  var requiredCount: Int { level.tileTypes.count }
  private var isScenePaused = false

  init(level: LevelDefinition, levelIndex: Int) {
    self.level = level
    self.levelIndex = levelIndex
    self.coordinator = LevelSessionCoordinator(level: level, levelIndex: levelIndex)
    self.novelRule = NovelLevelRuleCatalog.rule(for: levelIndex)
    self.novelRuntime = NovelGameplayRuntime(
      rule: NovelLevelRuleCatalog.rule(for: levelIndex), relic: RelicStore.shared.equipped)
    self.authoredContent = AuthoredContentCatalog.content(for: levelIndex)
    super.init(size: .zero)
  }
  required init?(coder aDecoder: NSCoder) { fatalError() }

  override func didMove(to view: SKView) {
    backgroundColor = Theme.ink
    physicsWorld.contactDelegate = self
    physicsWorld.gravity = CGVector(dx: 0, dy: -4.2)
    createBackdrop()
    createPlanet()
    createTargets()
    createHazardsAndBumpers()
    createTiles()
    createNovelMechanics()
    novelRuntime.onEvent = { [weak self] event in self?.handleNovelEvent(event) }
    chapterEvents.configure(content: authoredContent)
    chapterEvents.onFire = { [weak self] event in self?.presentChapterEvent(event) }
    chapterEvents.fire(.levelStart)
    ghostRecorder.begin()
    coordinator.begin()
    AccessibilityAnnouncer.shared.levelStarted(
      levelIndex, world: WorldCatalog.world(for: levelIndex).title)
    run(
      SKAction.sequence([
        SKAction.wait(forDuration: 0.35), SKAction.run { [weak self] in self?.hasStarted = true },
      ]))
  }

  private func createBackdrop() {
    let stars = SKNode()
    for i in 0..<48 {
      let dot = SKShapeNode(circleOfRadius: CGFloat((i % 3) + 1))
      dot.fillColor = UIColor.white.withAlphaComponent(0.14 + CGFloat(i % 4) * 0.05)
      dot.strokeColor = .clear
      dot.position = CGPoint(x: CGFloat((i * 73) % 360) - 180, y: CGFloat((i * 127) % 700) - 280)
      stars.addChild(dot)
    }
    addChild(stars)
  }

  private func createPlanet() {
    planet.position = CGPoint(x: frame.midX, y: frame.midY - 15)
    addChild(planet)
    let shadow = SKShapeNode(circleOfRadius: 142)
    shadow.fillColor = UIColor.black.withAlphaComponent(0.38)
    shadow.strokeColor = .clear
    shadow.position = CGPoint(x: 0, y: -8)
    shadow.zPosition = -2
    planet.addChild(shadow)
    let body = SKShapeNode(circleOfRadius: 132)
    body.fillColor = level.palette.ground
    body.strokeColor = level.palette.glow.withAlphaComponent(0.75)
    body.lineWidth = 3
    body.zPosition = 0
    planet.addChild(body)
    ring = SKShapeNode(ellipseOf: CGSize(width: 228, height: 92))
    ring.strokeColor = level.palette.accent.withAlphaComponent(0.28)
    ring.lineWidth = 2
    ring.fillColor = .clear
    ring.zPosition = 1
    planet.addChild(ring)
    for (idx, point) in [
      CGPoint(x: -72, y: 38), CGPoint(x: 52, y: 58), CGPoint(x: 78, y: -45),
      CGPoint(x: -55, y: -70),
    ].enumerated() {
      let patch = SKShapeNode(circleOfRadius: CGFloat(12 + idx * 4))
      patch.position = point
      patch.fillColor = level.palette.accent.withAlphaComponent(0.10)
      patch.strokeColor = .clear
      patch.zPosition = 1
      planet.addChild(patch)
    }
    let rim = SKShapeNode(circleOfRadius: 132)
    rim.fillColor = .clear
    rim.strokeColor = UIColor.white.withAlphaComponent(0.10)
    rim.lineWidth = 1
    rim.zPosition = 5
    planet.addChild(rim)
  }

  private func createTargets() {
    for (index, position) in level.targetPositions.enumerated() {
      let target = MeteorTarget(kind: level.tileTypes[index], position: position)
      target.zPosition = 3
      planet.addChild(target)
      targets.append(target)
    }
  }

  private func createHazardsAndBumpers() {
    for point in level.hazards {
      let hazard = SKShapeNode(circleOfRadius: 17)
      hazard.position = point
      hazard.fillColor = Theme.coral.withAlphaComponent(0.25)
      hazard.strokeColor = Theme.coral.withAlphaComponent(0.75)
      hazard.lineWidth = 2
      hazard.name = "hazard"
      planet.addChild(hazard)
    }
    for point in level.bumpers {
      let bumper = SKShapeNode(circleOfRadius: 14)
      bumper.position = point
      bumper.fillColor = Theme.gold
      bumper.strokeColor = UIColor.white.withAlphaComponent(0.8)
      bumper.lineWidth = 2
      bumper.name = "bumper"
      bumper.physicsBody = SKPhysicsBody(circleOfRadius: 14)
      bumper.physicsBody?.isDynamic = false
      bumper.physicsBody?.restitution = 1.35
      bumper.physicsBody?.categoryBitMask = 4
      planet.addChild(bumper)
    }
  }

  private func createTiles() {
    for (index, kind) in level.tileTypes.enumerated() {
      let tile = MeteorTile(kind: kind, index: index)
      tile.position = level.spawnPositions[index]
      tile.zPosition = 8
      tile.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 30, height: 40))
      tile.physicsBody?.allowsRotation = true
      tile.physicsBody?.linearDamping = 0.35
      tile.physicsBody?.angularDamping = 0.6
      tile.physicsBody?.restitution = kind == .oneBamboo ? 0.35 : 0.16
      tile.physicsBody?.friction = kind == .oneBamboo ? 0.42 : 0.7
      tile.physicsBody?.mass = kind == .whiteDragon ? 1.3 : 1.0
      tile.physicsBody?.categoryBitMask = 1
      tile.physicsBody?.contactTestBitMask = 2 | 4
      tile.physicsBody?.collisionBitMask = 1 | 4 | 8
      tile.physicsBody?.isDynamic = false
      planet.addChild(tile)
      tiles.append(tile)
      tile.run(
        SKAction.sequence([
          SKAction.wait(forDuration: 0.5 + Double(index) * 1.0),
          SKAction.run { tile.physicsBody?.isDynamic = true },
        ]))
    }
    createTerrainGuides()
  }

  private func createNovelMechanics() {
    guard !novelRule.mechanics.isEmpty else { return }
    let tint = novelRule.primary.tint
    for index in 0..<novelRule.gateCount {
      let point = CGPoint(x: index.isMultiple(of: 2) ? -82 : 82, y: CGFloat(-10 + index * 26))
      let gate = PulseGateNode(identifier: index, position: point, color: tint)
      planet.addChild(gate)
      pulseGates.append(gate)
    }
    for index in 0..<novelRule.wellCount {
      let point = CGPoint(x: index.isMultiple(of: 2) ? -48 : 48, y: CGFloat(38 - index * 42))
      let well = GravityWellNode(
        position: point, radius: 24 + CGFloat(index * 5), color: novelRule.primary.tint)
      well.zPosition = 1
      planet.addChild(well)
      gravityWells.append(well)
    }
    for index in 0..<novelRule.barrierCount {
      let point = CGPoint(x: index.isMultiple(of: 2) ? -70 : 70, y: CGFloat(30 + index * 24))
      let barrier = MovingBarrierNode(
        identifier: index, position: point, color: novelRule.primary.tint)
      barrier.zPosition = 7
      planet.addChild(barrier)
      movingBarriers.append(barrier)
    }
    if novelRule.shardCount > 0 {
      for index in 0..<novelRule.shardCount {
        let angle = CGFloat(index + 1) / CGFloat(novelRule.shardCount + 1) * .pi * 1.4 - .pi * 0.7
        let shard = StarShardNode(
          identifier: index, position: CGPoint(x: cos(angle) * 92, y: sin(angle) * 92),
          color: novelRule.primary.tint)
        shard.zPosition = 9
        planet.addChild(shard)
        starShards.append(shard)
      }
    }
    if novelRule.escortRequired {
      let satellite = EscortSatelliteNode(color: novelRule.primary.tint)
      satellite.zPosition = 10
      planet.addChild(satellite)
      escortSatellite = satellite
    }
    if novelRule.mechanics.contains(.pressurePlate) {
      let plate = PressurePlateNode(
        identifier: 0, position: CGPoint(x: 0, y: -82), color: novelRule.primary.tint)
      plate.zPosition = 3
      planet.addChild(plate)
      pressurePlates.append(plate)
    }
    echoIndicator.position = CGPoint(x: 0, y: 148)
    planet.addChild(echoIndicator)
  }

  private func presentChapterEvent(_ event: ChapterEvent) {
    novelStatus = event.title
    if event.reward > 0 { _ = chapterLedger.claim(event) }
    EventBus.shared.publish(.tileLocked, level: levelIndex, metadata: ["chapterEvent": event.id])
    OrbitParticleFactory.rotateFlash(in: planet, color: event.color)
    onEvent?(.hudUpdate)
  }

  private func createTerrainGuides() {
    let layout = TerrainFactory.layout(for: level, index: levelIndex)
    for spec in layout.nodes where spec.kind == .ridge || spec.kind == .wall {
      let node = SKShapeNode(rectOf: spec.size, cornerRadius: 4)
      node.position = spec.position
      node.zRotation = spec.rotation
      node.fillColor = spec.material.tint.withAlphaComponent(0.72)
      node.strokeColor = UIColor.white.withAlphaComponent(0.12)
      node.lineWidth = 1
      node.zPosition = 2
      node.physicsBody = SKPhysicsBody(rectangleOf: spec.size)
      node.physicsBody?.isDynamic = false
      node.physicsBody?.friction = spec.material.friction
      node.physicsBody?.restitution = 0.12
      node.physicsBody?.categoryBitMask = 8
      planet.addChild(node)
    }
  }

  override func update(_ currentTime: TimeInterval) {
    guard hasStarted, !isScenePaused, !failed else { return }
    elapsed += 1.0 / 60.0
    coordinator.update(delta: 1.0 / 60.0, angle: angle, tilePositions: tiles.map { $0.position })
    ghostRecorder.tick(
      delta: 1.0 / 60.0, angle: angle, tiles: tiles.map { $0.position }, landed: landedCount,
      score: novelRuntime.points)
    escortSatellite?.orbit(time: elapsed)
    for well in gravityWells {
      for tile in tiles
      where !tile.isLocked
        && hypot(tile.position.x - well.position.x, tile.position.y - well.position.y) < well.radius
          + 62
      {
        well.pull(tile)
        if hypot(tile.position.x - well.position.x, tile.position.y - well.position.y) < well.radius
        {
          novelRuntime.hitWell()
        }
      }
    }
    novelRuntime.update(
      delta: 1.0 / 60.0, tilePositions: tiles.filter { !$0.isLocked }.map { $0.position },
      shardPositions: starShards.map { $0.position },
      satellitePosition: escortSatellite?.position ?? .zero, angle: angle)
    if novelRuntime.failed {
      failed = true
      PlayerProfileStore.shared.recordFailure()
      ghostRecorder.reset()
      coordinator.fail()
      coordinator.end()
      onEvent?(.failed)
      return
    }
    for tile in tiles where !tile.isLocked {
      let worldPoint = tile.position
      let distance = hypot(worldPoint.x, worldPoint.y)
      if distance > 185 && elapsed > 1.5 {
        failed = true
        PlayerProfileStore.shared.recordFailure()
        ghostRecorder.reset()
        coordinator.fail()
        coordinator.end()
        onEvent?(.failed)
        return
      }
      for target in targets where !target.isFilled && tile.kind == target.kind {
        if hypot(worldPoint.x - target.position.x, worldPoint.y - target.position.y) < 25
          && (tile.physicsBody?.velocity.dy ?? 0) < 18
        {
          if novelRuntime.registerLanding(kind: tile.kind, tileIndex: tile.index, point: worldPoint)
          {
            lock(tile: tile, target: target)
          }
          break
        }
      }
    }
    chapterEvents.fire(.timer, value: elapsed)
    if landedCount == requiredCount { complete() }
  }

  private func lock(tile: MeteorTile, target: MeteorTarget) {
    guard !tile.isLocked else { return }
    tile.isLocked = true
    target.isFilled = true
    landedCount += 1
    chapterEvents.fire(.firstLanding, value: Double(landedCount))
    if landedCount * 2 >= requiredCount {
      chapterEvents.fire(.halfLanded, value: Double(landedCount))
    }
    coordinator.tileLanded()
    tile.physicsBody?.isDynamic = false
    if let plate = pressurePlates.first, abs(target.position.x - plate.position.x) < 46 {
      plate.press()
    }
    Soundscape.shared.play(.targetLock)
    HapticFeedback.shared.lock()
    OrbitParticleFactory.landingBurst(at: target.position, color: Theme.mint, in: planet)
    tile.run(
      SKAction.group([
        SKAction.move(to: target.position, duration: 0.18),
        SKAction.scale(to: 1.08, duration: 0.18),
      ]))
    target.pulse()
    onEvent?(.hudUpdate)
  }

  private func complete() {
    guard !failed else { return }
    failed = true
    let recommended = level.recommendedTurns
    let rating = rotationCount <= recommended ? 3 : rotationCount <= recommended + 2 ? 2 : 1
    PlayerProfileStore.shared.recordSuccess()
    PlayerProfileStore.shared.recordPlaytime(elapsed)
    PlayerProfileStore.shared.recordLanding(mechanic: novelRule.primary)
    let ghost = ghostRecorder.finish(
      level: levelIndex, rating: rating, rotations: rotationCount, score: novelRuntime.points)
    GhostLibrary.shared.save(ghost)
    ExpandedAchievementStore.shared.advance("ghost-author")
    ExpandedAchievementStore.shared.advance("relic-collector", by: RelicStore.shared.owned.count)
    OrbitEconomy.shared.reward(level: levelIndex, rating: rating, points: novelRuntime.points)
    OrbitEconomy.shared.addShards(novelRuntime.shardsCollected)
    ExpeditionStore.shared.record(world: levelIndex / 15, stars: rating, score: novelRuntime.points)
    RelicStore.shared.unlock(RelicCatalog.relicID(for: levelIndex))
    chapterEvents.fire(.allLanded, value: 1)
    coordinator.end()
    AccessibilityAnnouncer.shared.complete(stars: rating)
    onEvent?(.complete(rating))
  }

  func rotate(by delta: CGFloat) {
    guard !failed else { return }
    angle += delta
    rotationCount += 1
    PlayerProfileStore.shared.recordRotation()
    novelRuntime.rotate(to: angle)
    if RelicStore.shared.equipped == .compass && rotationCount == 1 {
      novelStatus = "COMPASS: FREE ALIGNMENT"
    }
    coordinator.rotate(angle: angle, count: rotationCount)
    Soundscape.shared.play(.rotate)
    HapticFeedback.shared.rotate()
    physicsWorld.gravity = CGVector(dx: sin(angle) * 4.2, dy: -cos(angle) * 4.2)
    let turn = SKAction.rotate(byAngle: delta, duration: 0.32)
    planet.run(turn)
    OrbitParticleFactory.rotateFlash(in: planet, color: level.palette.accent)
    ring.run(
      SKAction.sequence([
        SKAction.fadeAlpha(to: 0.65, duration: 0.1), SKAction.fadeAlpha(to: 1, duration: 0.28),
      ]))
    onEvent?(.hudUpdate)
  }

  private func handleNovelEvent(_ event: NovelRuntimeEvent) {
    switch event {
    case .snapshot(let snapshot):
      novelStatus = "\(novelRule.headline)   •   \(snapshot.points) PTS"
      onEvent?(.hudUpdate)
    case .warning(let warning):
      novelStatus = warning
      Soundscape.shared.play(.button)
      onEvent?(.hudUpdate)
    case .shardCollected(let current, let total):
      if current <= starShards.count { starShards[current - 1].collect() }
      novelStatus = "SHARDS \(current)/\(total)"
      OrbitParticleFactory.landingBurst(at: .zero, color: novelRule.primary.tint, in: planet)
      onEvent?(.hudUpdate)
    case .gateChanged(let open):
      pulseGates.forEach { $0.setOpen(open) }
      novelStatus = open ? "PULSE GATE OPEN" : "PULSE GATE CLOSED"
      onEvent?(.hudUpdate)
    case .sequenceProgress(let current, let total):
      novelStatus = "CONSTELLATION \(current)/\(total)"
      onEvent?(.hudUpdate)
    case .escortDamaged(let integrity):
      escortSatellite?.damage(to: max(0, 100 - integrity))
      novelStatus = "ESCORT \(integrity)%"
      onEvent?(.hudUpdate)
    case .escortLost:
      novelStatus = "ESCORT LOST"
      onEvent?(.hudUpdate)
    case .barrierMoved(let index, let point):
      if index < movingBarriers.count {
        movingBarriers[index].move(to: point)
        movingBarriers[index].flash()
      }
    case .echoTriggered:
      echoIndicator.show()
      Soundscape.shared.play(.rotate)
    case .relicActivated(let relic):
      novelStatus = "RELIC: \(relic.title)"
      onEvent?(.hudUpdate)
    case .bonus(let points, let label):
      novelStatus = "\(label)  +\(points)"
      onEvent?(.hudUpdate)
    case .invalidLanding:
      novelStatus = "WRONG CONSTELLATION ORDER"
      onEvent?(.hudUpdate)
    }
  }

  func togglePause() {
    isScenePaused.toggle()
    self.isPaused = isScenePaused
    onEvent?(.hudUpdate)
  }

  override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
    lastTouch = touches.first?.location(in: self)
  }
  override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
    guard let start = lastTouch, let end = touches.first?.location(in: self) else { return }
    let dx = end.x - start.x
    if abs(dx) > 45 { rotate(by: dx > 0 ? .pi / 2 : -.pi / 2) }
    lastTouch = nil
  }

  func didBegin(_ contact: SKPhysicsContact) {
    let first = contact.bodyA.node as? MeteorTile ?? contact.bodyB.node as? MeteorTile
    if let tile = first, contact.bodyA.categoryBitMask == 4 || contact.bodyB.categoryBitMask == 4 {
      tile.physicsBody?.velocity.dy += 40
      bumperWasUsed = true
      coordinator.bumperHit()
      Soundscape.shared.play(.tileBounce)
      HapticFeedback.shared.bounce()
    }
  }
}

private final class MeteorTile: SKShapeNode {
  let kind: TileKind
  let index: Int
  var isLocked = false
  init(kind: TileKind, index: Int) {
    self.kind = kind
    self.index = index
    super.init()
    path =
      UIBezierPath(roundedRect: CGRect(x: -15, y: -20, width: 30, height: 40), cornerRadius: 5)
      .cgPath
    fillColor = UIColor(red: 0.93, green: 0.86, blue: 0.68, alpha: 1)
    strokeColor = UIColor(red: 0.60, green: 0.48, blue: 0.26, alpha: 1)
    lineWidth = 1.5
    let label = SKLabelNode(fontNamed: "Menlo-Bold")
    label.text =
      kind == .redDragon
      ? "中"
      : kind == .greenDragon ? "發" : kind == .whiteDragon ? "白" : kind == .oneBamboo ? "❖" : "二"
    label.fontSize = kind == .oneBamboo ? 16 : 18
    label.fontColor =
      kind == .greenDragon
      ? UIColor(red: 0.1, green: 0.48, blue: 0.30, alpha: 1)
      : kind == .redDragon ? Theme.coral : UIColor(red: 0.16, green: 0.24, blue: 0.30, alpha: 1)
    label.verticalAlignmentMode = .center
    addChild(label)
  }
  required init?(coder aDecoder: NSCoder) { fatalError() }
}

private final class MeteorTarget: SKNode {
  let kind: TileKind
  var isFilled = false
  init(kind: TileKind, position: CGPoint) {
    self.kind = kind
    super.init()
    self.position = position
    // Targets must read as the destination for their matching tile at a glance.
    // The first level uses a red dragon, so a generic mint target made the goal
    // almost invisible against the planet. Keep the mint HUD language, but use
    // the tile's accent color for the in-world target beacon.
    let accent = Self.accentColor(for: kind)
    let glow = SKShapeNode(circleOfRadius: 31)
    glow.fillColor = accent.withAlphaComponent(0.08)
    glow.strokeColor = accent.withAlphaComponent(0.22)
    glow.lineWidth = 2
    glow.zPosition = -1
    addChild(glow)
    let outer = SKShapeNode(circleOfRadius: 24)
    outer.fillColor = accent.withAlphaComponent(0.22)
    outer.strokeColor = accent.withAlphaComponent(0.95)
    outer.lineWidth = 3
    addChild(outer)
    let label = SKLabelNode(fontNamed: "Menlo-Bold")
    label.text = "TARGET  \(Self.glyph(for: kind))"
    label.fontSize = 8
    label.fontColor = accent
    label.position = CGPoint(x: 0, y: -35)
    label.horizontalAlignmentMode = .center
    addChild(label)
    let dot = SKShapeNode(circleOfRadius: 8)
    dot.fillColor = accent.withAlphaComponent(0.28)
    dot.strokeColor = .white.withAlphaComponent(0.92)
    dot.lineWidth = 1.5
    addChild(dot)
    let pulse = SKAction.sequence([
      SKAction.scale(to: 1.10, duration: 0.65),
      SKAction.scale(to: 0.94, duration: 0.65),
    ])
    glow.run(SKAction.repeatForever(pulse))
  }
  required init?(coder aDecoder: NSCoder) { fatalError() }
  func pulse() {
    run(
      SKAction.sequence([
        SKAction.scale(to: 1.22, duration: 0.15), SKAction.scale(to: 1, duration: 0.24),
      ]))
  }

  private static func glyph(for kind: TileKind) -> String {
    switch kind {
    case .redDragon: return "中"
    case .greenDragon: return "發"
    case .whiteDragon: return "白"
    case .oneBamboo: return "❖"
    case .twoCharacter: return "二"
    }
  }

  private static func accentColor(for kind: TileKind) -> UIColor {
    switch kind {
    case .redDragon: return Theme.coral
    case .greenDragon: return UIColor(red: 0.28, green: 0.95, blue: 0.55, alpha: 1)
    case .whiteDragon: return UIColor(red: 0.82, green: 0.90, blue: 1.0, alpha: 1)
    case .oneBamboo: return Theme.gold
    case .twoCharacter: return UIColor(red: 0.72, green: 0.56, blue: 1.0, alpha: 1)
    }
  }
}
