import 'dart:math' as math;
import 'package:just_audio/just_audio.dart';

class SoniqAudioHandler {
  final AudioPlayer _player = AudioPlayer();
  ConcatenatingAudioSource? _playlist;

  // Singleton pattern so playback persists across screens
  static final SoniqAudioHandler _instance = SoniqAudioHandler._internal();
  factory SoniqAudioHandler() => _instance;
  SoniqAudioHandler._internal();

  /// Play a single song (local asset or remote URL) with metadata
  Future<void> playSong(String path, bool isLocal, {String? title, String? artist, String? image}) async {
    try {
      final source = isLocal ? AudioSource.asset(path) : AudioSource.uri(Uri.parse(path));
      
      // Store current metadata
      _currentMetadata = {
        'title': title ?? 'Unknown',
        'artist': artist ?? 'Unknown',
        'image': image ?? '',
      };
      
      await _player.setAudioSource(source);
      await _player.play();
    } catch (e) {
      print("Error playing audio: $e");
    }
  }

  Map<String, String>? _currentMetadata;
  List<Map<String, dynamic>> _queueMetadata = [];

  Map<String, String> get currentMetadata {
    if (_playlist != null && _player.currentIndex != null && _player.currentIndex! < _queueMetadata.length) {
      final meta = _queueMetadata[_player.currentIndex!];
      return {
        'title': meta['title'] ?? 'Unknown',
        'artist': meta['artist'] ?? 'Unknown',
        'image': meta['image'] ?? '',
      };
    }
    return _currentMetadata ?? {'title': 'Unknown', 'artist': 'Unknown', 'image': ''};
  }

  /// Set a queue using a list of maps: [{"path": "...", "isLocal": true, "title": "...", ...}]
  Future<void> setQueue(List<Map<String, dynamic>> items, {int initialIndex = 0}) async {
    _queueMetadata = items;
    final children = items.map((it) {
      final path = it['path'] as String;
      final isLocal = it['isLocal'] as bool? ?? true;
      return isLocal ? AudioSource.asset(path) : AudioSource.uri(Uri.parse(path));
    }).toList();

    _playlist = ConcatenatingAudioSource(children: children);
    await _player.setAudioSource(_playlist!, initialIndex: math.max(0, math.min(initialIndex, children.length - 1)));
  }

  /// Add an item to the existing queue (creates a new playlist if none exists)
  Future<void> addToQueue(String path, {bool isLocal = true}) async {
    final src = isLocal ? AudioSource.asset(path) : AudioSource.uri(Uri.parse(path));
    if (_playlist == null) {
      _playlist = ConcatenatingAudioSource(children: [src]);
      await _player.setAudioSource(_playlist!);
    } else {
      await _playlist!.add(src);
    }
  }

  /// Play the queue starting at [index]
  Future<void> playQueueAtIndex(int index) async {
    await _player.seek(Duration.zero, index: index);
    await _player.play();
  }

  void pause() => _player.pause();
  void resume() => _player.play();

  Stream<bool> get playingStream => _player.playingStream;
  Stream<int?> get currentIndexStream => _player.currentIndexStream;
  Stream<SequenceState?> get sequenceStateStream => _player.sequenceStateStream;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  Future<void> dispose() => _player.dispose();
}