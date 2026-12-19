// Open .command/.tool files and command-line programs in Ghostty instead of Terminal.
// Run: swift macos/default-terminal.swift   (install.sh does this on the Mac)
// ssh:// links stay with Terminal, because Ghostty does not handle them.
import AppKit
import UniformTypeIdentifiers

let ws = NSWorkspace.shared
guard let ghostty = ws.urlForApplication(withBundleIdentifier: "com.mitchellh.ghostty") else {
  print("Ghostty is not installed"); exit(1)
}
for id in ["com.apple.terminal.shell-script", "public.unix-executable"] {
  guard let type = UTType(id) else { continue }
  var done = false
  ws.setDefaultApplication(at: ghostty, toOpen: type) { error in
    if let error { print("\(id): \(error.localizedDescription)") }
    DispatchQueue.main.async { done = true }
  }
  // macOS may ask you to confirm, so wait up to a minute for each type.
  let limit = Date().addingTimeInterval(60)
  while !done && Date() < limit { RunLoop.main.run(until: Date().addingTimeInterval(0.2)) }
  print("\(id) -> \(ws.urlForApplication(toOpen: type)?.lastPathComponent ?? "none")")
}
