

import SwiftUI
import UIKit
import AVKit

struct VerticalReelsView: UIViewControllerRepresentable {
    let videos: [Video]
    @Binding var currentIndex: Int
    let startIndex: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIPageViewController {
        let pvc = UIPageViewController(
            transitionStyle: .scroll,
            navigationOrientation: .vertical,
            options: nil
        )
        pvc.dataSource = context.coordinator
        pvc.delegate = context.coordinator
        pvc.view.backgroundColor = .black

        let initial = context.coordinator.videoViewController(for: startIndex)
        pvc.setViewControllers([initial], direction: .forward, animated: false)
        initial.startPlayingIfNeeded()
        context.coordinator.current = startIndex

        return pvc
    }

    func updateUIViewController(_ uiViewController: UIPageViewController, context: Context) {
        guard let current = context.coordinator.current, current != currentIndex else { return }
        let direction: UIPageViewController.NavigationDirection = currentIndex > current ? .forward : .reverse
        let nextVC = context.coordinator.videoViewController(for: currentIndex)
        uiViewController.setViewControllers([nextVC], direction: direction, animated: true) { finished in
            if finished {
                context.coordinator.playOnly(index: currentIndex, in: uiViewController)
                context.coordinator.current = currentIndex
            }
        }
    }

    class Coordinator: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
        var parent: VerticalReelsView
        var cache: [Int: VideoPlayerContainerViewController] = [:]
        var current: Int?

        init(_ parent: VerticalReelsView) { self.parent = parent }

        func videoViewController(for index: Int) -> VideoPlayerContainerViewController {
            if let cached = cache[index] { return cached }
            let vc = VideoPlayerContainerViewController(video: parent.videos[index], index: index)
            cache[index] = vc
            return vc
        }

        // Data Source
        func pageViewController(_ pvc: UIPageViewController, viewControllerBefore vc: UIViewController) -> UIViewController? {
            guard let vc = vc as? VideoPlayerContainerViewController else { return nil }
            let prev = vc.index - 1
            guard prev >= 0 else { return nil }
            return videoViewController(for: prev)
        }

        func pageViewController(_ pvc: UIPageViewController, viewControllerAfter vc: UIViewController) -> UIViewController? {
            guard let vc = vc as? VideoPlayerContainerViewController else { return nil }
            let next = vc.index + 1
            guard next < parent.videos.count else { return nil }

            let nextVC = videoViewController(for: next)
            // Preload next+1
            if next + 1 < parent.videos.count {
                nextVC.preloadNextVideo(urlString: parent.videos[next + 1].videoUrl)
            }
            return nextVC
        }

        // Delegate
        func pageViewController(_ pvc: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
            guard completed, let visible = pvc.viewControllers?.first as? VideoPlayerContainerViewController else { return }
            
            let newIndex = visible.index
            // Pause previous
            previousViewControllers.forEach { ($0 as? VideoPlayerContainerViewController)?.pause() }
            visible.startPlayingIfNeeded()

            DispatchQueue.main.async { self.parent.currentIndex = newIndex }
            current = newIndex
        }

        func playOnly(index: Int, in pvc: UIPageViewController) {
            cache.forEach { i, vc in
                if i == index { vc.startPlayingIfNeeded() } else { vc.pause() }
            }
        }
    }
}
