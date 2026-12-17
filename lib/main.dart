import 'package:flutter/material.dart';

void main() {
  runApp(const SnowmanApp());
}

const accent = Color(0xFFA3FF63);
const background = Color(0xFF101216);
const panel = Color(0xFF20242B);

class SnowmanApp extends StatelessWidget {
  const SnowmanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SNOWMAN',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MatchScreen(),
    );
  }
}

class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  List<int> remaining = [501, 501];
  List<int> legs = [0, 0];
  List<int> darts = [0, 0];
  List<int> points = [0, 0];
  List<int> last = [0, 0];
  List<int> maximums = [0, 0];

  int active = 0;
  int starter = 0;
  int legNumber = 1;

  String input = '';
  String message = 'GAME ON';

  final names = ['Spieler 1', 'Spieler 2'];
  final history = <Map<String, dynamic>>[];

  final singles = <int>{
    0, 25, 50,
    for (int i = 1; i <= 20; i++) i,
    for (int i = 1; i <= 20; i++) i * 2,
    for (int i = 1; i <= 20; i++) i * 3,
  };

  final doubles = <int>{
    50,
    for (int i = 1; i <= 20; i++) i * 2,
  };

  double average(int p) {
    return darts[p] == 0
        ? 0
        : points[p] * 3 / darts[p];
  }

  bool validScore(int score) {
    for (final a in singles) {
      for (final b in singles) {
        if (singles.contains(score - a - b)) {
          return true;
        }
      }
    }
    return false;
  }

  bool validFinish(int score, int count) {
    for (final d in doubles) {
      if (count == 1 && score == d) return true;
      if (count == 2 &&
          singles.contains(score - d)) return true;
      if (count == 3) {
        for (final a in singles) {
          if (singles.contains(score - d - a)) {
            return true;
          }
        }
      }
    }
    return false;
  }

  void saveState() {
    history.add({
      'remaining': [...remaining],
      'legs': [...legs],
      'darts': [...darts],
      'points': [...points],
      'last': [...last],
      'maximums': [...maximums],
      'active': active,
      'starter': starter,
      'legNumber': legNumber,
      'message': message,
    });
  }

  void undo() {
    if (history.isEmpty) return;
    final h = history.removeLast();

    setState(() {
      remaining = h['remaining'];
      legs = h['legs'];
      darts = h['darts'];
      points = h['points'];
      last = h['last'];
      maximums = h['maximums'];
      active = h['active'];
      starter = h['starter'];
      legNumber = h['legNumber'];
      message = h['message'];
      input = '';
    });
  }

  void enter(String key) {
    setState(() {
      if (key == 'C') {
        input = '';
      } else if (key == 'DEL') {
        if (input.isNotEmpty) {
          input = input.substring(0, input.length - 1);
        }
      } else if (input.length < 3) {
        input += key;
      }
    });
  }

  Future<void> submit() async {
    final score = int.tryParse(input);
    if (score == null) return;

    if (!validScore(score)) {
      setState(() {
        message = 'UNGÜLTIGER SCORE';
      });
      return;
    }

    final p = active;
    final rest = remaining[p] - score;

    if (rest == 0 && validFinish(score, 3)) {
      final count = await showDialog<int>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('DOUBLE OUT'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Mit wie vielen Darts ausgecheckt?',
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  for (int i = 1; i <= 3; i++)
                    FilledButton(
                      onPressed: validFinish(score, i)
                          ? () => Navigator.pop(ctx, i)
                          : null,
                      child: Text('$i'),
                    ),
                ],
              ),
            ],
          ),
        ),
      );

      if (count == null || !mounted) return;

      saveState();

      setState(() {
        darts[p] += count;
        points[p] += score;
        last[p] = score;
        legs[p]++;
        message = '${names[p]} GEWINNT!';
        remaining = [501, 501];
        starter = 1 - starter;
        active = starter;
        legNumber++;
        input = '';
      });

      return;
    }

    saveState();

    setState(() {
      darts[p] += 3;

      if (rest < 2) {
        last[p] = 0;
        message = 'BUST';
      } else {
        remaining[p] = rest;
        points[p] += score;
        last[p] = score;

        if (score == 180) {
          maximums[p]++;
          message = '180 MAXIMUM!';
        } else if (score >= 140) {
          message = 'GREAT SCORE!';
        } else if (score >= 100) {
          message = 'TON PLUS!';
        } else {
          message = 'GAME ON';
        }
      }

      active = 1 - active;
      input = '';
    });
  }

  Widget playerCard(int p) {
    final current = active == p;

    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: current
              ? const Color(0xFF1C3022)
              : panel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: current ? accent : Colors.white12,
            width: current ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              names[p].toUpperCase(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: current ? accent : Colors.white70,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              current ? 'AM WURF' : 'WARTET',
              style: const TextStyle(fontSize: 10),
            ),
            const SizedBox(height: 12),
            FittedBox(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  '${remaining[p]}',
                  key: ValueKey(remaining[p]),
                  style: TextStyle(
                    fontSize: 76,
                    fontWeight: FontWeight.w900,
                    color: current ? accent : Colors.white,
                  ),
                ),
              ),
            ),
            const Divider(),
            stat('LEGS', '${legs[p]}'),
            stat('AVERAGE', average(p).toStringAsFixed(2)),
            stat('LETZTER SCORE', '${last[p]}'),
            stat('180er', '${maximums[p]}'),
          ],
        ),
      ),
    );
  }

  Widget stat(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white60,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget keyButton(
    String label,
    VoidCallback action, {
    bool highlight = false,
  }) {
    return SizedBox(
      height: 54,
      child: FilledButton(
        onPressed: action,
        style: FilledButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: highlight ? accent : panel,
          foregroundColor:
              highlight ? Colors.black : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget scoreboard() {
    return Column(
      children: [
        Row(
          children: [
            playerCard(0),
            const SizedBox(width: 10),
            playerCard(1),
          ],
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) {
            return ScaleTransition(
              scale: animation,
              child: child,
            );
          },
          child: Text(
            message,
            key: ValueKey(message),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: message == 'BUST'
                  ? Colors.redAccent
                  : accent,
              fontSize: message.contains('180') ? 32 : 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
      ],
    );
  }

  Widget keypad() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Text(
                'DEINE AUFNAHME',
                style: TextStyle(
                  color: Colors.white54,
                  letterSpacing: 2,
                  fontSize: 11,
                ),
              ),
              Text(
                input.isEmpty ? '0' : input,
                style: const TextStyle(
                  fontSize: 48,
                  color: accent,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final row in [
          ['1', '2', '3', '26'],
          ['4', '5', '6', '45'],
          ['7', '8', '9', '60'],
          ['C', '0', 'DEL', '85'],
          ['100', '121', '140', '180'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                for (final key in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                      ),
                      child: keyButton(
                        key == 'DEL' ? '⌫' : key,
                        () {
                          if (key.length > 1 &&
                              key != 'DEL') {
                            setState(() => input = key);
                          } else {
                            enter(key);
                          }
                        },
                        highlight: key == '180',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton(
            onPressed: submit,
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.black,
            ),
            child: const Text(
              'SCORE BESTÄTIGEN',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        TextButton.icon(
          onPressed: history.isEmpty ? null : undo,
          icon: const Icon(Icons.undo),
          label: const Text('Rückgängig'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: background,
        title: const Text(
          'SNOWMAN',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
            color: accent,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('LEG $legNumber'),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const Text(
                    '501  /  DOUBLE OUT',
                    style: TextStyle(
                      color: Colors.white54,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (constraints.maxWidth >= 700)
                    Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Expanded(child: scoreboard()),
                        const SizedBox(width: 20),
                        Expanded(child: keypad()),
                      ],
                    )
                  else ...[
                    scoreboard(),
                    const SizedBox(height: 16),
                    keypad(),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
