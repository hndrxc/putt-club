import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:putt_tracker/mini_golf_app.dart';
import 'package:putt_tracker/models.dart';
import 'package:putt_tracker/score_screen.dart';
import 'package:putt_tracker/summary_screen.dart';

void main() {
  testWidgets('score screen opens on the first hole', (tester) async {
    final round = MiniGolfRound(
      courseName: 'Test Course',
      holeCount: 9,
      players: [Player(name: 'You', color: Colors.orange, holeCount: 9)],
    );

    await tester.pumpWidget(MaterialApp(home: ScoreScreen(round: round)));

    expect(find.text('HOLE 1'), findsOneWidget);
    expect(find.byKey(const Key('increase-You')), findsOneWidget);
  });

  testWidgets('sets up a round and records scores', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PuttClubApp());

    expect(find.text('Ready to\nroll?'), findsOneWidget);
    expect(find.byKey(const Key('start-round-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('holes-9')));
    await tester.enterText(find.byKey(const Key('player-name-1')), 'Mia');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('player-name-0')))
          .controller
          ?.text,
      'You',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('player-name-1')))
          .controller
          ?.text,
      'Mia',
    );
    await tester.tap(find.byKey(const Key('start-round-button')));
    await tester.pumpAndSettle();

    expect(find.byType(ScoreScreen), findsOneWidget);
    expect(find.text('HOLE 1'), findsOneWidget);
    expect(find.text('Mia'), findsOneWidget);

    await tester.tap(find.byKey(const Key('increase-You')));
    await tester.tap(find.byKey(const Key('increase-You')));
    await tester.tap(find.byKey(const Key('increase-Mia')));
    await tester.pump();

    expect(find.text('2'), findsWidgets);
    expect(find.byKey(const Key('score-Mia-0')), findsOneWidget);

    await tester.tap(find.byKey(const Key('next-hole-button')));
    await tester.pumpAndSettle();
    expect(find.text('HOLE 2'), findsOneWidget);
  });

  testWidgets('does not advance while a score is missing', (tester) async {
    await tester.pumpWidget(const PuttClubApp());
    await tester.tap(find.byKey(const Key('holes-9')));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('start-round-button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('next-hole-button')));
    await tester.pump();

    expect(find.text('HOLE 1'), findsOneWidget);
    expect(find.text('Add a score for You.'), findsOneWidget);
  });

  test('round leaderboard orders complete players by lowest score', () {
    final alex = Player(name: 'Alex', color: Colors.orange, holeCount: 2);
    final sam = Player(name: 'Sam', color: Colors.blue, holeCount: 2);
    alex.scores.setAll(0, [2, 3]);
    sam.scores.setAll(0, [1, 2]);
    final round = MiniGolfRound(
      courseName: 'Test Course',
      holeCount: 2,
      players: [alex, sam],
    );

    expect(round.isComplete, isTrue);
    expect(round.leaderboard.first.name, 'Sam');
    expect(round.leaderboard.first.total, 3);
    expect(formatRelativeScore(-1), '-1');
    expect(formatRelativeScore(0), 'E');
    expect(formatRelativeScore(2), '+2');
  });

  testWidgets('completed round shows the winner and scorecard', (tester) async {
    final alex = Player(name: 'Alex', color: Colors.orange, holeCount: 2);
    final sam = Player(name: 'Sam', color: Colors.blue, holeCount: 2);
    alex.scores.setAll(0, [2, 3]);
    sam.scores.setAll(0, [1, 2]);
    final round = MiniGolfRound(
      courseName: 'Test Course',
      holeCount: 2,
      players: [alex, sam],
    );

    await tester.pumpWidget(MaterialApp(home: SummaryScreen(round: round)));

    expect(find.text('Sam wins!'), findsOneWidget);
    expect(find.text('3 strokes • -1 to par'), findsOneWidget);
    expect(find.byKey(const Key('edit-scores-button')), findsOneWidget);
    expect(find.byKey(const Key('new-round-button')), findsOneWidget);
  });
}
