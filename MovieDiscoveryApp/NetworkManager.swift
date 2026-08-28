//
//  NetworkManager.swift
//  MovieDiscoveryApp
//
//  Created by Anuj Sharma on 28/08/26.
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case decodingError
}

class NetworkManager {
    static let shared = NetworkManager()
    private init() {}
    
    // Aapki TMDB API Key
    private let apiKey = "c08e774841c9dd7f9f267a545963ba96"
    private let baseURL = "https://api.themoviedb.org/3"
    
    func fetchPopularMovies() async throws -> [Movie] {
        let urlString = "\(baseURL)/movie/popular?api_key=\(apiKey)"
        
        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw NetworkError.invalidResponse
        }
        
        do {
            let decodedData = try JSONDecoder().decode(MovieResponse.self, from: data)
            return decodedData.results
        } catch {
            throw NetworkError.decodingError
        }
    }
}
