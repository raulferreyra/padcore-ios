import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const PadCoreApp());
}

class PadCoreApp extends StatelessWidget {
  const PadCoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PadCore',
      home: ScorePage(),
    );
  }
}

class ScorePage extends StatefulWidget {
  const ScorePage({super.key});

  @override
  State<ScorePage> createState() => _ScorePageState();
}

class _ScorePageState extends State<ScorePage> {
  int pointsLeft = 0;
  int pointsRight = 0;
  int gamesLeft = 0;
  int gamesRight = 0;
  int setsLeft = 0;
  int setsRight = 0;
  bool leftServes = true;

  final List<String> pointNames = ['0', '15', '30', '40', 'AD'];
  final List<List<dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => askWhoServes());
  }

  void resetMatch() {
    pointsLeft = 0;
    pointsRight = 0;
    gamesLeft = 0;
    gamesRight = 0;
    setsLeft = 0;
    setsRight = 0;
    history.clear();
  }

  void askWhoServes() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nuevo Partido'),
          content: const Text('¿Quién saca primero?'),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  resetMatch();
                  leftServes = true;
                });
                Navigator.pop(context);
              },
              child: const Text('EQUIPO IZQUIERDA'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  resetMatch();
                  leftServes = false;
                });
                Navigator.pop(context);
              },
              child: const Text('EQUIPO DERECHA'),
            ),
          ],
        );
      },
    );
  }

  void saveState() {
    history.add([
      pointsLeft,
      pointsRight,
      gamesLeft,
      gamesRight,
      setsLeft,
      setsRight,
      leftServes,
    ]);
  }

  void undo() {
    if (history.isEmpty) return;
    setState(() {
      final state = history.removeLast();
      pointsLeft = state[0];
      pointsRight = state[1];
      gamesLeft = state[2];
      gamesRight = state[3];
      setsLeft = state[4];
      setsRight = state[5];
      leftServes = state[6];
    });
  }

  void addPoint(bool isLeft) {
    setState(() {
      saveState();

      if (isLeft) {
        if (pointsRight == 4) {
          pointsRight = 3;
        } else if (pointsLeft == 3 && pointsRight == 3) {
          pointsLeft = 4;
        } else if (pointsLeft == 4) {
          winGame(true);
        } else if (pointsLeft == 3 && pointsRight < 3) {
          winGame(true);
        } else {
          pointsLeft++;
        }
      } else {
        if (pointsLeft == 4) {
          pointsLeft = 3;
        } else if (pointsRight == 3 && pointsLeft == 3) {
          pointsRight = 4;
        } else if (pointsRight == 4) {
          winGame(false);
        } else if (pointsRight == 3 && pointsLeft < 3) {
          winGame(false);
        } else {
          pointsRight++;
        }
      }
    });
  }

  void winGame(bool isLeft) {
    pointsLeft = 0;
    pointsRight = 0;

    if (isLeft) {
      gamesLeft++;
    } else {
      gamesRight++;
    }

    leftServes = !leftServes;

    if ((gamesLeft >= 6 && gamesLeft - gamesRight >= 2) || gamesLeft == 7) {
      setsLeft++;
      gamesLeft = 0;
      gamesRight = 0;
    }

    if ((gamesRight >= 6 && gamesRight - gamesLeft >= 2) || gamesRight == 7) {
      setsRight++;
      gamesLeft = 0;
      gamesRight = 0;
    }
  }

  Widget teamPanel({required bool isLeft}) {
    final int points = isLeft ? pointsLeft : pointsRight;
    final int games = isLeft ? gamesLeft : gamesRight;
    final int sets = isLeft ? setsLeft : setsRight;
    final bool serves = isLeft ? leftServes : !leftServes;

    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isLeft ? const Color(0xFF1E3A5F) : const Color(0xFF5F1E1E),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              serves ? '● SACA' : ' ',
              style: const TextStyle(
                color: Colors.amber,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              isLeft ? 'EQUIPO IZQ' : 'EQUIPO DER',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'SETS: $sets    GAMES: $games',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            Text(
              pointNames[points],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 90,
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: undo,
                  child: const Text('-', style: TextStyle(fontSize: 28)),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () => addPoint(isLeft),
                  child: const Text('+', style: TextStyle(fontSize: 28)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'PadCore',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: askWhoServes,
                  child: const Text('NUEVO PARTIDO'),
                ),
                const SizedBox(width: 12),
              ],
            ),
            Expanded(
              child: Row(
                children: [teamPanel(isLeft: true), teamPanel(isLeft: false)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
