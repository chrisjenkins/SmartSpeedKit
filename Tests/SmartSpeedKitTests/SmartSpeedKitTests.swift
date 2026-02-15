//
//  SmartSpeedKitTests.swift
//  SmartSpeedKit
//
//  Created by Chris Jenkins on 15/02/2026.
//

import Testing

@testable import SmartSpeedKit

struct SmartSpeedKitTests {

    @Test
    func gapEncodingRoundTrip() throws {
        let analysis = SmartSpeedAnalysis(
            duration: 60,
            gaps: [.init(start: 1, end: 2)]
        )

        let data = try JSONEncoder().encode(analysis)
        let decoded = try JSONDecoder().decode(SmartSpeedAnalysis.self, from: data)

        #expect(decoded == analysis)
    }
}
