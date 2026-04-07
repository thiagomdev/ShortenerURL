//
//  ShortenerDTOLink.swift
//  ShortenerURL
//
//  Created by Thiago Monteiro on 3/3/26.
//

import SwiftUI

struct ShortenerDTOLink: Identifiable, Equatable {
    let id: String
    var originalURL: URL
    let shortURL: URL
    let createdAt: Date
}
