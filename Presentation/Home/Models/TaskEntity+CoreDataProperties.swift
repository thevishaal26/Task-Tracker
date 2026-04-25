//
//  TaskEntity+CoreDataProperties.swift
//  TaskTracker
//
//  Created by Ground 4 on 23/03/26.
//
//

public import Foundation
public import CoreData


public typealias TaskEntityCoreDataPropertiesSet = NSSet

extension TaskEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<TaskEntity> {
        return NSFetchRequest<TaskEntity>(entityName: "TaskEntity")
    }

    @NSManaged public var categoryid: String
    @NSManaged public var dueOn: String
    @NSManaged public var notes: String?
    @NSManaged public var remindOn: String?
    @NSManaged public var status: Int16
    @NSManaged public var taskid: String
    @NSManaged public var title: String
    @NSManaged public var remindFlag: Bool
    @NSManaged public var attachmentsData: Data?
}

extension TaskEntity : Identifiable {

}
