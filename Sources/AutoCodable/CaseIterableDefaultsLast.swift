//
//  CaseIterableDefaultsLast.swift
//  AutoCodable
//
//  Created by sun on 2024/6/18.
//

import Foundation

public protocol CaseIterableDefaultsLast: Codable & CaseIterable & RawRepresentable
where RawValue: Decodable, AllCases: BidirectionalCollection {}
