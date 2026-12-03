import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/utils/custom_loader.dart';

class LiveVideo extends StatefulWidget {
  final bool isVisible;

  const LiveVideo({super.key, this.isVisible = true});

  @override
  State<LiveVideo> createState() => _LiveVideoState();
}

class _LiveVideoState extends State<LiveVideo>
    with WidgetsBindingObserver, RouteAware {
  late final VideoPlayerController _videoPlayerController;
  bool _isRouteVisible = true;
  bool _isAppInForeground = true;
  bool _isSubscribed = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _videoPlayerController = VideoPlayerController.asset(
      'assets/video/loaderxpress.mp4',
    );

    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      await _videoPlayerController.initialize();
      if (_isDisposed) return;

      await _videoPlayerController.setLooping(true);
      await _videoPlayerController.setVolume(0);

      if (_shouldPlay) {
        await _videoPlayerController.play();
      }

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint('Error initializing LiveVideo: $e');
    }
  }

  bool get _shouldPlay =>
      _isRouteVisible &&
      _isAppInForeground &&
      widget.isVisible &&
      !_isDisposed &&
      _videoPlayerController.value.isInitialized;

  void _playVideo() {
    if (_shouldPlay) {
      if (!_videoPlayerController.value.isPlaying) {
        _videoPlayerController.play();
      }
    }
  }

  void _pauseVideo() {
    if (_isDisposed || !_videoPlayerController.value.isInitialized) return;
    if (_videoPlayerController.value.isPlaying) {
      _videoPlayerController.pause();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isSubscribed) {
      final modalRoute = ModalRoute.of(context);
      if (modalRoute != null) {
        routeObserver.subscribe(this, modalRoute);
        _isSubscribed = true;
        _isRouteVisible = modalRoute.isCurrent;
        if (!_isRouteVisible) {
          _pauseVideo();
        } else {
          _playVideo();
        }
      }
    }
  }

  @override
  void didUpdateWidget(covariant LiveVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isVisible != widget.isVisible) {
      if (widget.isVisible) {
        _playVideo();
      } else {
        _pauseVideo();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed) return;
    if (state == AppLifecycleState.resumed) {
      _isAppInForeground = true;
      _playVideo();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _isAppInForeground = false;
      _pauseVideo();
    }
  }

  @override
  void didPushNext() {
    // Another screen was pushed on top of Home
    _isRouteVisible = false;
    _pauseVideo();
  }

  @override
  void didPopNext() {
    // Returned back to Home
    _isRouteVisible = true;
    _playVideo();
  }

  @override
  void didPush() {
    _isRouteVisible = true;
    _playVideo();
  }

  @override
  void didPop() {
    _isRouteVisible = false;
    _pauseVideo();
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_isSubscribed) {
      routeObserver.unsubscribe(this);
    }
    WidgetsBinding.instance.removeObserver(this);
    _videoPlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    if (!_videoPlayerController.value.isInitialized) {
      return Container(
        height: 270,
        width: size.width,
        decoration: const BoxDecoration(
          color: Color(0xFF003698),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    final videoSize = _videoPlayerController.value.size;

    return Container(
      width: size.width,
      height: 270,
      color: const Color(0xFF003698),
      child: (videoSize.width > 0 && videoSize.height > 0)
          ? FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: videoSize.width,
                height: videoSize.height,
                child: VideoPlayer(_videoPlayerController),
              ),
            )
          : VideoPlayer(_videoPlayerController),
    );
  }
}
