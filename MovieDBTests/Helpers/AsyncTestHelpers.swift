//
//  AsyncTestHelpers.swift
//  MovieDB
//
//  Created by Mohammad Azri Khairuddin on 03/07/26.
//

import Foundation

@MainActor
func waitUntil(_ condition: @autoclosure () -> Bool) async {
    for _ in 0..<1_000 where !condition() {
        await Task.yield()
    }
}
