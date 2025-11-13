import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';

class CustomVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final double aspectRatio;
  final bool autoPlay;

  const CustomVideoPlayer({
    super.key,
    required this.videoUrl,
    this.aspectRatio = 16 / 9,
    this.autoPlay = false,
  });

  @override
  State<CustomVideoPlayer> createState() => _CustomVideoPlayerState();
}

class _CustomVideoPlayerState extends State<CustomVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _showControls = true;
  Timer? _hideControlsTimer;

  // Throttle variables
  DateTime? _lastUpdate;
  bool _lastIsPlaying = false;
  Duration _lastPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));

    _controller.addListener(_throttledListener);

    try {
      await _controller.initialize();
      if (!mounted) return;

      setState(() {
        _isInitialized = true;
        _lastPosition = _controller.value.position;
        _lastIsPlaying = _controller.value.isPlaying;
      });

      if (widget.autoPlay) {
        _controller.play();
        _startHideControlsTimer();
      }
    } catch (e) {
      debugPrint('Video init error: $e');
    }
  }

  void _throttledListener() {
    if (!mounted) return;

    final value = _controller.value;
    final isPlaying = value.isPlaying;
    final position = value.position;

    final now = DateTime.now();
    final shouldUpdate = _lastUpdate == null ||
        now.difference(_lastUpdate!) > const Duration(milliseconds: 200) ||
        isPlaying != _lastIsPlaying ||
        (isPlaying && (position - _lastPosition).abs() > const Duration(milliseconds: 500));

    if (shouldUpdate) {
      _lastUpdate = now;
      _lastIsPlaying = isPlaying;
      _lastPosition = position;

      setState(() {});

      // Auto-hide controls
      if (isPlaying && !_showControls) {
        _startHideControlsTimer();
      }
    }
  }

  @override
  void dispose() {
    _hideControlsTimer?.cancel();
    _controller.removeListener(_throttledListener);
    _controller.dispose();
    super.dispose();
  }

  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    if (!_controller.value.isPlaying) return;

    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _controller.value.isPlaying && _showControls) {
        setState(() => _showControls = false);
      }
    });
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
        _startHideControlsTimer();
      }
    });
  }

  void _toggleMute() {
    setState(() {
      final muted = _controller.value.volume == 0;
      _controller.setVolume(muted ? 1.0 : 0.0);
    });
  }

  void _toggleFullScreen() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fullscreen'), duration: Duration(seconds: 1)),
    );
  }

  void _onTapVideo() {
    setState(() {
      _showControls = true;
    });
    if (_controller.value.isPlaying) {
      _startHideControlsTimer();
    }
  }

  String _formatDuration(Duration? d) {
    if (d == null) return '00:00';
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return _buildPlaceholder();
    }

    final value = _controller.value;
    final aspectRatio = value.aspectRatio.isFinite ? value.aspectRatio : widget.aspectRatio;
    final isPlaying = value.isPlaying;
    final position = value.position;
    final duration = value.duration;
    final isMuted = value.volume == 0;

    return Container(
      decoration: BoxDecoration(
        color: Color(0xFF2F7FA6),
        borderRadius: BorderRadius.circular(20.r),
      ),
      padding: EdgeInsets.all(4.r),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: GestureDetector(
            onTap: _onTapVideo,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Video
                VideoPlayer(_controller),

                // Buffering
                if (value.isBuffering)
                  const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  ),

                // Controls Overlay
                if (_showControls)
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black26,
                          Colors.transparent,
                          Colors.black54,
                        ],
                        stops: [0.0, 0.4, 1.0],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Center Play Button (only when paused)
                            if (!isPlaying)
                              Expanded(
                                child: Center(
                                  child: GestureDetector(
                                    onTap: _togglePlayPause,
                                    child: Container(
                                      width: 40.w,
                                      height: 40.h,
                                      decoration: BoxDecoration(
                                        color: Colors.black45,
                                        shape: BoxShape.circle,
                                      ),
                                      child:  Icon(
                                        Icons.play_arrow,
                                        color: Colors.white,
                                        size: 20.r,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                            // Bottom Controls
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(height:16.h),
                                Row(
                                  children: [
                                    // Play/Pause
                                    GestureDetector(
                                      onTap: _togglePlayPause,
                                      child: Icon(
                                        isPlaying ? Icons.pause : Icons.play_arrow,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Time
                                    Text(
                                      _formatDuration(position),
                                      style: const TextStyle(color: Colors.white, fontSize: 12),
                                    ),
                                    Text(
                                      ' / ${_formatDuration(duration)}',
                                      style: TextStyle(color: Colors.white70, fontSize: 12),
                                    ),

                                    const Spacer(),

                                    // Mute
                                    GestureDetector(
                                      onTap: _toggleMute,
                                      child: Icon(
                                        isMuted ? Icons.volume_off : Icons.volume_up,
                                        color: Colors.white,
                                        size: 20.r,
                                      ),
                                    ),
                                     SizedBox(width: 8.w),

                                    // Fullscreen
                                    GestureDetector(
                                      onTap: _toggleFullScreen,
                                      child:  Icon(Icons.fullscreen, color: Colors.white, size: 20.r),
                                    ),
                                     SizedBox(width: 8.w),

                                    // More
                                     Icon(Icons.more_vert, color: Colors.white, size: 20.r),
                                  ],
                                ),
                                SizedBox(height:10.h),
                                SliderTheme(
                                  data: SliderThemeData(
                                    trackHeight: 2.h,
                                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                                    activeTrackColor: Colors.white54,
                                    inactiveTrackColor: Color(0xFF6F6F6F),
                                    thumbColor: Colors.white,
                                  ),
                                  child: Slider(
                                    value: position.inMilliseconds.toDouble().clamp(0, duration.inMilliseconds.toDouble()),
                                    min: 0.0,
                                    max: duration.inMilliseconds > 0 ? duration.inMilliseconds.toDouble() : 1.0,
                                    onChanged: (v) {
                                      final newPos = Duration(milliseconds: v.toInt());
                                      _controller.seekTo(newPos);
                                    },
                                    onChangeEnd: (v) {
                                      _controller.seekTo(Duration(milliseconds: v.toInt()));
                                    },
                                  ),
                                ),

                                // Control Row

                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
      ),
      child: AspectRatio(
        aspectRatio: widget.aspectRatio,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      ),
    );
  }
}