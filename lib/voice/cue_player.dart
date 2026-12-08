abstract interface class CuePlayer {
  Future<void> preload(Iterable<String> clipIds);

  void play(List<String> clipIds);

  void stop();

  Future<void> dispose();
}
