const builtInMusic = [
  (
    title: 'Dancing All Night',
    stem: 'Dancing_All_Night',
    cover: 'dancing_all_night_cover',
  ),
  (title: "Can't Stop", stem: 'Cant_Stop', cover: 'cant_stop_cover'),
  (
    title: 'Holiday Wishes',
    stem: 'Holiday_Wishes',
    cover: 'holiday_wishes_cover',
  ),
];

extension BuiltInTrackAssets on ({String title, String stem, String cover}) {
  String get path => 'audio/$stem.m4a';
  String get artwork => 'assets/images/workouts/$cover.webp';
}

String? resolveSavedMusicPath(String? saved) {
  for (final track in builtInMusic) {
    if (saved == 'audio/${track.stem}.wav') return track.path;
  }
  return saved;
}
