class SongModel {
  final String title;
  final String artist;
  final String duration;
  final String audioUrl;
  final String imageUrl;

  SongModel({
    required this.title,
    required this.artist,
    required this.duration,
    required this.audioUrl,
    required this.imageUrl,
  });
}

// MOCK DATA LIST
final List<SongModel> neonNightsPlaylist = [
  SongModel(
    title: "Oorum Blood (Dude)",
    artist: "M83",
    duration: "04:28",
    audioUrl: "assets/audio/Oorum Blood Dude Pradeep Ranganathan, Mamitha Sai Abhyankkar Keerthiswaran Paal Dabba Mythri.mp3",
    imageUrl: "https://images.unsplash.com/photo-1614613535308-eb5fbd3d2c17?w=200",
  ),
  SongModel(
    title: "Nightc",
    artist: "Kavinsky",
    duration: "04:18",
    audioUrl: "assets/audio/Oorum Blood Dude Pradeep Ranganathan, Mamitha Sai Abhyankkar Keerthiswaran Paal Dabba Mythri.mp3",
    imageUrl: "https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=200",
  ),
  SongModel(
    title: "After Dark",
    artist: "Mr.Kitty",
    duration: "04:17",
    audioUrl: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3",
    imageUrl: "https://images.unsplash.com/photo-1493225255756-d9584f8606e9?w=200",
  ),
  SongModel(
    title: "Resonance",
    artist: "Home",
    duration: "03:32",
    audioUrl: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3",
    imageUrl: "https://images.unsplash.com/photo-1557683316-973673baf926?w=200",
  ),
];