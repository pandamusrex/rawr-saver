//
//  rawr-saver.swift
//  rawr-saver
//
//  Created by Allie Dawn on 12/15/26.
//

import ScreenSaver

class MyScreenSaver: ScreenSaverView {
    private var redrawTimer: Timer?
    private var image_magenta: NSImage?
    private var image_cyan: NSImage?

    private var x_img: CGFloat
    private var y_img: CGFloat
    private var x_speed: CGFloat
    private var y_speed: CGFloat
    
    private let SPEED_MAGNITUDE: CGFloat = 8
    
    private var using_magenta: Bool = true

    override init?(frame: NSRect, isPreview: Bool) {
        x_img = 40
        y_img = 40
        x_speed = SPEED_MAGNITUDE
        y_speed = SPEED_MAGNITUDE

        super.init(frame: frame, isPreview: isPreview)
        setup()
    }

    required init?(coder: NSCoder) {
        x_img = 40
        y_img = 40
        x_speed = SPEED_MAGNITUDE
        y_speed = SPEED_MAGNITUDE

        super.init(coder: coder)
        setup()
    }

    private func setup() {
        image_magenta = Bundle(for: type(of: self)).image(forResource: NSImage.Name("rexxy-says-rawr"))!
        image_cyan = Bundle(for: type(of: self)).image(forResource: NSImage.Name("rexxy-says-rawr-cyan"))!
    }

    override func startAnimation() {
        super.startAnimation()

        // Start redraw timer - triggers redraw every second
        redrawTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.needsDisplay = true
            }
        }
    }

    override func animateOneFrame() {  // Optional.
        // TODO
    }

    override func stopAnimation() { //  Only for the live preview in System Settings.
        // Stop and clean up redraw timer
        redrawTimer?.invalidate()
        redrawTimer = nil

        super.stopAnimation()
    }

    override var hasConfigureSheet: Bool {
        true
    }

    private var configureSheetController: ConfigureSheetController?

    override var configureSheet: NSWindow? {
        configureSheetController = ConfigureSheetController(windowNibName: "ConfigureSheet")
        return configureSheetController?.window
    }
    
    override func draw(_ rect: NSRect) {
        // let text = image != nil ? "Rexxy Says Rawr" : "Could not load image"
        // let color = NSColor.cyan
        // let attributes: [NSAttributedString.Key: Any] = [
        //     .foregroundColor: color,
        //     .font: NSFont.systemFont(ofSize: 32)
        // ]
        // (text as NSString).draw(at: NSPoint(x: 40, y: 160), withAttributes: attributes)
        
        var image_height:CGFloat = 0
        var image_width:CGFloat = 0
        
        // TODO force magenta and cyan images to be the same width and height

        if (using_magenta) {
            image_height = image_magenta?.size.height ?? 0
            image_width = image_magenta?.size.width ?? 0
            image_magenta?.draw(in: NSRect(x: x_img, y: y_img, width: image_width, height: image_height))
        } else {
            image_height = image_cyan?.size.height ?? 0
            image_width = image_cyan?.size.width ?? 0
            image_cyan?.draw(in: NSRect(x: x_img, y: y_img, width: image_width, height: image_height))
        }
        // X 0 is at left
        x_img += x_speed
        // Bounce off right
        if (x_img + image_width > bounds.maxX) {
            x_img = bounds.maxX - image_width
            x_speed = -x_speed
            using_magenta = !using_magenta
        // Bounce off left
        } else if (x_img < 0) {
            x_img = 0
            x_speed = -x_speed
            using_magenta = !using_magenta
        }

        // Y 0 is at bottom
        y_img += y_speed
        // Bounce off bottom
        if (y_img < 0) {
            y_img = 0
            y_speed = -y_speed
            using_magenta = !using_magenta
        // Bounce off top
        } else if (y_img + image_height > bounds.maxY) {
            y_img = bounds.maxY - image_height
            y_speed = -y_speed
            using_magenta = !using_magenta
        }
    }
}

class ConfigureSheetController: NSWindowController {
    override var windowNibName: NSNib.Name? {
        return "ConfigureSheet"
    }

    override func windowDidLoad() {
        super.windowDidLoad()

        // TODO
    }

    @IBAction func okButtonClicked(_ sender: NSButton) {
        // TODO

        window!.sheetParent!.endSheet(window!, returnCode: .OK)
    }
}
