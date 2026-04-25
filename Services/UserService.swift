//
//  UserService.swift
//  TaskTracker
//
//  Created by Ground 4 on 18/02/26.
//

import UIKit
import CoreData

class UserService {
    static let shared = UserService()
    
    private var context: NSManagedObjectContext {
           return (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
       }
    
// Save User
    func saveUser(name: String, email: String, password: String ) -> Bool {
        // check if email already exists
        if fetchUser(email: email) != nil {
            return false
        }
        let salt = PasswordHasher.generateSalt()
        let hashedPassword = PasswordHasher.hash(password:password, salt: salt)
         
        // creating user
        let user = UserEntity(context: context)
        user.uId = Int64(Date().timeIntervalSince1970)
        user.salt = salt
        user.createdAt = Date()
        user.updatedAt = Date()
        user.avatar = nil
        user.name = name
        user.email = email
        user.password = hashedPassword
        do {
            try context.save()
            print("Saved Hash:", hashedPassword)
            print("Saved Salt:", salt)
            print("Saved User:", user.uId)
            print("user created at:",user.createdAt ?? "khaali")
            print(user.updatedAt ?? "khaali")
            print(user.avatar ?? "khaali")
            print(user.name ?? "khaali")
            print(user.email as Any)
            print(user.password ?? "khaali")
            return true
            
        }
        catch {
            print("Saver error", error)
            return false
        }
 
    }
    func fetchUser(email: String) -> UserEntity? {
        //“Prepare a fetch query for UserEntity.”
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "email == %@", email)
        
        do {
            let result = try context.fetch(request)
            return result.first
        }
        catch {
            print("Fetch error", error)
            return nil
        }
    }
    
     func validateUser(email: String, password: String) -> Bool {
        guard let user = fetchUser(email: email) else {return false}
        let hashedInput = PasswordHasher.hash(password: password, salt: user.salt ?? "")
        return hashedInput == user.password
    }
    
}

