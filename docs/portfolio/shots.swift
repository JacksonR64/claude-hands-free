// Portfolio screenshots: draws the app's real panel views with invented sessions. No microphone, IPC, speech or Claude usage.
// Run with: sh docs/portfolio/shots.sh
import Cocoa
import SwiftUI

func session(_ id: String, _ name: String, _ work: String, ready: Bool = false, phase: String = "idle", text: String = "", pending: [Request] = []) -> S {
    S(id: id, instance: "x", local: "", name: name, cwd: "/demo/" + id, phase: phase, work: work, ts: 0, startedAt: 0, i: 0, n: 0, text: text, ready: ready, pending: pending)
}
func thread(_ n: Int, _ name: String, _ text: String) -> ThreadItem {
    ThreadItem(projectID: "chan_example", threadID: "cmsg_example\(n)", project: "", thread: name, text: text, waiting: true, ts: 0, number: n)
}
func makeStore(_ sessions: [S], active: String) -> Store {
    let s = Store()
    s.aliases = [:]; s.all = sessions; s.activeID = active; s.activeInstance = "x"; s.notice = "Listening on this Mac. Speak to the selected session."
    s.audioDisplay = .both; s.allowInterruption = false; s.windowTrusted = true
    return s
}
func listen(_ s: Store, _ phase: MicrophonePhase, you: String = "", claude: String = "") {
    s.settings.voice = true; s.audioPhase = phase; s.userCaption = you; s.assistantCaption = claude
    s.audio = AudioSnapshot(ts: 0, lastBufferAt: 0, db: phase == .speaking ? -58 : -24, peakDB: -12, frames: 1, input: "Built-in microphone", state: "on")
    let wave = [0.1, 0.25, 0.5, 0.35, 0.7, 0.9, 0.6, 0.4, 0.75, 1, 0.8, 0.45, 0.3, 0.6, 0.85, 0.5, 0.25, 0.4, 0.65, 0.35, 0.2, 0.45, 0.3, 0.1]
    s.inputHistory = phase == .speaking ? wave.map { _ in 0 } : wave
}
struct Stage<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        HStack(alignment: .top, spacing: 36) { content }.padding(56)
            .background(LinearGradient(colors: [Color(red: 0.98, green: 0.80, blue: 0.64), Color(red: 0.87, green: 0.52, blue: 0.40), Color(red: 0.42, green: 0.30, blue: 0.46)], startPoint: .topLeading, endPoint: .bottomTrailing))
    }
}
func panel(_ s: Store) -> some View {
    Card(store: s).background(RoundedRectangle(cornerRadius: 17).fill(Color(nsColor: .windowBackgroundColor)))
        .clipShape(RoundedRectangle(cornerRadius: 17)).shadow(color: .black.opacity(0.35), radius: 22, y: 12)
}
var windows: [NSWindow] = []
func shoot<V: View>(_ name: String, dark: Bool = false, _ view: V, then: @escaping () -> Void) {
    let host = NSHostingView(rootView: view.environment(\.colorScheme, dark ? .dark : .light).fixedSize())
    let w = NSWindow(contentRect: NSRect(origin: .zero, size: host.fittingSize), styleMask: .borderless, backing: .buffered, defer: false)
    w.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
    w.contentView = host; w.orderBack(nil); windows.append(w)
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
        let size = host.bounds.size
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width * 2), pixelsHigh: Int(size.height * 2), bitsPerSample: 8, samplesPerPixel: 4,
                                   hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        rep.size = size; host.cacheDisplay(in: host.bounds, to: rep)
        try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: ProcessInfo.processInfo.environment["SHOTS_OUT"]! + "/\(name).png"))
        w.orderOut(nil); then()
    }
}

func panelSelfTests() {   // the app's main() calls this when built with -D TESTING
    NSApplication.shared.setActivationPolicy(.accessory)
    let question = Request(id: "q", kind: "question", question: "Which heading style should I use on the home page?", options: ["Large serif", "Compact sans"], detail: nil, tool: nil, multiSelect: false)
    let approval = Request(id: "p", kind: "permission", question: "Allow this command once?", options: nil, detail: "npm run test -- --watch=false", tool: "Bash", multiSelect: false)

    let ask = makeStore([session("web", "Website", "question", pending: [question]), session("app", "Mobile app", "working"), session("docs", "API docs", "idle", ready: true)], active: "web")
    listen(ask, .recognizing, you: "Go with the large serif", claude: "Website. Which heading style should I use on the home page?")
    let approve = makeStore([session("web", "Website", "working"), session("app", "Mobile app", "permission", pending: [approval]), session("docs", "API docs", "idle", ready: true)], active: "app")
    listen(approve, .input, claude: "Mobile app wants to run a command. Say approve action or deny action.")
    let send = makeStore([session("web", "Website", "working"), session("app", "Mobile app", "working"), session("docs", "API docs", "idle", ready: true)], active: "docs")
    listen(send, .input, you: "Add an example for the search endpoint, then check the links", claude: "API docs is ready for a follow-up.")
    send.sendEndsAt = Date().timeIntervalSince1970 * 1000 + 6000
    let waiting = makeStore([session("web", "Website", "working"), session("docs", "API docs", "idle", ready: true)], active: "web")
    listen(waiting, .input, you: "Who's waiting?", claude: "Number one, Plan the spring launch. Number two, Fix the sign-up form.")
    waiting.book.items = [thread(1, "Plan the spring launch", "Two dates work. Which one do you want?"), thread(2, "Fix the sign-up form", "The fix is ready for you to look at.")]

    shoot("1-answer-by-voice", Stage { panel(ask) }) {
        shoot("2-approve-by-voice", dark: true, Stage { panel(approve) }) {
            send.sendEndsAt = Date().timeIntervalSince1970 * 1000 + 4500
            shoot("3-send-countdown", Stage { panel(send) }) {
                shoot("4-waiting-list", dark: true, Stage { panel(waiting) }) {
                    send.sendEndsAt = Date().timeIntervalSince1970 * 1000 + 4500
                    shoot("0-overview", Stage { panel(ask); panel(send); panel(waiting) }) { exit(0) }
                }
            }
        }
    }
    NSApplication.shared.run()
}
