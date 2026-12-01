import AppKit

private struct Candidate {
    let text: String
    let command: String

    init(_ text: String, _ command: String = "") {
        self.text = text
        self.command = command
    }
}

private enum Sample: Int {
    case chinese, math

    var code: String { self == .math ? "\\sub" : "shuxuefenxi" }

    var candidates: [Candidate] {
        switch self {
        case .math:
            return [Candidate("⊂", "\\subset"), Candidate("⊆", "\\subseteq"),
                    Candidate("⊊", "\\subsetneq"), Candidate("⊃", "\\supset"),
                    Candidate("⊇", "\\supseteq")]
        case .chinese:
            return [Candidate("数学分析"), Candidate("数学分"), Candidate("数学"),
                    Candidate("输血"), Candidate("鼠穴")]
        }
    }
}

private func label(_ value: String, font: NSFont, color: NSColor, frame: NSRect) -> NSTextField {
    let field = NSTextField(labelWithString: value)
    field.font = font
    field.textColor = color
    field.frame = frame
    field.lineBreakMode = .byClipping
    return field
}

private final class CandidatePanel: NSGlassEffectView {
    private static let rowHeight: CGFloat = 26
    private static let inset: CGFloat = 6

    init(sample: Sample, dark: Bool, material: NSGlassEffectView.Style) {
        let width: CGFloat = sample == .math ? 190 : 148
        let height = CGFloat(sample.candidates.count) * Self.rowHeight + 2 * Self.inset
        super.init(frame: NSRect(x: 0, y: 0, width: width, height: height))
        style = material
        cornerRadius = 13
        setAccessibilityLabel("候选窗")

        let rows = NSView(frame: bounds)
        let primary = dark ? NSColor(srgbRed: 0.96, green: 0.97, blue: 0.98, alpha: 1)
                           : NSColor(srgbRed: 0.11, green: 0.12, blue: 0.15, alpha: 1)
        let secondary = dark ? NSColor(srgbRed: 0.77, green: 0.80, blue: 0.85, alpha: 1)
                             : NSColor(srgbRed: 0.31, green: 0.34, blue: 0.39, alpha: 1)

        for (index, candidate) in sample.candidates.enumerated() {
            let y = height - Self.inset - CGFloat(index + 1) * Self.rowHeight
            if index == 1 {
                let highlight = NSView(frame: NSRect(x: 6, y: y + 1, width: width - 12, height: 24))
                highlight.wantsLayer = true
                highlight.layer?.cornerRadius = 7
                highlight.layer?.backgroundColor = NSColor.controlAccentColor
                    .withAlphaComponent(dark ? 0.34 : 0.20).cgColor
                rows.addSubview(highlight)
            }

            rows.addSubview(label(String(index + 1), font: .monospacedDigitSystemFont(ofSize: 10, weight: .medium),
                                  color: secondary, frame: NSRect(x: 15, y: y + 6, width: 14, height: 15)))
            rows.addSubview(label(candidate.text, font: .systemFont(ofSize: sample == .math ? 18 : 15),
                                  color: primary, frame: NSRect(x: 35, y: y + 3, width: width - 46, height: 21)))
            if !candidate.command.isEmpty {
                rows.addSubview(label(candidate.command, font: .monospacedSystemFont(ofSize: 11, weight: .regular),
                                      color: secondary, frame: NSRect(x: 68, y: y + 5, width: width - 81, height: 16)))
            }
        }
        contentView = rows
    }

    required init?(coder: NSCoder) { nil }
}

private final class Backdrop: NSView {
    private let dark: Bool
    private var samplePanel: CandidatePanel?

    init(frame: NSRect, dark: Bool) {
        self.dark = dark
        super.init(frame: frame)
        appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        wantsLayer = true
        layer?.cornerRadius = 12
        layer?.masksToBounds = true
    }

    required init?(coder: NSCoder) { nil }

