import SwiftUI

struct VideoListView: View {
    @StateObject var vm = VideoListViewModel()

    var body: some View {
        NavigationView {
            List(Array(vm.videos.enumerated()), id: \.offset) { index, video in
                NavigationLink {
                    ReelsScreen(videos: vm.videos, startIndex: index)
                        .navigationBarHidden(true)
                        .edgesIgnoringSafeArea(.all)
                } label: {
                    HStack(spacing: 12) {
                        AsyncImage(url: URL(string: video.thumbnailUrl)) { phase in
                            if let img = phase.image {
                                img.resizable().scaledToFill()
                            } else if phase.error != nil {
                                Color.gray
                            } else {
                                ProgressView()
                            }
                        }
                        .frame(width: 120, height: 68)
                        .clipped()
                        .cornerRadius(6)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(video.title)
                                .font(.headline)
                                .lineLimit(2)
                            Text(video.description)
                                .font(.caption)
                                .lineLimit(2)
                                .foregroundColor(.secondary)
                            HStack {
                                Text(video.duration).font(.caption2)
                                Spacer()
                                Text(video.uploadTime).font(.caption2)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("Videos")
        }
    }
}

