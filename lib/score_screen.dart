import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';
import 'models.dart';
import 'summary_screen.dart';

class ScoreScreen extends StatefulWidget {
  const ScoreScreen({super.key, required this.round});

  final MiniGolfRound round;

  @override
  State<ScoreScreen> createState() => _ScoreScreenState();
}

class _ScoreScreenState extends State<ScoreScreen> {
  int currentHole = 0;
  late final ScrollController holeScrollController;
  late final ScrollController scoreScrollController;

  @override
  void initState() {
    super.initState();
    holeScrollController = ScrollController();
    scoreScrollController = ScrollController();
  }

  @override
  void dispose() {
    holeScrollController.dispose();
    scoreScrollController.dispose();
    super.dispose();
  }

  void changeScore(Player player, int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      final current = player.scores[currentHole];
      if (current == null) {
        player.scores[currentHole] = delta > 0 ? 1 : 9;
      } else {
        player.scores[currentHole] = (current + delta).clamp(1, 9);
      }
    });
  }

  void setHole(int hole) {
    setState(() => currentHole = hole);
    if (holeScrollController.hasClients) {
      holeScrollController.animateTo(
        math.max(0, hole * 50.0 - 90),
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void goNext() {
    final missing = widget.round.players
        .where((player) => player.scores[currentHole] == null)
        .toList();
    if (missing.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            missing.length == 1
                ? 'Add a score for ${missing.first.name}.'
                : 'Add a score for every player.',
          ),
        ),
      );
      return;
    }

    if (currentHole < widget.round.holeCount - 1) {
      setHole(currentHole + 1);
    } else {
      showSummary();
    }
  }

  void showSummary() {
    if (!widget.round.isComplete) {
      setHole(widget.round.completedHoles.clamp(0, widget.round.holeCount - 1));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Finish every score before the final tally.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SummaryScreen(round: widget.round),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final round = widget.round;
    final currentPar = round.pars[currentHole];

    return Scaffold(
      backgroundColor: const Color(0xFFF2F1E9),
      appBar: AppBar(
        backgroundColor: forest,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back to setup',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              round.courseName,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              '${round.holeCount}-hole round',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('leaderboard-button'),
            tooltip: 'View leaderboard',
            onPressed: () => openLeaderboard(context),
            icon: const Icon(Icons.leaderboard_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          _HoleNavigation(
            round: round,
            currentHole: currentHole,
            controller: holeScrollController,
            onSelected: setHole,
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  controller: scoreScrollController,
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'HOLE ${currentHole + 1}',
                                style: const TextStyle(
                                  color: green,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Count your strokes',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium,
                              ),
                            ],
                          ),
                        ),
                        _ParControl(
                          value: currentPar,
                          onChanged: (value) =>
                              setState(() => round.pars[currentHole] = value),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    for (final player in round.players) ...[
                      _ScoreCard(
                        player: player,
                        hole: currentHole,
                        pars: round.pars,
                        onDecrease: () => changeScore(player, -1),
                        onIncrease: () => changeScore(player, 1),
                      ),
                      const SizedBox(height: 12),
                    ],
                    _RoundPulse(round: round),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE0E3DD))),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (currentHole > 0) ...[
                    IconButton.filledTonal(
                      key: const Key('previous-hole-button'),
                      tooltip: 'Previous hole',
                      onPressed: () => setHole(currentHole - 1),
                      icon: const Icon(Icons.arrow_back_rounded),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(54, 54),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    fit: FlexFit.tight,
                    child: FilledButton(
                      key: const Key('next-hole-button'),
                      onPressed: goNext,
                      style: FilledButton.styleFrom(
                        backgroundColor: ink,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(17),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            currentHole == round.holeCount - 1
                                ? 'Final tally'
                                : 'Next hole',
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            currentHole == round.holeCount - 1
                                ? Icons.emoji_events_rounded
                                : Icons.arrow_forward_rounded,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void openLeaderboard(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => LeaderboardSheet(round: widget.round),
    );
  }
}

class _HoleNavigation extends StatelessWidget {
  const _HoleNavigation({
    required this.round,
    required this.currentHole,
    required this.controller,
    required this.onSelected,
  });

  final MiniGolfRound round;
  final int currentHole;
  final ScrollController controller;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: forest,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      minHeight: 6,
                      value: (currentHole + 1) / round.holeCount,
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      valueColor: const AlwaysStoppedAnimation(lime),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${currentHole + 1}/${round.holeCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 58,
            child: ListView.separated(
              key: const Key('hole-selector'),
              controller: controller,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: round.holeCount,
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final isActive = index == currentHole;
                final isComplete = round.players.every(
                  (player) => player.scores[index] != null,
                );
                return Semantics(
                  selected: isActive,
                  button: true,
                  label: 'Hole ${index + 1}${isComplete ? ', complete' : ''}',
                  child: InkWell(
                    key: Key('hole-${index + 1}'),
                    onTap: () => onSelected(index),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 43,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isActive ? lime : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: isActive
                            ? null
                            : Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                              ),
                      ),
                      child: isComplete && !isActive
                          ? const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: Colors.white,
                            )
                          : Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: isActive ? ink : Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _ParControl extends StatelessWidget {
  const _ParControl({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      key: const Key('par-control'),
      tooltip: 'Change par',
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final par in [2, 3, 4, 5])
          PopupMenuItem(value: par, child: Text('Par $par')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFD8DDD7)),
        ),
        child: Row(
          children: [
            Text(
              'PAR $value',
              style: const TextStyle(
                color: ink,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more_rounded, size: 18, color: green),
          ],
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.player,
    required this.hole,
    required this.pars,
    required this.onDecrease,
    required this.onIncrease,
  });

  final Player player;
  final int hole;
  final List<int> pars;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final score = player.scores[hole];
    final difference = score == null ? null : score - pars[hole];
    final initial = player.name.isEmpty
        ? '?'
        : player.name.characters.first.toUpperCase();

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: score == null
              ? const Color(0xFFE1E4DE)
              : player.color.withValues(alpha: 0.52),
          width: score == null ? 1 : 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C17372E),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: player.color.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Text(
              initial,
              style: TextStyle(
                color: Color.lerp(player.color, ink, 0.35),
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  player.holesPlayed == 0
                      ? 'Ready to putt'
                      : '${player.total} total  •  ${formatRelativeScore(player.relativeToPar(pars))}',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          _ScoreButton(
            key: Key('decrease-${player.name}'),
            tooltip: 'Decrease ${player.name}\'s score',
            icon: Icons.remove_rounded,
            onPressed: onDecrease,
          ),
          SizedBox(
            width: 48,
            child: Column(
              children: [
                Text(
                  score?.toString() ?? '–',
                  key: Key('score-${player.name}-$hole'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: score == null ? const Color(0xFFADB5B0) : ink,
                    fontSize: 28,
                    height: 1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (difference != null)
                  Text(
                    formatRelativeScore(difference),
                    style: TextStyle(
                      color: difference <= 0 ? green : orange,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
              ],
            ),
          ),
          _ScoreButton(
            key: Key('increase-${player.name}'),
            tooltip: 'Increase ${player.name}\'s score',
            icon: Icons.add_rounded,
            filled: true,
            onPressed: onIncrease,
          ),
        ],
      ),
    );
  }
}

class _ScoreButton extends StatelessWidget {
  const _ScoreButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.filled = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        backgroundColor: filled ? ink : const Color(0xFFF0F1EC),
        foregroundColor: filled ? Colors.white : ink,
      ),
      icon: Icon(icon, size: 21),
    );
  }
}

class _RoundPulse extends StatelessWidget {
  const _RoundPulse({required this.round});

  final MiniGolfRound round;

  @override
  Widget build(BuildContext context) {
    final leaders = round.leaderboard;
    final hasScores = leaders.any((player) => player.holesPlayed > 0);
    final leader = leaders.first;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: lime.withValues(alpha: 0.34),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_rounded, color: forest, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              hasScores
                  ? '${leader.name} is setting the pace at ${formatRelativeScore(leader.relativeToPar(round.pars))}.'
                  : 'Every great round starts with one tiny putt.',
              style: const TextStyle(
                color: forest,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LeaderboardSheet extends StatelessWidget {
  const LeaderboardSheet({super.key, required this.round});

  final MiniGolfRound round;

  @override
  Widget build(BuildContext context) {
    final leaderboard = round.leaderboard;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFC9CEC9),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Text(
                  'Leaderboard',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const Spacer(),
                Text(
                  '${round.completedHoles}/${round.holeCount} holes',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: leaderboard.length,
                separatorBuilder: (_, _) => const SizedBox(height: 9),
                itemBuilder: (_, index) => LeaderboardRow(
                  position: index + 1,
                  player: leaderboard[index],
                  pars: round.pars,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({
    super.key,
    required this.position,
    required this.player,
    required this.pars,
  });

  final int position;
  final Player player;
  final List<int> pars;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$position',
              style: const TextStyle(
                color: muted,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: player.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              player.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Text(
            '${player.total}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: ink,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 42,
            padding: const EdgeInsets.symmetric(vertical: 5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFE9EFEA),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              formatRelativeScore(player.relativeToPar(pars)),
              style: const TextStyle(
                color: forest,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
