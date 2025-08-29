
import UIKit
import AVKit
import AVFoundation
import CoreMedia

class VideoPlayerContainerViewController: UIViewController {
    let video: Video
    let index: Int

    private var player: AVPlayer?
    private let avPlayerVC = AVPlayerViewController()
    
    // Preload next video
    private var nextItem: AVPlayerItem?
    
    // Overlay for tap-to-pause/play
    private let overlayView = UIView()
    private var isPaused: Bool = false

    init(video: Video, index: Int) {
        self.video = video
        self.index = index
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupPlayer()
        embedPlayerVC()
        setupTapOverlay()
        NotificationCenter.default.addObserver(self, selector: #selector(pause), name: Notification.Name("pauseAllReelsPlayers"), object: nil)
    }

    // MARK: - Setup Player with optional preloading
    func setupPlayer(nextVideoUrl: String? = nil) {
        guard let url = URL(string: video.videoUrl) else { return }
        let item = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: item)

        // Preload next video
        if let nextUrlString = nextVideoUrl, let nextURL = URL(string: nextUrlString) {
            nextItem = AVPlayerItem(url: nextURL)
        }

        // Loop video
        NotificationCenter.default.addObserver(self, selector: #selector(playerItemDidReachEnd), name: .AVPlayerItemDidPlayToEndTime, object: item)

        // metadata
        let titleItem = AVMutableMetadataItem()
        titleItem.identifier = .commonIdentifierTitle
        titleItem.value = video.title as NSString
        titleItem.extendedLanguageTag = "und"

        let artistItem = AVMutableMetadataItem()
        artistItem.identifier = .commonIdentifierArtist
        artistItem.value = video.author as NSString
        artistItem.extendedLanguageTag = "und"

        item.externalMetadata = [titleItem, artistItem]

        avPlayerVC.player = player
        avPlayerVC.showsPlaybackControls = false
        avPlayerVC.allowsPictureInPicturePlayback = true
        avPlayerVC.canStartPictureInPictureAutomaticallyFromInline = true
    }

    @objc private func playerItemDidReachEnd(notification: Notification) {
        player?.seek(to: .zero)
        player?.play()
    }


    func preloadNextVideo(urlString: String) {
        nextItem = AVPlayerItem(url: URL(string: urlString)!)
    }

    private func embedPlayerVC() {
        addChild(avPlayerVC)
        view.addSubview(avPlayerVC.view)
        avPlayerVC.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            avPlayerVC.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            avPlayerVC.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            avPlayerVC.view.topAnchor.constraint(equalTo: view.topAnchor),
            avPlayerVC.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        avPlayerVC.didMove(toParent: self)
    }

    // MARK: - Tap-to-Pause/Play Overlay
    private func setupTapOverlay() {
        overlayView.backgroundColor = UIColor(white: 0, alpha: 0.25)
        overlayView.isHidden = true
        overlayView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(overlayView)
        
        NSLayoutConstraint.activate([
            overlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlayView.topAnchor.constraint(equalTo: view.topAnchor),
            overlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(didTapOverlay))
        view.addGestureRecognizer(tap)
    }

    @objc private func didTapOverlay() {
        guard let player = player else { return }
        if isPaused {
            player.play()
            overlayView.isHidden = true
        } else {
            player.pause()
            overlayView.isHidden = false
        }
        isPaused.toggle()
    }

    // MARK: - Public APIs
    func startPlayingIfNeeded() {
        guard let player = player else { return }
        player.play()
        overlayView.isHidden = true
        isPaused = false
    }

    @objc func pause() {
        player?.pause()
        overlayView.isHidden = true
        isPaused = true
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        player?.pause()
        player = nil
    }
}
