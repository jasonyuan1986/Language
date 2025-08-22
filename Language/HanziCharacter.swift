//
//  HanziData.swift
//  Language
//
//  Created by John Yuan on 8/18/25.
//

import Foundation

struct HanziCharacter: Codable {
    let strokes: [String]
    let medians: [[[Int]]]
}
