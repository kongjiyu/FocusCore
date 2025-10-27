//
//  CoreDataStack.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import CoreData
import Combine

/// Manages CoreData persistent container and contexts
final class CoreDataStack {
    
    // MARK: - Singleton
    
    static let shared = CoreDataStack()
    
    // MARK: - Properties
    
    let persistentContainer: NSPersistentContainer
    
    var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    // MARK: - Initialization
    
    private init() {
        persistentContainer = NSPersistentContainer(name: "FocusCore")
        
        // Configure for testing environment
        #if DEBUG
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            Logger.debug("Using in-memory store for testing", category: "Data")
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            persistentContainer.persistentStoreDescriptions = [description]
        }
        #endif
        
        // Load persistent stores
        persistentContainer.loadPersistentStores { description, error in
            if let error = error {
                Logger.error("CoreData failed to load: \(error.localizedDescription)", category: "Data")
                fatalError("Failed to load CoreData stack: \(error)")
            }
            Logger.info("CoreData store loaded: \(description.type)", category: "Data")
        }
        
        // Configure view context
        viewContext.automaticallyMergesChangesFromParent = true
        viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        Logger.info("CoreDataStack initialized successfully", category: "Data")
    }
    
    // MARK: - Public Methods
    
    /// Saves the view context if it has changes
    func saveContext() {
        guard viewContext.hasChanges else {
            Logger.debug("No changes to save in context", category: "Data")
            return
        }
        
        do {
            try viewContext.save()
            Logger.debug("Context saved successfully", category: "Data")
        } catch {
            Logger.error("Failed to save context: \(error.localizedDescription)", category: "Data")
            // In production, you might want to handle this more gracefully
            // For now, we log and continue
        }
    }
    
    /// Creates a new background context for performing operations off the main thread
    /// - Returns: A new background managed object context
    func newBackgroundContext() -> NSManagedObjectContext {
        let context = persistentContainer.newBackgroundContext()
        context.automaticallyMergesChangesFromParent = true
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return context
    }
    
    /// Performs a task on a background context
    /// - Parameter block: The block to execute with the background context
    func performBackgroundTask(_ block: @escaping (NSManagedObjectContext) -> Void) {
        persistentContainer.performBackgroundTask { context in
            context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
            block(context)
        }
    }
    
    // MARK: - Batch Operations
    
    /// Deletes all data from all entities (use with caution!)
    func deleteAllData() {
        let entityNames = persistentContainer.managedObjectModel.entities.compactMap { $0.name }
        
        performBackgroundTask { context in
            entityNames.forEach { entityName in
                let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
                
                do {
                    // Use regular delete instead of batch delete for in-memory store compatibility
                    if let objects = try context.fetch(fetchRequest) as? [NSManagedObject] {
                        objects.forEach { context.delete($0) }
                    }
                    Logger.info("Deleted all data from \(entityName)", category: "Data")
                } catch {
                    Logger.error("Failed to delete \(entityName): \(error)", category: "Data")
                }
            }
            
            do {
                try context.save()
                Logger.info("All data deleted successfully", category: "Data")
            } catch {
                Logger.error("Failed to save after delete: \(error)", category: "Data")
            }
        }
    }
}
