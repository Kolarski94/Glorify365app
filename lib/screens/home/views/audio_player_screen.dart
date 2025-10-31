import 'package:flutter/material.dart';
import 'package:book_repository/book_repository.dart'; // Assuming you have Book model here
import 'dart:ui'; // For ImageFilter.blur
import 'dart:async'; // For StreamSubscription
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';

class AudioPlayerScreen extends StatefulWidget {
  final Book book;

  const AudioPlayerScreen({
    super.key,
    required this.book,
  });

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen>
    with TickerProviderStateMixin {
  // Audio player
  late final AudioPlayer _player;
  bool _isPlaying = false;
  double _currentProgress = 0.0;
  Duration _totalDuration = Duration.zero;
  Duration _currentPosition = Duration.zero;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration?>? _durSub;

  late AnimationController _playPauseController;

  @override
  void initState() {
    super.initState();
    _playPauseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _player = AudioPlayer();
    _initAudio();
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _stateSub?.cancel();
    _durSub?.cancel();
    _player.dispose();
    _playPauseController.dispose();
    super.dispose();
  }

  Future<void> _initAudio() async {
    // Load from URL if available; otherwise keep disabled UI
    final url = widget.book.audioUrl;
    try {
      // Configure audio focus for spoken word
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());

      if (url == null || url.isEmpty) {
        return; // no URL, keep controls disabled
      }
      await _player.setUrl(url);

      // Subscribe to duration changes
      _durSub = _player.durationStream.listen((dur) {
        if (!mounted) return;
        setState(() {
          _totalDuration = dur ?? Duration.zero;
          final total = _totalDuration.inMilliseconds;
          final pos = _currentPosition.inMilliseconds;
          _currentProgress = total > 0 ? (pos / total).clamp(0.0, 1.0) : 0.0;
        });
      });

      // Subscribe to position changes
      _posSub = _player.positionStream.listen((pos) {
        if (!mounted) return;
        setState(() {
          _currentPosition = pos;
          final total = _totalDuration.inMilliseconds;
          final p = pos.inMilliseconds;
          _currentProgress = total > 0 ? (p / total).clamp(0.0, 1.0) : 0.0;
        });
      });

      // Subscribe to playing state
      _stateSub = _player.playerStateStream.listen((state) {
        if (!mounted) return;
        final playing = state.playing;
        setState(() {
          _isPlaying = playing;
        });
        if (playing) {
          _playPauseController.forward();
        } else {
          _playPauseController.reverse();
        }

        // If completed, reset button to paused and keep position at end
        if (state.processingState == ProcessingState.completed) {
          _player.seek(Duration.zero);
          _player.pause();
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Greška pri učitavanju audia: $e')),
      );
    }
  }

  void _togglePlayPause() {
    if (_player.processingState == ProcessingState.idle) return;
    if (_player.playing) {
      _player.pause();
    } else {
      _player.play();
    }
  }

  void _seek(double value) {
    final totalMs = _totalDuration.inMilliseconds;
    final target = Duration(milliseconds: (totalMs * value).round());
    _player.seek(target);
  }

  void _rewind10Seconds() {
    final pos = _currentPosition - const Duration(seconds: 10);
    _player.seek(pos < Duration.zero ? Duration.zero : pos);
  }

  void _forward10Seconds() {
    final pos = _currentPosition + const Duration(seconds: 10);
    final end = _totalDuration;
    _player.seek(pos > end ? end : pos);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isPortrait = screenHeight > screenWidth;

    return Stack(
      children: [
        // Background Image (Blurred)
        Positioned.fill(
          child: widget.book.coverImageUrl.isNotEmpty
              ? Image.network(
                  widget.book.coverImageUrl,
                  fit: BoxFit.cover,
                )
              : Container(color: Colors.grey[800]), // Fallback color
        ),
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
            child: Container(
              color: Colors.black
                  .withOpacity(0.6), // Adjust opacity for desired darkness
            ),
          ),
        ),
        SafeArea(
          bottom:
              false, // SafeArea for bottom is handled by ReadSummaryScreen's Scaffold
          top:
              true, // Keep SafeArea for top content alignment below system status bar
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(
                    flex: 2), // Pushes content down a bit from AppBar area

                // Album Art
                Container(
                  width: isPortrait ? screenWidth * 0.65 : screenHeight * 0.45,
                  height: isPortrait ? screenWidth * 0.65 : screenHeight * 0.45,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    image: widget.book.coverImageUrl.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(widget.book.coverImageUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: widget.book.coverImageUrl.isEmpty
                      ? Icon(Icons.music_note,
                          size: 80, color: Colors.white.withOpacity(0.6))
                      : null,
                ),

                SizedBox(height: isPortrait ? 24 : 16),

                // Book Title
                Text(
                  widget.book.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                            blurRadius: 2,
                            color: Colors.black54,
                            offset: Offset(1, 1))
                      ]),
                ),

                // Author
                if (widget.book.author.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Text(
                      widget.book.author,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 15,
                          color: Colors.white.withOpacity(0.8),
                          shadows: const [
                            Shadow(
                                blurRadius: 1,
                                color: Colors.black38,
                                offset: Offset(1, 1))
                          ]),
                    ),
                  ),

                const Spacer(flex: 3), // Pushes controls towards the bottom

                // Progress Bar and Time
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Column(
                    children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 5.0,
                          thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 7.0),
                          overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 14.0),
                          activeTrackColor: Colors.deepPurpleAccent,
                          inactiveTrackColor: Colors.white.withOpacity(0.3),
                          thumbColor: Colors.deepPurpleAccent,
                          overlayColor: Colors.deepPurpleAccent.withAlpha(0x29),
                        ),
                        child: AbsorbPointer(
                          absorbing: _totalDuration == Duration.zero,
                          child: Slider(
                            value: _currentProgress.isNaN
                                ? 0.0
                                : _currentProgress.clamp(0.0, 1.0),
                            onChanged: (v) {
                              if (_totalDuration == Duration.zero) return;
                              _seek(v);
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDuration(_currentPosition),
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 12),
                            ),
                            Text(
                              _formatDuration(_totalDuration),
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Controls
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _ControlButton(
                        icon: Icons.replay_10_rounded,
                        size: 30,
                        onPressed: _rewind10Seconds,
                      ),
                      _PlayPauseButton(
                        isPlaying: _isPlaying,
                        controller: _playPauseController,
                        onPressed: _togglePlayPause,
                        size: 65,
                      ),
                      _ControlButton(
                        icon: Icons.forward_10_rounded,
                        size: 30,
                        onPressed: _forward10Seconds,
                      ),
                    ],
                  ),
                ),

                // Manual bottom padding to ensure controls are above where the
                // persistent mode switcher will be placed by ReadSummaryScreen.
                // This SizedBox is to prevent content from being hidden by the switcher.
                // The height should roughly match the switcher's height + some padding.
                SizedBox(height: 80 + MediaQuery.of(context).padding.bottom),
              ],
            ),
          ),
        ),
        // Mode Switcher is removed from here, will be managed by ReadSummaryScreen
      ],
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onPressed;
  final double size;
  final AnimationController controller;

  const _PlayPauseButton({
    required this.isPlaying,
    required this.onPressed,
    required this.controller,
    this.size = 70.0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.deepPurpleAccent.withOpacity(0.9),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurpleAccent.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Center(
          child: AnimatedIcon(
            icon: AnimatedIcons.play_pause,
            progress: controller,
            size: size * 0.6, // Adjusted icon size within button
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final double size;

  const _ControlButton({
    required this.icon,
    required this.onPressed,
    this.size = 30.0,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon),
      iconSize: size,
      color: Colors.white.withOpacity(0.9),
      splashRadius: size + 10, // Make splash radius a bit larger than icon
      splashColor: Colors.deepPurpleAccent.withOpacity(0.3),
      highlightColor: Colors.deepPurpleAccent.withOpacity(0.2),
      onPressed: onPressed,
    );
  }
}
