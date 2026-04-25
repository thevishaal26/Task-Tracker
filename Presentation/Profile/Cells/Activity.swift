//  Activity.swift
//  TaskTracker
//
//  Created by Ground 4 on 07/04/26.
//

import Foundation

struct Activity {
    let title: String   // taskName
    let time: String    // actionType
    
    static func from(_ log: TaskLog) -> Activity {
        return Activity(
            title: log.taskName,
            time: formatActionType(log.actionType)
        )
    }
    
    private static func formatActionType(_ actionType: String) -> String {
        switch actionType {
        case "taskCreated":     return "Task Created"
        case "taskDeleted":     return "Task Deleted"
        case "statusChanged":   return "Status Changed"
        case "titleChanged":    return "Title Changed"
        case "categoryChanged": return "Category Changed"
        case "duedateChanged":  return "Due Date Changed"
        case "notesChanged":    return "Notes Changed"
        default:                return actionType
        }
    }
}
