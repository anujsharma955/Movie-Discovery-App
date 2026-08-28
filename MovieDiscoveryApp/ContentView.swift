import SwiftUI
import Combine

@MainActor
class MovieViewModel: ObservableObject {
    @Published var movies: [Movie] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    func loadPopularMovies() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedMovies = try await NetworkManager.shared.fetchPopularMovies()
            self.movies = fetchedMovies
        } catch {
            self.errorMessage = "Movies load nahi ho payi. Internet connection check karein."
        }
        
        isLoading = false
    }
}

struct ContentView: View {
    @StateObject private var viewModel = MovieViewModel()
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading Movies...")
                } else if let error = viewModel.errorMessage {
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.orange)
                        Text(error)
                        Button("Retry") {
                            Task {
                                await viewModel.loadPopularMovies()
                            }
                        }
                    }
                } else {
                    List(viewModel.movies) { movie in
                        HStack(spacing: 12) {
                            AsyncImage(url: movie.posterURL) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Color.gray.opacity(0.3)
                            }
                            .frame(width: 70, height: 100)
                            .cornerRadius(8)
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text(movie.title)
                                    .font(.headline)
                                    .lineLimit(2)
                                
                                Text(movie.releaseDate ?? "N/A")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.yellow)
                                        .font(.caption)
                                    Text(String(format: "%.1f", movie.voteAverage))
                                        .font(.subheadline)
                                        .bold()
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Popular Movies")
            .task {
                await viewModel.loadPopularMovies()
            }
        }
    }
}

#Preview {
    ContentView()
}
