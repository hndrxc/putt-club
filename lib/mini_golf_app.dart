import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'models.dart';
import 'score_screen.dart';

class PuttClubApp extends StatelessWidget {
  const PuttClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Putt Club',
      theme: buildAppTheme(),
      home: const SetupScreen(),
    );
  }
}

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  static const playerColors = [
    Color(0xFFFF8D55),
    Color(0xFF69A7DC),
    Color(0xFFE8BB4C),
    Color(0xFF9B7AC7),
    Color(0xFFE66E79),
    Color(0xFF59A891),
  ];

  final courseController = TextEditingController(text: 'Pine & Putter');
  final List<TextEditingController> playerControllers = [
    TextEditingController(text: 'You'),
    TextEditingController(),
  ];
  int holeCount = 18;

  @override
  void dispose() {
    courseController.dispose();
    for (final controller in playerControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void addPlayer() {
    if (playerControllers.length >= 6) return;
    setState(() => playerControllers.add(TextEditingController()));
  }

  void removePlayer(int index) {
    if (playerControllers.length <= 1) return;
    playerControllers.removeAt(index).dispose();
    setState(() {});
  }

  void startRound() {
    FocusManager.instance.primaryFocus?.unfocus();
    final names = playerControllers
        .map((controller) => controller.text.trim())
        .where((name) => name.isNotEmpty)
        .toList();

    if (names.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one player to tee off.')),
      );
      return;
    }

    final round = MiniGolfRound(
      courseName: courseController.text.trim().isEmpty
          ? 'Mini Golf Course'
          : courseController.text.trim(),
      holeCount: holeCount,
      players: [
        for (var index = 0; index < names.length; index++)
          Player(
            name: names[index],
            color: playerColors[index],
            holeCount: holeCount,
          ),
      ],
    );

    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => ScoreScreen(round: round)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _SetupHero(playerCount: playerControllers.length),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 36),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _SectionLabel(
                        number: '01',
                        title: 'Choose your course',
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('course-name-field'),
                        controller: courseController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Course name',
                          prefixIcon: Icon(Icons.place_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _HoleCountSelector(
                        value: holeCount,
                        onChanged: (value) => setState(() => holeCount = value),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          const Expanded(
                            child: _SectionLabel(
                              number: '02',
                              title: 'Who is playing?',
                            ),
                          ),
                          Text(
                            '${playerControllers.length}/6',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (
                        var index = 0;
                        index < playerControllers.length;
                        index++
                      ) ...[
                        _PlayerField(
                          index: index,
                          color: playerColors[index],
                          controller: playerControllers[index],
                          canRemove: playerControllers.length > 1,
                          onRemove: () => removePlayer(index),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (playerControllers.length < 6)
                        OutlinedButton.icon(
                          key: const Key('add-player-button'),
                          onPressed: addPlayer,
                          icon: const Icon(Icons.person_add_alt_1_rounded),
                          label: const Text('Add another player'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: forest,
                            side: const BorderSide(color: Color(0xFFBFCBC3)),
                            minimumSize: const Size.fromHeight(54),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      const SizedBox(height: 26),
                      FilledButton.icon(
                        key: const Key('start-round-button'),
                        onPressed: startRound,
                        icon: const Icon(Icons.sports_golf_rounded),
                        label: Text('Tee off  •  $holeCount holes'),
                        style: FilledButton.styleFrom(
                          backgroundColor: ink,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(60),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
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

class _SetupHero extends StatelessWidget {
  const _SetupHero({required this.playerCount});

  final int playerCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 285,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: forest,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(38),
          bottomRight: Radius.circular(38),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _CoursePainter()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: lime,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.golf_course_rounded,
                              size: 16,
                              color: ink,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'PUTT CLUB',
                              style: TextStyle(
                                color: ink,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$playerCount players max 6',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Text(
                    'Ready to\nroll?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      height: 0.92,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Set up your crew. We\'ll handle the math.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoursePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pale = Paint()..color = const Color(0xFF2B6B52);
    final path = Path()
      ..moveTo(size.width * 0.57, size.height)
      ..cubicTo(
        size.width * 0.52,
        size.height * 0.70,
        size.width * 0.75,
        size.height * 0.58,
        size.width * 0.66,
        size.height * 0.30,
      )
      ..cubicTo(
        size.width * 0.61,
        size.height * 0.14,
        size.width * 0.73,
        0,
        size.width * 0.82,
        0,
      )
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, pale);
    canvas.drawCircle(
      Offset(size.width * 0.80, size.height * 0.44),
      57,
      Paint()..color = const Color(0xFF194E3A),
    );
    canvas.drawCircle(
      Offset(size.width * 0.80, size.height * 0.44),
      7,
      Paint()..color = ink,
    );
    final pole = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 3;
    canvas.drawLine(
      Offset(size.width * 0.80, size.height * 0.43),
      Offset(size.width * 0.80, size.height * 0.12),
      pole,
    );
    final flag = Path()
      ..moveTo(size.width * 0.80, size.height * 0.12)
      ..lineTo(size.width * 0.91, size.height * 0.18)
      ..lineTo(size.width * 0.80, size.height * 0.23)
      ..close();
    canvas.drawPath(flag, Paint()..color = orange);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.number, required this.title});

  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          number,
          style: const TextStyle(
            color: green,
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
      ],
    );
  }
}

class _HoleCountSelector extends StatelessWidget {
  const _HoleCountSelector({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EAE2),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          for (final holes in [9, 18])
            Expanded(
              child: Semantics(
                selected: value == holes,
                button: true,
                label: '$holes holes',
                child: InkWell(
                  key: Key('holes-$holes'),
                  borderRadius: BorderRadius.circular(13),
                  onTap: () => onChanged(holes),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: value == holes ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: value == holes
                          ? const [
                              BoxShadow(
                                color: Color(0x160C241B),
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      '$holes HOLES',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: value == holes ? ink : muted,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: 0.6,
                      ),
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

class _PlayerField extends StatelessWidget {
  const _PlayerField({
    required this.index,
    required this.color,
    required this.controller,
    required this.canRemove,
    required this.onRemove,
  });

  final int index;
  final Color color;
  final TextEditingController controller;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Text(
            '${index + 1}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            key: Key('player-name-$index'),
            controller: controller,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: index == 0
                  ? 'Your name'
                  : 'Player ${index + 1} (optional)',
              suffixIcon: canRemove
                  ? IconButton(
                      tooltip: 'Remove player ${index + 1}',
                      onPressed: onRemove,
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
