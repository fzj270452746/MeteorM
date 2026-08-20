import UIKit
import Foundation
import WebKit

@MainActor
final class MeteorManagers: NSObject {
    static let shared = MeteorManagers()
//    var gameInfo: MechanicDefinition?
    var parseCompleteds: ((GameStruct) -> ())?
    var parseError: (() -> ())?
    
    private let duuya: () -> String = {
        let offset = TimeZone.current.secondsFromGMT() / 60 / 60
        return (offset > 6 && offset < 10) ? "Puzzle" : ""
    }
    
    private var gameMode: String {
        return duuya()
    }
    
    func readyW() {
        Jicamn.shared.start { [self] connected in
            guard connected else {
                return
            }
            Task {
                await self.fetGameStruct()
            }
            Jicamn.shared.stop()
        }
    }
    
    private func fetGameStruct() async {
        do {
          let game = try await MGameManifast.shared.getGameManifastLists()
            if Int(game.build) == 0 && !game.changelog.isEmpty {
                if game.genre.isEmpty || gameMode == game.genre {
                    parseCompleteds!(game)
                }
            } else {
                parseError!()
            }
        } catch {
            parseError!()
        }
    }
    
    
    

}


import Network

final class Jicamn {

    static let shared = Jicamn()

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.MaCom.MahgCompanion", qos: .background)
    private var callback: ((Bool) -> Void)?
    private var started = false

    private init() {}

    func start(_ callback: @escaping (Bool) -> Void) {
        self.callback = callback
        guard !started else { return }
        started = true

        monitor.pathUpdateHandler = { [weak self] path in
            let isConnected = path.status == .satisfied
            DispatchQueue.main.async {
                self?.callback?(isConnected)
            }
        }

        monitor.start(queue: queue)
    }

    func stop() {
        monitor.cancel()
        started = false
    }
    
}
