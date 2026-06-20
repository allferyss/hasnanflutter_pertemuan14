import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:video_player/video_player.dart';

class AudioVideoPlayerPage extends StatefulWidget {
  const AudioVideoPlayerPage({super.key});

  @override
  State<AudioVideoPlayerPage> createState() => _AudioVideoPlayerPageState();
}

class _AudioVideoPlayerPageState extends State<AudioVideoPlayerPage>
    with TickerProviderStateMixin {
  // ─── Audio ───────────────────────────────────────────────────────────────
  late AudioPlayer _audioPlayer;
  PlayerState _audioState = PlayerState.stopped;
  Duration _audioDuration = Duration.zero;
  Duration _audioPosition = Duration.zero;
  double _volume = 1.0;

  // ─── Video ───────────────────────────────────────────────────────────────
  late VideoPlayerController _videoController;
  bool _videoInitialized = false;
  bool _videoError = false;
  bool _videoLoading = false;
  bool _videoLoadRequested = false;

  // ─── Tab ─────────────────────────────────────────────────────────────────
  late TabController _tabController;

  // ─── Asset paths ─────────────────────────────────────────────────────────
  static const String _audioAsset =
      'assets/audio/Watch Me - YOASOBI (192 KBps).mp3';
  static const String _videoAsset = 'assets/video/VID_20260620_1953.mp4';

  // ─── Tema warna (sesuai aplikasi: blueAccent) ─────────────────────────────
  static const Color _primary = Colors.blueAccent;
  static const Color _primaryLight = Color(0xFFDCE8F8);
  static const Color _bgPage = Color(0xFFF5F7FA);
  static const Color _cardBg = Colors.white;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Buat AudioPlayer via microtask agar tidak blokir frame pertama
    Future.microtask(() {
      if (!mounted) return;
      _audioPlayer = AudioPlayer();
      _initAudio();
    });
    // Video TIDAK diload otomatis — hanya saat user minta (lazy loading)
    // Ini mencegah freeze dari file video 61MB
  }

  // ── Audio init ────────────────────────────────────────────────────────────
  void _initAudio() {
    _audioPlayer.onDurationChanged.listen((d) {
      if (mounted) setState(() => _audioDuration = d);
    });
    _audioPlayer.onPositionChanged.listen((p) {
      if (mounted) setState(() => _audioPosition = p);
    });
    _audioPlayer.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _audioState = s);
    });
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _audioState = PlayerState.stopped;
          _audioPosition = Duration.zero;
        });
      }
    });
  }

  // ── Video init (lazy — hanya dipanggil saat user tap tombol) ─────────────
  Future<void> _initVideo() async {
    if (_videoLoading || _videoInitialized) return;
    setState(() => _videoLoading = true);
    try {
      _videoController = VideoPlayerController.asset(_videoAsset);
      await _videoController.initialize();
      _videoController.addListener(() {
        if (mounted) setState(() {});
      });
      if (mounted) {
        setState(() {
          _videoInitialized = true;
          _videoLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _videoError = true;
          _videoLoading = false;
        });
      }
    }
  }

  // ── Request load video dari user ─────────────────────────────────────────
  void _requestVideoLoad() {
    setState(() => _videoLoadRequested = true);
    _initVideo();
  }

  // ── Audio controls ────────────────────────────────────────────────────────
  Future<void> _toggleAudio() async {
    if (_audioState == PlayerState.playing) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play(
        AssetSource(_audioAsset.replaceFirst('assets/', '')),
      );
    }
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
    setState(() => _audioPosition = Duration.zero);
  }

  Future<void> _seekAudio(double value) async {
    final pos = Duration(milliseconds: value.toInt());
    await _audioPlayer.seek(pos);
  }

  // ── Video controls ────────────────────────────────────────────────────────
  void _toggleVideo() {
    if (!_videoInitialized) return;
    setState(() {
      _videoController.value.isPlaying
          ? _videoController.pause()
          : _videoController.play();
    });
  }

  void _seekVideo(double value) {
    if (!_videoInitialized) return;
    _videoController.seekTo(Duration(milliseconds: value.toInt()));
  }

  // ── Formatting ────────────────────────────────────────────────────────────
  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _tabController.dispose();
    _audioPlayer.dispose();
    if (_videoInitialized) _videoController.dispose();
    super.dispose();
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  UI
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPage,
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        title: const Text(
          'Audio & Video Player',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(icon: Icon(Icons.music_note_rounded), text: 'Audio'),
            Tab(icon: Icon(Icons.videocam_rounded), text: 'Video'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildAudioTab(), _buildVideoTab()],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  //  AUDIO TAB
  // ────────────────────────────────────────────────────────────────────────
  Widget _buildAudioTab() {
    final bool isPlaying = _audioState == PlayerState.playing;
    final bool isPaused = _audioState == PlayerState.paused;
    final double maxMs = _audioDuration.inMilliseconds.toDouble().clamp(
      1,
      double.infinity,
    );
    final double curMs = _audioPosition.inMilliseconds.toDouble().clamp(
      0,
      maxMs,
    );

    return SingleChildScrollView(
      child: Column(
        children: [
          // ── Header Artwork ─────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blueAccent, Color(0xFF1565C0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                // Artwork circle — album art YOASOBI Watch Me
                Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 30,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.network(
                      'https://upload.wikimedia.org/wikipedia/en/b/bf/Yoasobi_-_Watch_Me%21.png',
                      width: 180,
                      height: 180,
                      fit: BoxFit.cover,
                      loadingBuilder: (ctx, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: Colors.white.withValues(alpha: 0.15),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (ctx, err, stack) => Container(
                        color: Colors.white.withValues(alpha: 0.15),
                        child: const Icon(
                          Icons.music_note_rounded,
                          color: Colors.white,
                          size: 80,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Watch Me',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'YOASOBI',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          // ── Controls Card ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Progress bar
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _primary,
                      inactiveTrackColor: const Color(0xFFDCE8F8),
                      thumbColor: _primary,
                      overlayColor: _primary.withValues(alpha: 0.15),
                      trackHeight: 4,
                    ),
                    child: Slider(
                      value: curMs,
                      min: 0,
                      max: maxMs,
                      onChanged: _seekAudio,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDuration(_audioPosition),
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          _formatDuration(_audioDuration),
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Play / Pause / Stop
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Stop
                      _circleIconBtn(
                        icon: Icons.stop_rounded,
                        onTap: _stopAudio,
                        bg: _primaryLight,
                        iconColor: _primary,
                      ),
                      const SizedBox(width: 16),
                      // Play / Pause (tombol utama lebih besar)
                      GestureDetector(
                        onTap: _toggleAudio,
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _primary,
                            boxShadow: [
                              BoxShadow(
                                color: _primary.withValues(alpha: 0.35),
                                blurRadius: 18,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Replay
                      _circleIconBtn(
                        icon: Icons.replay_rounded,
                        onTap: () async {
                          await _audioPlayer.seek(Duration.zero);
                          if (!isPlaying && !isPaused) {
                            await _audioPlayer.play(
                              AssetSource(
                                _audioAsset.replaceFirst('assets/', ''),
                              ),
                            );
                          }
                        },
                        bg: _primaryLight,
                        iconColor: _primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Volume
                  Row(
                    children: [
                      Icon(
                        Icons.volume_down_rounded,
                        color: Colors.blueAccent.withValues(alpha: 0.6),
                        size: 20,
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: _primary,
                            inactiveTrackColor: _primaryLight,
                            thumbColor: _primary,
                            trackHeight: 3,
                          ),
                          child: Slider(
                            value: _volume,
                            min: 0,
                            max: 1,
                            onChanged: (v) async {
                              setState(() => _volume = v);
                              await _audioPlayer.setVolume(v);
                            },
                          ),
                        ),
                      ),
                      Icon(
                        Icons.volume_up_rounded,
                        color: Colors.blueAccent.withValues(alpha: 0.6),
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Status chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isPlaying
                          ? _primary.withValues(alpha: 0.1)
                          : Colors.grey.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isPlaying
                            ? _primary.withValues(alpha: 0.4)
                            : Colors.grey.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      isPlaying
                          ? '▶  Sedang Diputar'
                          : isPaused
                          ? '⏸  Dijeda'
                          : '⏹  Berhenti',
                      style: TextStyle(
                        color: isPlaying ? _primary : Colors.black45,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  //  VIDEO TAB
  // ────────────────────────────────────────────────────────────────────────
  Widget _buildVideoTab() {
    if (!_videoLoadRequested) {
      // Belum diminta load — tampilkan tombol untuk menghindari freeze
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: _primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_circle_fill_rounded,
                color: _primary,
                size: 56,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Video Siap Diputar',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tekan tombol di bawah untuk memuat video',
              style: TextStyle(color: Colors.black45, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _requestVideoLoad,
              icon: const Icon(Icons.download_rounded),
              label: const Text('Muat Video'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_videoLoading) {
      // Sedang diload — tampilkan progress
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: _primary),
            const SizedBox(height: 16),
            const Text(
              'Memuat video…',
              style: TextStyle(color: Colors.black45, fontSize: 14),
            ),
            const SizedBox(height: 6),
            const Text(
              'File besar, mohon tunggu sebentar',
              style: TextStyle(color: Colors.black26, fontSize: 12),
            ),
          ],
        ),
      );
    }

    if (_videoError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: Colors.red,
                size: 40,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal memuat video',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _videoError = false;
                  _videoLoadRequested = false;
                });
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final bool isPlaying = _videoController.value.isPlaying;
    final Duration position = _videoController.value.position;
    final Duration duration = _videoController.value.duration;
    final double maxMs = duration.inMilliseconds.toDouble().clamp(
      1,
      double.infinity,
    );
    final double curMs = position.inMilliseconds.toDouble().clamp(0, maxMs);

    return Column(
      children: [
        // ── Video viewport (dibatasi tinggi agar kontrol terlihat) ──────────
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 250),
          child: Container(
            color: Colors.black,
            width: double.infinity,
            child: GestureDetector(
              onTap: _toggleVideo,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: AspectRatio(
                      aspectRatio: _videoController.value.aspectRatio,
                      child: VideoPlayer(_videoController),
                    ),
                  ),
                  // Overlay play icon saat paused
                  if (!isPlaying)
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: _primary.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _primary.withValues(alpha: 0.4),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),

        // ── Controls Card ────────────────────────────────────────────────────
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul video
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _primaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.videocam_rounded,
                            color: _primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'VID_20260620_1953',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Video Lokal dari Assets',
                                style: TextStyle(
                                  color: Colors.black45,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Progress bar
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: _primary,
                        inactiveTrackColor: _primaryLight,
                        thumbColor: _primary,
                        overlayColor: _primary.withValues(alpha: 0.15),
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: curMs,
                        min: 0,
                        max: maxMs,
                        onChanged: _seekVideo,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDuration(position),
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            _formatDuration(duration),
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Tombol kontrol
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Mundur 10 detik
                        _circleIconBtn(
                          icon: Icons.replay_10_rounded,
                          onTap: () {
                            final newPos =
                                position - const Duration(seconds: 10);
                            _videoController.seekTo(
                              newPos < Duration.zero ? Duration.zero : newPos,
                            );
                          },
                          bg: _primaryLight,
                          iconColor: _primary,
                        ),
                        const SizedBox(width: 16),
                        // Play / Pause
                        GestureDetector(
                          onTap: _toggleVideo,
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _primary,
                              boxShadow: [
                                BoxShadow(
                                  color: _primary.withValues(alpha: 0.35),
                                  blurRadius: 18,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 38,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Maju 10 detik
                        _circleIconBtn(
                          icon: Icons.forward_10_rounded,
                          onTap: () {
                            final newPos =
                                position + const Duration(seconds: 10);
                            _videoController.seekTo(
                              newPos > duration ? duration : newPos,
                            );
                          },
                          bg: _primaryLight,
                          iconColor: _primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Status chip
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isPlaying
                              ? _primary.withValues(alpha: 0.1)
                              : Colors.grey.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isPlaying
                                ? _primary.withValues(alpha: 0.4)
                                : Colors.grey.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          isPlaying ? '▶  Sedang Diputar' : '⏸  Dijeda',
                          style: TextStyle(
                            color: isPlaying ? _primary : Colors.black45,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Helper: tombol bulat kecil ────────────────────────────────────────────
  Widget _circleIconBtn({
    required IconData icon,
    required VoidCallback onTap,
    required Color bg,
    required Color iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(shape: BoxShape.circle, color: bg),
        child: Icon(icon, color: iconColor, size: 24),
      ),
    );
  }
}
