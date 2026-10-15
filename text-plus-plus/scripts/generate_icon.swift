import AppKit

func renderIcon(size: CGFloat) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()

    let bounds = NSRect(x: 0, y: 0, width: size, height: size)

    // macOS standard icon squircle padding (~10% inset)
    let inset = size * 0.08
    let iconRect = bounds.insetBy(dx: inset, dy: inset)
    let cornerRadius = iconRect.width * 0.224 // macOS standard corner ratio
    let clipPath = NSBezierPath(roundedRect: iconRect, xRadius: cornerRadius, yRadius: cornerRadius)

    NSGraphicsContext.current?.saveGraphicsState()
    clipPath.addClip()

    // Gradient background: deep slate to modern dark purple/cyan
    let gradient = NSGradient(
        starting: NSColor(red: 0.11, green: 0.12, blue: 0.16, alpha: 1.0),
        ending: NSColor(red: 0.18, green: 0.20, blue: 0.28, alpha: 1.0)
    )
    gradient?.draw(in: iconRect, angle: -45)

    // Inner subtle border
    NSColor(white: 1.0, alpha: 0.12).setStroke()
    clipPath.lineWidth = size * 0.015
    clipPath.stroke()

    // Stylized "T++" monogram
    let text = "T++"
    let fontSize = size * 0.38
    let font = NSFont.systemFont(ofSize: fontSize, weight: .heavy)
    let textColor = NSColor(red: 0.35, green: 0.78, blue: 0.98, alpha: 1.0) // Apple cyan

    let paragraphStyle = NSMutableParagraphStyle()
    paragraphStyle.alignment = .center

    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: textColor,
        .paragraphStyle: paragraphStyle
    ]

    let textSize = (text as NSString).size(withAttributes: attrs)
    let textRect = NSRect(
        x: (size - textSize.width) / 2.0,
        y: (size - textSize.height) / 2.0 - (size * 0.02),
        width: textSize.width,
        height: textSize.height
    )

    (text as NSString).draw(in: textRect, withAttributes: attrs)

    // Accent line underneath
    let lineRect = NSRect(
        x: textRect.minX + (textRect.width * 0.1),
        y: textRect.minY - (size * 0.04),
        width: textRect.width * 0.8,
        height: max(2, size * 0.02)
    )
    let linePath = NSBezierPath(roundedRect: lineRect, xRadius: lineRect.height / 2, yRadius: lineRect.height / 2)
    NSColor(red: 0.20, green: 0.85, blue: 0.60, alpha: 1.0).setFill() // mint accent
    linePath.fill()

    NSGraphicsContext.current?.restoreGraphicsState()
    image.unlockFocus()

    return image
}

let iconsetDir = "/tmp/TextPlusPlus.iconset"
try? FileManager.default.removeItem(atPath: iconsetDir)
try? FileManager.default.createDirectory(atPath: iconsetDir, withIntermediateDirectories: true)

let sizes: [(String, CGFloat)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (name, dimension) in sizes {
    let img = renderIcon(size: dimension)
    guard let tiff = img.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiff),
          let png = bitmap.representation(using: .png, properties: [:]) else {
        continue
    }
    let url = URL(fileURLWithPath: "\(iconsetDir)/\(name)")
    try? png.write(to: url)
}

print("Iconset generated in \(iconsetDir)")

