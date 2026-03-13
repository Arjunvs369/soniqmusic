import 'package:soniq/features/home/domain/entities/song_entity.dart';

final List<SongEntity> dailyFreshSongs = [
  SongEntity(
    id: '1',
    title: 'Neon Nights',
    artist: 'Vaporwave Collective',
    audioSource:
        'assets/audio/oorum_blood_dude_pradeep_ranganathan_mamitha_sai_abhyankkar_keerthiswaran_paal_dabba_mythri.mp3', // Local Asset
    isLocal: true,
  ),
  SongEntity(
    id: '2',
    title: 'Midnight Pulse',
    artist: 'Digital Ghost',
    audioSource:
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3', // Online URL
    isLocal: false,
  ),
];
