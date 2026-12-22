import Foundation
import SwiftUI
import Testing
@testable import SignupCards

struct CardDesignTests {
    @Test func designsFromTheFutureStillWork() throws {
        let json = #"{"headline":"Hi","description":"There","theme":"sepia","corners":7,"accentColor":null,"animation":"spin"}"#
        let design = try JSONDecoder().decode(CardDesign.self, from: Data(json.utf8))
        #expect(design.headline == "Hi")
        #expect(design.details == "There")
        #expect(design.theme == .auto)
        #expect(design.corners == .rounded)
        #expect(design.accentColor == CardDesign().accentColor)
    }

    @Test(arguments: ["", "#fff", "2563eb1", "#gggggg", "#+12345", "red"])
    func badColoursAreRejected(hex: String) {
        #expect(Color(hex: hex) == nil)
    }

    @Test(arguments: [("#2563eb", Color.white), ("#ffff00", .black), ("#ffffff", .black), ("#000000", .white)])
    func buttonTextIsReadable(hex: String, expected: Color) throws {
        #expect(try #require(Color(hex: hex)).readableText(in: EnvironmentValues()) == expected)
    }
}
