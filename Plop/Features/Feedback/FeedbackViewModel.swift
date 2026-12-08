//
//  FeedbackViewModel.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 24/11/2569 BE.
//

import Foundation
import SwiftData

@Observable
final class FeedbackViewModel {
    
    private var session: Session
    private var feel: Feel
    private var type: Bristol
    
    
    var draft: Bool {
        session.draft 
    }
    
    var duration: String {
        Duration.seconds(session.duration).formatted(.units(
            allowed: [.hours, .minutes, .seconds],
            width: .narrow
        ))
    }
    
    var timeline: String {
        "\(session.startedAt.formatted(.dateTime.hour().minute())) to \(session.endedAt.formatted(.dateTime.hour().minute()))"
    }
    
    var bristolType: String {
        type.Description()
    }
    
    var note: String
    
    init(session initial: Session?) {
        let session = initial ?? Session(startedAt: .now, endedAt: .now)
        
        self.session = session
        self.feel = session.feel
        self.type = session.bristolType
        self.note = session.note
    }
    
    func isSelect(_ feel: Feel) -> Bool {
        return feel == self.feel
    }
    
    func setFeel(_ feel: Feel) {
        self.feel = feel
    }

    func isSelect(_ type: Bristol) -> Bool {
        return type == self.type
    }
    
    func setType(_ type: Bristol) {
        self.type = type
    }
    
    func save() {
        session.bristolType = type
        session.feel = feel
        session.note = note
    }
    
    func insert(context: ModelContext) {
        guard session.draft else { return }
        
        session.draft = false
        context.insert(session)
    }
}
