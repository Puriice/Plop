//
//  Duration+TimeInterval.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 29/11/2569 BE.
//
import Foundation

extension Duration {
    var timeInterval: TimeInterval {
        TimeInterval(components.seconds) + (Double(components.attoseconds) / 1e18)
    }
}
