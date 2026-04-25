//
//  CategoryEntity+CoreDataProperties.swift
//  TaskTracker
//
//  Created by Ground 4 on 13/03/26.
//
//

public import Foundation
public import CoreData


public typealias CategoryEntityCoreDataPropertiesSet = NSSet

extension CategoryEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CategoryEntity> {
        return NSFetchRequest<CategoryEntity>(entityName: "CategoryEntity")
    }

    @NSManaged public var color: String
    @NSManaged public var name: String
    @NSManaged public var categoryid: String
    @NSManaged public var taskCount: Int64

}

extension CategoryEntity : Identifiable {

}
