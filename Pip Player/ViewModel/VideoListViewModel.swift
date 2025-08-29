import Foundation
import Combine

class VideoListViewModel: ObservableObject {
    @Published var videos: [Video] = []
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        fetchVideos()
    }
    
    func fetchVideos() {
        // 1. Bundle URL
        guard let url = Bundle.main.url(forResource: "videos", withExtension: "json") else { return }
        
        // 2. Publisher using Just + tryMap
        Just(url)
            .tryMap { url -> Data in
                try Data(contentsOf: url)
            }
            .decode(type: [Video].self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main) // Update UI on main thread
            .sink { completion in
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    print("JSON decode error: \(error)")
                }
            } receiveValue: { [weak self] videos in
                self?.videos = videos
            }
            .store(in: &cancellables)
    }
}

