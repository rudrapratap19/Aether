import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/ambience_model.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../services/audio_service.dart';

class SessionState {
  const SessionState({
    this.currentAmbience,
    this.isPlaying = false,
    this.elapsedTime = Duration.zero,
    this.sessionDuration = Duration.zero,
    this.audioDuration = Duration.zero,
    this.isFinished = false,
    this.playbackError,
  });

  final AmbienceModel? currentAmbience;
  final bool isPlaying;
  final Duration elapsedTime;
  final Duration sessionDuration;
  final Duration audioDuration;
  final bool isFinished;
  final String? playbackError;

  bool get isActive => currentAmbience != null && !isFinished;

  double get progress {
    if (sessionDuration.inMilliseconds == 0) return 0;
    final value = elapsedTime.inMilliseconds / sessionDuration.inMilliseconds;
    return value.clamp(0, 1);
  }

  SessionState copyWith({
    AmbienceModel? currentAmbience,
    bool clearAmbience = false,
    bool? isPlaying,
    Duration? elapsedTime,
    Duration? sessionDuration,
    Duration? audioDuration,
    bool? isFinished,
    String? playbackError,
    bool clearPlaybackError = false,
  }) {
    return SessionState(
      currentAmbience:
          clearAmbience ? null : currentAmbience ?? this.currentAmbience,
      isPlaying: isPlaying ?? this.isPlaying,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      sessionDuration: sessionDuration ?? this.sessionDuration,
      audioDuration: audioDuration ?? this.audioDuration,
      isFinished: isFinished ?? this.isFinished,
      playbackError: clearPlaybackError
          ? null
          : playbackError ?? this.playbackError,
    );
  }
}

class SessionController extends StateNotifier<SessionState>
    with WidgetsBindingObserver {
  SessionController(this._audioService, this._repository)
      : super(const SessionState()) {
    WidgetsBinding.instance.addObserver(this);
    _restoreState();
    _positionSubscription = _audioService.player.positionStream.listen((position) {
      final totalAudioDuration = _audioService.player.duration;
      if (totalAudioDuration != null) {
        state = state.copyWith(
          audioDuration: totalAudioDuration,
        );
      }
      if (!state.isActive) return;
      if (!state.isPlaying) return;
      if (state.audioDuration == Duration.zero) return;
      if (position > state.audioDuration) return;
    });
  }

  final AudioService _audioService;
  final SessionRepository _repository;

  Timer? _timer;
  StreamSubscription<Duration>? _positionSubscription;
  bool _resumeAfterForeground = false;

  Future<bool> startSession(AmbienceModel ambience) async {
    await _audioService.stop();
    final didLoad = await _audioService.setLoopingAsset(ambience.audio);
    if (!didLoad) {
      state = state.copyWith(
        playbackError: 'Audio file is unavailable for this ambience.',
      );
      return false;
    }

    state = SessionState(
      currentAmbience: ambience,
      isPlaying: true,
      elapsedTime: Duration.zero,
      sessionDuration: Duration(seconds: ambience.duration),
      audioDuration: _audioService.player.duration ?? Duration.zero,
      isFinished: false,
      playbackError: null,
    );

    _startTimer();
    await _audioService.play();
    await _persist();
    return true;
  }

  Future<void> togglePlayPause() async {
    if (!state.isActive) return;

    final ambience = state.currentAmbience;
    if (ambience != null && _audioService.player.audioSource == null) {
      final didLoad = await _audioService.setLoopingAsset(ambience.audio);
      if (!didLoad) {
        state = state.copyWith(
          isPlaying: false,
          playbackError: 'Audio file is unavailable for this ambience.',
        );
        return;
      }
      final audioDuration = _audioService.player.duration;
      if (audioDuration != null && audioDuration > Duration.zero) {
        await _audioService
            .seek(Duration(seconds: state.elapsedTime.inSeconds % audioDuration.inSeconds));
      }
    }

    final nextPlaying = !state.isPlaying;
    state = state.copyWith(isPlaying: nextPlaying);

    if (nextPlaying) {
      _startTimer();
      await _audioService.play();
    } else {
      _timer?.cancel();
      await _audioService.pause();
    }

    await _persist();
  }

  Future<void> seekTo(Duration value) async {
    if (!state.isActive) return;
    final bounded = Duration(
      seconds: value.inSeconds.clamp(0, state.sessionDuration.inSeconds),
    );
    state = state.copyWith(elapsedTime: bounded);

    final audioDuration = state.audioDuration.inSeconds;
    if (audioDuration > 0) {
      await _audioService.seek(
        Duration(seconds: bounded.inSeconds % audioDuration),
      );
    }

    await _persist();
  }

  Future<void> endSession({bool completed = false}) async {
    _timer?.cancel();
    await _audioService.stop();
    state = state.copyWith(isPlaying: false, isFinished: true);
    await _repository.clearActiveSession();
  }

  Future<void> clearFinishedState() async {
    state = const SessionState();
  }

  void clearPlaybackError() {
    state = state.copyWith(clearPlaybackError: true);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!state.isPlaying || !state.isActive) return;

      final nextElapsed = state.elapsedTime + const Duration(seconds: 1);
      if (nextElapsed >= state.sessionDuration) {
        _completeSession();
        return;
      }

      state = state.copyWith(elapsedTime: nextElapsed);
      unawaited(_persist());
    });
  }

  Future<void> _completeSession() async {
    _timer?.cancel();
    await _audioService.stop();
    state = state.copyWith(
      elapsedTime: state.sessionDuration,
      isPlaying: false,
      isFinished: true,
    );
    await _repository.clearActiveSession();
  }

  Future<void> _persist() async {
    final ambience = state.currentAmbience;
    if (ambience == null || !state.isActive) {
      await _repository.clearActiveSession();
      return;
    }

    await _repository.saveActiveSession({
      'ambience': ambience.toJson(),
      'elapsed': state.elapsedTime.inSeconds,
      'sessionDuration': state.sessionDuration.inSeconds,
      'isPlaying': state.isPlaying,
      'isFinished': state.isFinished,
    });
  }

  void _restoreState() {
    final data = _repository.loadActiveSession();
    if (data == null) return;

    final ambienceMap = data['ambience'] as Map<String, dynamic>?;
    if (ambienceMap == null) return;

    state = SessionState(
      currentAmbience: AmbienceModel.fromJson(ambienceMap),
      isPlaying: false,
      elapsedTime: Duration(seconds: (data['elapsed'] as int?) ?? 0),
      sessionDuration: Duration(seconds: (data['sessionDuration'] as int?) ?? 0),
      isFinished: (data['isFinished'] as bool?) ?? false,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!this.state.isActive) return;

    if (state == AppLifecycleState.paused && this.state.isPlaying) {
      _resumeAfterForeground = true;
      _timer?.cancel();
      _audioService.pause();
      this.state = this.state.copyWith(isPlaying: false);
      unawaited(_persist());
      return;
    }

    if (state == AppLifecycleState.resumed && _resumeAfterForeground) {
      _resumeAfterForeground = false;
      unawaited(togglePlayPause());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _positionSubscription?.cancel();
    _audioService.dispose();
    super.dispose();
  }
}

final audioServiceProvider = Provider<AudioService>((ref) => AudioService());

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepository();
});

final sessionControllerProvider =
    StateNotifierProvider<SessionController, SessionState>((ref) {
  return SessionController(
    ref.read(audioServiceProvider),
    ref.read(sessionRepositoryProvider),
  );
});
