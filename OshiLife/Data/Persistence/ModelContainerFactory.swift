import Foundation
import SwiftData

enum ModelContainerFactory {
    static func makePersistent() throws -> ModelContainer {
        let schema = Schema(versionedSchema: OshiLifeSchemaV3.self)

        if (try? FileManager.default.oshiLifeSharedContainerURL()) != nil {
            let sharedConfiguration = ModelConfiguration(
                SharedConstants.databaseName,
                schema: schema,
                allowsSave: true,
                groupContainer: .identifier(SharedConstants.appGroupIdentifier),
                cloudKitDatabase: .none
            )
            return try ModelContainer(
                for: schema,
                migrationPlan: OshiLifeMigrationPlan.self,
                configurations: [sharedConfiguration]
            )
        }

        // Fall back to a persistent local store in Application Support when the
        // App Group container is unavailable (e.g., unsigned simulator or local builds).
        let appSupportDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appending(path: "OshiLife", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: appSupportDir, withIntermediateDirectories: true)
        let storeURL = appSupportDir.appending(path: "\(SharedConstants.databaseName).store")
        let localConfiguration = ModelConfiguration(
            SharedConstants.databaseName,
            schema: schema,
            url: storeURL,
            allowsSave: true,
            cloudKitDatabase: .none
        )
        return try ModelContainer(
            for: schema,
            migrationPlan: OshiLifeMigrationPlan.self,
            configurations: [localConfiguration]
        )
    }

    static func makeInMemory() throws -> ModelContainer {
        let schema = Schema(versionedSchema: OshiLifeSchemaV3.self)
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: schema,
            migrationPlan: OshiLifeMigrationPlan.self,
            configurations: [configuration]
        )
    }
}
