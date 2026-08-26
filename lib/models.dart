import 'package:flutter/material.dart';

class Player {
  Player({required this.name, required this.color, required int holeCount})
    : scores = List<int?>.filled(holeCount, null);

  final String name;
  final Color color;
  final List<int?> scores;

  int get holesPlayed => scores.whereType<int>().length;
  int get total => scores.whereType<int>().fold(0, (sum, score) => sum + score);

  int relativeToPar(List<int> pars) {
    var relative = 0;
    for (var index = 0; index < scores.length; index++) {
      final score = scores[index];
      if (score != null) relative += score - pars[index];
    }
    return relative;
  }
}

class MiniGolfRound {
  MiniGolfRound({
    required this.courseName,
    required this.holeCount,
    required this.players,
  }) : pars = List<int>.filled(holeCount, 2);

  final String courseName;
  final int holeCount;
  final List<Player> players;
  final List<int> pars;

  bool get isComplete =>
      players.every((player) => player.holesPlayed == holeCount);

  int get completedHoles {
    for (var hole = 0; hole < holeCount; hole++) {
      if (players.any((player) => player.scores[hole] == null)) return hole;
    }
    return holeCount;
  }

  List<Player> get leaderboard {
    final sorted = [...players];
    sorted.sort((a, b) {
      final holesComparison = b.holesPlayed.compareTo(a.holesPlayed);
      if (holesComparison != 0) return holesComparison;
      return a.total.compareTo(b.total);
    });
    return sorted;
  }
}

String formatRelativeScore(int score) {
  if (score == 0) return 'E';
  return score > 0 ? '+$score' : '$score';
}
