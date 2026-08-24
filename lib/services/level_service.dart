class LevelService {
  static int getLevel(int xp) {
    return (xp ~/ 100) + 1;
  }

  static int xpForCurrentLevel(int xp) {
    return (xp ~/ 100) * 100;
  }

  static int xpForNextLevel(int xp) {
    return ((xp ~/ 100) + 1) * 100;
  }

  static double progress(int xp) {
    final current = xpForCurrentLevel(xp);
    return (xp - current) / 100;
  }
}
