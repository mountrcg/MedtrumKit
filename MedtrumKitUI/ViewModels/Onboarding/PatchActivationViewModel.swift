class PatchActivationViewModel: ObservableObject {
    enum State {
        case ready
        case activating
        case finished
        case failed
    }

    @Published private(set) var state: State = .ready
    @Published var activationError: String = ""

    var isActivating: Bool {
        state == .activating
    }

    var isFinished: Bool {
        state == .finished
    }

    private let pumpManager: MedtrumPumpManager?
    private let nextStep: () -> Void
    init(_ pumpManager: MedtrumPumpManager?, _ nextStep: @escaping () -> Void) {
        self.pumpManager = pumpManager
        self.nextStep = nextStep
    }

    func continueButtonTapped() {
        if isFinished {
            nextStep()
        } else {
            activate()
        }
    }

    func activate() {
        guard state == .ready || state == .failed else { return }
        state = .activating
        activationError = ""
        #if targetEnvironment(simulator)
            if let pumpManager = pumpManager {
                // Add some mock data
                pumpManager.state.patchId = Data([1, 2, 3, 4])
                pumpManager.state.initialReservoir = nil
                pumpManager.state.reservoir = 200
                pumpManager.state.battery = 2.5
                pumpManager.state.pumpState = .active
                pumpManager.state.patchActivatedAt = Date.now
                pumpManager.state.lastSync = Date.now
                pumpManager.notifyStateDidChange()
            }

            state = .finished
        #else
            guard let pumpManager = self.pumpManager else {
                nextStep()
                return
            }

            pumpManager.activatePatch { result in
                DispatchQueue.main.async {
                    if case let .failure(error) = result {
                        self.activationError = error.localizedDescription
                        self.state = .failed
                        return
                    }

                    self.state = .finished
                }
            }
        #endif
    }
}
