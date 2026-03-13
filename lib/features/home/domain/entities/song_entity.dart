class SongEntity {
  final String id;
  final String title;
  final String artist;
  final String audioSource; // URL or asset path
  final bool isLocal;

  const SongEntity({
    required this.id,
    required this.title,
    required this.artist,
    required this.audioSource,
    this.isLocal = false,
  });
}
