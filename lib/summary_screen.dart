import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'models.dart';
import 'score_screen.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.round});

  final MiniGolfRound round;

  @override
  Widget build(BuildContext context) {
    final leaderboard = round.leaderboard;
    final winner = leaderboard.first;
    final tiedWinners = leaderboard
        .where((player) => player.total == winner.total)
        .toList();
    final winnerLabel = tiedWinners.length > 1
        ? '${tiedWinners.map((player) => player.name).join(' & ')} tie!'
        : '${winner.name} wins!';

    return Scaffold(
      backgroundColor: cream,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _SummaryHero(
              round: round,
              winner: winner,
              winnerLabel: winnerLabel,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 26, 18, 36),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'The final board',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 14),
                      for (var index = 0; index < leaderboard.length; index++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: LeaderboardRow(
                            position: index + 1,
                            player: leaderboard[index],
                            pars: round.pars,
                          ),
                        ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Text(
                            'Hole by hole',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Spacer(),
                          Flexible(
                            child: Text(
                              round.courseName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _ScorecardTable(round: round),
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        key: const Key('edit-scores-button'),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Edit scores'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: forest,
                          minimumSize: const Size.fromHeight(54),
                          side: const BorderSide(color: green),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        key: const Key('new-round-button'),
                        onPressed: () =>
                            Navigator.of(context)
                                .popUntil((route) => route.isFirst),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Start a new round'),
                        style: FilledButton.styleFrom(
                          backgroundColor: ink,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryHero extends StatelessWidget {
  const _SummaryHero({
    required this.round,
    required this.winner,
    required this.winnerLabel,
  });

  final MiniGolfRound round;
  final Player winner;
  final String winnerLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: forest,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Edit scores',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'FINAL SCORECARD',
                        style: TextStyle(
                          color: lime,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: lime,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.emoji_events_rounded,
                      color: ink,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    winnerLabel,
                    key: const Key('winner-heading'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 37,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${winner.total} strokes • ${formatRelativeScore(winner.relativeToPar(round.pars))} to par',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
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
}

class _ScorecardTable extends StatelessWidget {
  const _ScorecardTable({required this.round});

  final MiniGolfRound round;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDDE1DC)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFFE9EFEA)),
          columnSpacing: 22,
          horizontalMargin: 16,
          columns: [
            const DataColumn(label: Text('PLAYER')),
            for (var hole = 0; hole < round.holeCount; hole++)
              DataColumn(label: Text('${hole + 1}')),
            const DataColumn(label: Text('TOTAL')),
          ],
          rows: [
            for (final player in round.players)
              DataRow(
                cells: [
                  DataCell(
                    Text(
                      player.name,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  for (final score in player.scores)
                    DataCell(Text('${score ?? '–'}')),
                  DataCell(
                    Text(
                      '${player.total}',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
