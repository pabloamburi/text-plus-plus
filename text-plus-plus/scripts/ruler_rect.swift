import AppKit

class TestRuler: NSRulerView {
    override func drawHashMarksAndLabels(in rect: NSRect) {
        print("Ruler drawHashMarksAndLabels!")
        print("  self.frame:", frame)
        print("  self.bounds:", bounds)
        print("  rect passed in:", rect)
        super.drawHashMarksAndLabels(in: rect)
    }
}

@main
struct RulerRectTester {
    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.prohibited)

        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 850, height: 600), styleMask: [.titled, .resizable], backing: .buffered, defer: false)
        guard let contentView = window.contentView else { return }

        let sv = NSTextView.scrollableTextView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(sv)
        NSLayoutConstraint.activate([
            sv.topAnchor.constraint(equalTo: contentView.topAnchor),
            sv.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            sv.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            sv.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])

        let tv = sv.documentView as! NSTextView
        tv.string = "Text here"

        let ruler = TestRuler(scrollView: sv, orientation: .verticalRuler)
        ruler.clientView = tv
        sv.verticalRulerView = ruler
        sv.hasVerticalRuler = true
        sv.rulersVisible = true

        window.displayIfNeeded()
        let rep = contentView.bitmapImageRepForCachingDisplay(in: contentView.bounds)!
        contentView.cacheDisplay(in: contentView.bounds, to: rep)
    }
}