    func show(_ sample: Sample, document: Bool, material: NSGlassEffectView.Style) {
        subviews.forEach { $0.removeFromSuperview() }
        layer?.backgroundColor = (dark ? NSColor(srgbRed: 0.08, green: 0.10, blue: 0.13, alpha: 1)
                                       : NSColor(srgbRed: 0.98, green: 0.98, blue: 0.99, alpha: 1)).cgColor
        let primary = dark ? NSColor(white: 0.91, alpha: 1) : NSColor(white: 0.15, alpha: 1)
        let muted = dark ? NSColor(white: 0.68, alpha: 1) : NSColor(white: 0.43, alpha: 1)
        let width = bounds.width - 50
        let inputY = bounds.height - 126

        if document {
            let title = sample == .math ? "实分析笔记" : "课程笔记"
            addSubview(label(title, font: .systemFont(ofSize: 20, weight: .semibold), color: primary,
                             frame: NSRect(x: 24, y: bounds.height - 59, width: width, height: 26)))
            let lead = sample == .math ? "设 (X, d) 为度量空间，A 为 X 的一个子集。"
                                       : "这一节整理连续性、一致连续和极限。"
            addSubview(label(lead, font: .systemFont(ofSize: 13), color: primary,
                             frame: NSRect(x: 24, y: bounds.height - 90, width: width, height: 18)))
            let lines = sample == .math ? ["若 x ∈ A 且 d(x, y) < δ，则 y 属于对应的邻域。",
                                          "∀ε > 0，∃δ > 0，使相关不等式成立。",
                                          "闭集包含它的全部极限点。",
                                          "在证明中先固定 ε，再选择 δ。"]
                                        : ["先复习实数的完备性，再比较几种等价表述。",
                                          "把定义、常用结论和反例各写成一条。",
                                          "最后回到例题，逐行检查条件。",
                                          "下节复习闭区间上的连续函数。"]
            for (index, line) in lines.enumerated() {
                addSubview(label(line, font: .systemFont(ofSize: 13), color: muted,
                                 frame: NSRect(x: 24, y: inputY - 34 - CGFloat(index) * 28,
                                               width: width, height: 18)))
            }
        }

        let composing = label(sample.code, font: .monospacedSystemFont(ofSize: 13, weight: .regular),
                              color: primary, frame: NSRect(x: 24, y: inputY, width: width, height: 18))
        addSubview(composing)
        let caret = NSView(frame: NSRect(x: 26 + CGFloat(sample.code.count) * 7.8, y: inputY + 1,
                                        width: 1.5, height: 15))
        caret.wantsLayer = true
        caret.layer?.backgroundColor = NSColor.controlAccentColor.cgColor
        addSubview(caret)

        let panel = CandidatePanel(sample: sample, dark: dark, material: material)
        panel.frame.origin = NSPoint(x: 24, y: inputY - panel.frame.height - 6)
        addSubview(panel)
        samplePanel = panel
    }

    func uses(_ material: NSGlassEffectView.Style) -> Bool {
        samplePanel?.style == material && samplePanel?.contentView != nil
    }
}

private final class Preview: NSWindowController {
    private let sampleControl = NSSegmentedControl(labels: ["中文", "数学"], trackingMode: .selectOne,
                                                    target: nil, action: nil)
    private let backgroundControl = NSSegmentedControl(labels: ["纯色背景", "正文背景"], trackingMode: .selectOne,
                                                        target: nil, action: nil)
    private let materialControl = NSSegmentedControl(labels: ["标准玻璃", "清透玻璃"], trackingMode: .selectOne,
                                                      target: nil, action: nil)
    private let previews: [Backdrop]

    init() {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 812, height: 418),
                              styleMask: [.titled, .closable, .miniaturizable],
                              backing: .buffered, defer: false)
        window.title = "Liquid Glass 候选预览"
        window.center()
        window.isReleasedWhenClosed = false
        let root = NSView(frame: NSRect(x: 0, y: 0, width: 812, height: 418))
        window.contentView = root
        previews = [Backdrop(frame: NSRect(x: 18, y: 17, width: 380, height: 318), dark: false),
                    Backdrop(frame: NSRect(x: 414, y: 17, width: 380, height: 318), dark: true)]
        super.init(window: window)

        sampleControl.frame = NSRect(x: 18, y: 369, width: 132, height: 25)
        sampleControl.selectedSegment = Sample.math.rawValue
        sampleControl.setAccessibilityLabel("候选类型")
        backgroundControl.frame = NSRect(x: 158, y: 369, width: 164, height: 25)
        backgroundControl.selectedSegment = 1
        backgroundControl.setAccessibilityLabel("候选背景")
        materialControl.frame = NSRect(x: 330, y: 369, width: 164, height: 25)
        materialControl.selectedSegment = 0
        materialControl.setAccessibilityLabel("玻璃材质")
        for control in [sampleControl, backgroundControl, materialControl] {
            control.target = self
            control.action = #selector(update)
            root.addSubview(control)
        }

        for (name, view) in zip(["浅色", "深色"], previews) {
            root.addSubview(label(name, font: .systemFont(ofSize: 12, weight: .medium), color: .secondaryLabelColor,
                                  frame: NSRect(x: view.frame.minX, y: 342, width: 100, height: 16)))
            root.addSubview(view)
        }
        update()
    }

    required init?(coder: NSCoder) { nil }

    @objc private func update() {
        let sample = Sample(rawValue: sampleControl.selectedSegment) ?? .math
        let material: NSGlassEffectView.Style = materialControl.selectedSegment == 1 ? .clear : .regular
        previews.forEach { $0.show(sample, document: backgroundControl.selectedSegment == 1, material: material) }
    }

    func verifyPreviews() {
        for sample in [Sample.chinese, .math] {
            for background in 0...1 {
                sampleControl.selectedSegment = sample.rawValue
                backgroundControl.selectedSegment = background
                for (segment, material) in [NSGlassEffectView.Style.regular, .clear].enumerated() {
                    materialControl.selectedSegment = segment
                    update()
                    precondition(previews.allSatisfy { $0.uses(material) })
                }
            }
        }
        print("Verified regular and clear glass on both appearances, samples and backgrounds.")
    }
}

private final class PreviewApp: NSObject, NSApplicationDelegate {
    private var preview: Preview?

    func applicationDidFinishLaunching(_ notification: Notification) {
        preview = Preview()
        preview?.showWindow(nil)
        NSApp.activate()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

let app = NSApplication.shared
if CommandLine.arguments.contains("--self-test") {
    Preview().verifyPreviews()
} else {
    let delegate = PreviewApp()
    app.setActivationPolicy(.regular)
    app.delegate = delegate
    app.run()
}
