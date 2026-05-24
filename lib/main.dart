import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext c) => const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Game(),
  );
}

class Enemy {
  int lane;
  double y;

  Enemy(this.lane, this.y);
}

class Game extends StatefulWidget {
  const Game({super.key});

  @override
  State<Game> createState() => _GameState();
}

class _GameState extends State<Game> {
  final rnd = Random();
  final enemies = <Enemy>[];

  int lane = 1;
  int score = 0;
  bool run = true;
  double speed = 0.6;

  double carAngle = 0;

  Timer? loop;
  Timer? spawn;

  @override
  void initState() {
    super.initState();
    start();
  }

  void start() {
    enemies.clear();
    score = 0;
    speed = 0.6;
    lane = 1;
    carAngle = 0;
    run = true;

    spawn?.cancel();
    loop?.cancel();

    spawn = Timer.periodic(
      const Duration(milliseconds: 900),
          (_) {
        enemies.add(Enemy(rnd.nextInt(3), -0.2));
      },
    );

    loop = Timer.periodic(
      const Duration(milliseconds: 30),
          (_) => tick(),
    );
  }

  void tick() {
    if (!run) return;

    for (var e in enemies) {
      e.y += speed * 0.02;
    }

    enemies.removeWhere((e) {
      if (e.y > 1.2) {
        score++;
        return true;
      }
      return false;
    });

    for (var e in enemies) {
      if (e.lane == lane && (e.y - 0.85).abs() < 0.08) {
        run = false;
        spawn?.cancel();
        loop?.cancel();
      }
    }

    setState(() {});
  }

  double lx(int i) => 0.18 + i * 0.32;

  void resetAngle() {
    Future.delayed(
      const Duration(milliseconds: 120),
          () {
        if (mounted) {
          setState(() => carAngle = 0);
        }
      },
    );
  }

  @override
  Widget build(BuildContext c) {
    final s = MediaQuery.of(c).size;
    final w = s.width * 0.18;
    final h = w * 1.6;

    return Scaffold(
      body: Stack(
        children: [

          Positioned.fill(
            child: Image.asset(
              'assets/images/road.png',
              fit: BoxFit.cover,
            ),
          ),


          for (var e in enemies)
            Positioned(
              left: lx(e.lane) * s.width - w / 2,
              top: e.y * s.height - h / 2,
              width: w,
              height: h,
              child: Image.asset('assets/images/enemy.png'),
            ),


          AnimatedPositioned(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            left: lx(lane) * s.width - w / 2,
            top: 0.85 * s.height - h / 2,
            width: w,
            height: h,
            child: AnimatedRotation(
              turns: carAngle,
              duration: const Duration(milliseconds: 120),
              child: Image.asset('assets/images/player.png'),
            ),
          ),


          Positioned(
            top: 40,
            left: 20,
            child: Text(
              'Счёт: $score',
              style: const TextStyle(
                fontSize: 22,
                color: Colors.white,
              ),
            ),
          ),


          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                btn(Icons.arrow_left, () {
                  if (lane > 0) {
                    lane--;
                    carAngle = -0.15;
                    resetAngle();
                  }
                }),
                btn(Icons.refresh, start),
                btn(Icons.arrow_right, () {
                  if (lane < 2) {
                    lane++;
                    carAngle = 0.15;
                    resetAngle();
                  }
                }),
              ],
            ),
          ),


          if (!run)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: Center(
                  child: ElevatedButton(
                    onPressed: start,
                    child: const Text('Заново'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget btn(IconData i, VoidCallback f) {
    return GestureDetector(
      onTap: () {
        if (!run) return;
        setState(f);
      },
      child: CircleAvatar(
        radius: 36,
        backgroundColor: Colors.green,
        child: Icon(
          i,
          size: 32,
          color: Colors.white,
        ),
      ),
    );
  }
}
