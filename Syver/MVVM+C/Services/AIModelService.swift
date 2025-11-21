//
//  AIModelService.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

/*
final class AIModelService {
    private let client: APIClient // Twój HTTP client
    private let context: ModelContext

    init(client: APIClient, context: ModelContext) {
        self.client = client
        self.context = context
    }

    func fetchModelsIfNeeded() async throws -> [ModelInfoEntity] {
        // sprawdź cache metadata
        let cache = try context.fetch(FetchDescriptor<AIModelCache>()).first
        if let cache, !cache.isExpired {
            return try context.fetch(FetchDescriptor<ModelInfoEntity>())
        }

        // pobierz DTO z proxy
        let dtos: [ModelInfoDTO] = try await client.get("/models") // implementuj w client
        // zapisz w kontekscie: usuń stare, wstaw nowe, zaktualizuj cache
        try await context.perform {
            let old = try context.fetch(FetchDescriptor<ModelInfoEntity>())
            for e in old { context.delete(e) }

            for dto in dtos {
                let ent = ModelInfoEntity.fromDTO(dto)
                context.insert(ent)
            }

            let newCache = AIModelCache(lastFetchedAt: Date())
            // usuń stare cache wpisy i wstaw nowy (możesz overwrite)
            let oldCaches = try context.fetch(FetchDescriptor<AIModelCache>())
            for c in oldCaches { context.delete(c) }
            context.insert(newCache)

            try context.save()
        }

        return try context.fetch(FetchDescriptor<ModelInfoEntity>())
    }
}*/
