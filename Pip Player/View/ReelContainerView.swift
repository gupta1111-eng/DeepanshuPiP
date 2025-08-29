import SwiftUI
import AVKit

struct ReelsScreen: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var currentIndex: Int = 0
    let startIndex: Int
    let videos: [Video]
    
    
    init(videos: [Video], startIndex: Int) {
        self.videos = videos
        self.startIndex = startIndex
        _currentIndex = State(initialValue: startIndex) // 👈 set initial index properly
    }

    var body: some View {
        ZStack {
            // Vertical full-screen video player
            VerticalReelsView(videos: videos, currentIndex: $currentIndex, startIndex: startIndex)
                .ignoresSafeArea()
                .background(Color.black)

            // Top bar: Back button
            VStack {
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .font(.title2)
                            .padding()
                            .background(Color.black.opacity(0.4))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                Spacer()
            }
            .padding(.top, 40)

            // Bottom overlay: title, author, views, description
            VStack {
                Spacer()
                VStack(alignment: .leading, spacing: 8) {
                    Text(videos[currentIndex].title)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(2)

                    HStack(spacing: 8) {
                        Text(videos[currentIndex].author)
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .bold()
                        Text(videos[currentIndex].subscriber)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }

                    HStack(spacing: 12) {
                        Text(videos[currentIndex].views)
                            .font(.caption)
                            .foregroundColor(.gray)
                        Text(videos[currentIndex].duration)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }

                     let description = videos[currentIndex].description 
                        Text(description)
                            .font(.caption2)
                            .foregroundColor(.white)
                            .lineLimit(3)
                    
                }
                .padding()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.black.opacity(0.8), Color.black.opacity(0.0)]),
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
            }
        }
        .onDisappear {
            // Pause all players when leaving
            NotificationCenter.default.post(name: Notification.Name("pauseAllReelsPlayers"), object: nil)
        }
    }
}
