import CoreGraphics
import Testing
@testable import SweepCore

/// Some windows do not take the size they are given (System Settings has one width, Calculator one size).
/// They keep their own size and go to the side of the screen that the snap names.
@Suite struct FixedSizeWindowTests {
    private let visible = CGRect(x: 0, y: 33, width: 1512, height: 884)

    private func place(_ size: CGSize, _ target: SnapTarget, settings: SweepSettings = SweepSettings()) -> CGRect {
        SnapLayout.place(size: size, in: SnapLayout.frame(for: target, in: visible, settings: settings), within: visible)
    }

    @Test func aWindowThatTookTheSizeStaysInItsCell() {
        for target in [SnapTarget.leftHalf, .rightHalf, .topHalf, .bottomRight, .centerThird, .maximize, .almostMaximize] {
            let cell = SnapLayout.frame(for: target, in: visible)
            #expect(SnapLayout.place(size: cell.size, in: cell, within: visible) == cell)
        }
    }

    @Test func smallWindowTouchesTheNamedSides() {
        let size = CGSize(width: 230, height: 408)
        #expect(place(size, .topLeft).origin == CGPoint(x: 0, y: 33))
        #expect(place(size, .topRight).origin == CGPoint(x: 1512 - 230, y: 33))
        #expect(place(size, .bottomLeft).origin == CGPoint(x: 0, y: 917 - 408))
        #expect(place(size, .bottomRight).origin == CGPoint(x: 1512 - 230, y: 917 - 408))
    }

    @Test func smallWindowIsCenteredAlongTheOtherAxis() {
        let size = CGSize(width: 230, height: 408)
        #expect(place(size, .rightHalf) == CGRect(x: 1282, y: 271, width: 230, height: 408))
        #expect(place(size, .bottomHalf) == CGRect(x: 641, y: 509, width: 230, height: 408))
        #expect(place(size, .maximize) == CGRect(x: 641, y: 271, width: 230, height: 408))
        #expect(place(size, .centerThird) == CGRect(x: 641, y: 271, width: 230, height: 408))
    }

    @Test func tooLargeWindowStaysOnTheScreen() {
        // 740 wide and at least 507 high.
        #expect(place(CGSize(width: 740, height: 883), .rightThird).maxX == 1512)
        #expect(place(CGSize(width: 740, height: 507), .bottomRight) == CGRect(x: 772, y: 410, width: 740, height: 507))
        #expect(place(CGSize(width: 740, height: 883), .leftThird).minX == 0)
        #expect(place(CGSize(width: 740, height: 883), .centerThird).minX == 386)
    }

    @Test func windowLargerThanTheScreenKeepsItsTitlebarVisible() {
        let r = place(CGSize(width: 1600, height: 1000), .bottomRight)
        #expect(r.origin == visible.origin)
    }

    /// Terminal windows end on a whole line of text, so they are a little short: the titlebar stays at the top.
    @Test func aFewMissingPointsDoNotMoveACenteredWindow() {
        #expect(place(CGSize(width: 1505, height: 870), .maximize).origin == visible.origin)
        #expect(place(CGSize(width: 756, height: 870), .leftHalf).origin == visible.origin)
    }

    @Test func gridGapAtTheScreenEdgeIsKept() {
        var s = SweepSettings()
        s.gridSpacing = 10
        s.gridIncludesScreenEdges = true
        let size = CGSize(width: 230, height: 300)
        #expect(place(size, .topLeft, settings: s).origin == CGPoint(x: 10, y: 43))
        #expect(place(size, .bottomRight, settings: s).origin == CGPoint(x: 1512 - 10 - 230, y: 917 - 10 - 300))
    }

    /// A move to a smaller screen scales the frame. A window that keeps its size must still fit.
    @Test func screenMoveKeepsAFixedWindowOnTheNewScreen() {
        let big = CGRect(x: 1512, y: -98, width: 1920, height: 1080)
        let window = CGRect(x: big.maxX - 740, y: 100, width: 740, height: 600)
        let moved = ScreenLayout.move(frame: window, from: big, to: visible)
        let placed = SnapLayout.place(size: window.size, in: moved, within: visible)
        #expect(placed.maxX == visible.maxX)
        #expect(visible.contains(placed))
    }

    @Test func previewShowsTheWindowOnceTheSnapRan() {
        let window = CGRect(x: 1282, y: 271, width: 230, height: 408)
        let t = TooltipPlan.make(action: .snap(.rightHalf), windowFrame: window, visible: visible,
                                 settings: SweepSettings(), applied: true)
        #expect(t?.preview == window)
        #expect(t?.label == "Right half")
    }
}
