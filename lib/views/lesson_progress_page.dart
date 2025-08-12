// lib/views/lesson_progress_page.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:my_flutter_app/repositories/lesson_repository.dart';
import 'package:my_flutter_app/views/LessonPronunciationPage.dart';

class LessonProgressPage extends StatefulWidget {
  final int currentLessonId; // compat (non utilisé ici)
  final int currentLessonNumber;
  final String domainId;
  final String level;

  const LessonProgressPage({
    super.key,
    required this.currentLessonId,
    required this.currentLessonNumber,
    required this.domainId,
    required this.level,
  });

  @override
  State<LessonProgressPage> createState() => _LessonProgressPageState();
}

class _LessonProgressPageState extends State<LessonProgressPage>
    with TickerProviderStateMixin {
  static const kOrange = Color(0xFFF09935);

  late final AnimationController _haloSpin;
  late final AnimationController _lineCtrl;

  List<_Node> _nodes = [];
  bool _loading = true;
  String? _error;

  // 8 sprites (se répètent si > 8) + un sprite de fin
  static const _sprites = [
    'assets/images/bear_1.png',
    'assets/images/bear_2.png',
    'assets/images/bear_3.png',
    'assets/images/bear_4.png',
    'assets/images/gift_blue.png',
    'assets/images/gift_pink.png',
    'assets/images/treasure.png',
    'assets/images/cat_next.png',
  ];
  static const _finishSprite = 'assets/images/finish_flag.png';

  @override
  void initState() {
    super.initState();
    _haloSpin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _lineCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _loadRoadmap();
  }

  @override
  void dispose() {
    _haloSpin.dispose();
    _lineCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadRoadmap() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final repo = LessonRepository();

    try {
      final map = await repo.getLessonsRoadmap(widget.domainId);
      final list = (map['lessons'] as List?) ?? [];

      if (list.isNotEmpty) {
        _nodes =
            list
                .map(
                  (e) => _Node(
                    id: (e['id'] ?? e['_id']).toString(),
                    order: ((e['order'] as num?)?.toInt() ?? 0),
                    completed: e['isCompleted'] == true,
                    unlocked: e['isUnlocked'] == true,
                  ),
                )
                .toList()
              ..sort((a, b) => a.order.compareTo(b.order));
      }

      // Fallback + normalisation à 9 leçons
      if (_nodes.isEmpty) {
        final nx = await repo.getNextLesson(widget.domainId);
        final nextId = (nx['next']?['id'] as String?) ?? 'next';
        _nodes = [
          for (var i = 1; i <= 9; i++)
            _Node(
              id: i == 2 ? nextId : 'placeholder-$i',
              order: i,
              completed: i == 1,
              unlocked: i == 2,
            ),
        ];
      } else if (_nodes.length < 9) {
        final maxOrder = _nodes
            .map((n) => n.order)
            .fold<int>(0, (a, b) => a > b ? a : b);
        for (var i = _nodes.length + 1; i <= 9; i++) {
          _nodes.add(
            _Node(
              id: 'placeholder-$i',
              order: maxOrder + (i - _nodes.length),
              completed: false,
              unlocked: false,
            ),
          );
        }
        _nodes.sort((a, b) => a.order.compareTo(b.order));
      }

      // Dernière = Finish
      final last = _nodes.last;
      _nodes[_nodes.length - 1] = last.copyWith(isFinish: true);
    } catch (e) {
      _error = "Erreur chargement: $e";
    }

    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    const bg = LinearGradient(
      colors: [Color(0xFFFFF7F0), Color(0xFFFDF5FF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(gradient: bg),
        child: SafeArea(
          child:
              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? _ErrorView(message: _error!)
                  : _LessonPathView(
                    nodes: _nodes,
                    level: widget.level,
                    domainId: widget.domainId,
                    haloSpin: _haloSpin,
                    lineCtrl: _lineCtrl,
                    sprites: _sprites,
                    finishSprite: _finishSprite,
                  ),
        ),
      ),
    );
  }
}

/* ---------- UI chemin ---------- */

class _LessonPathView extends StatelessWidget {
  final List<_Node> nodes;
  final String domainId;
  final String level;
  final AnimationController haloSpin;
  final AnimationController lineCtrl;
  final List<String> sprites;
  final String finishSprite;

  const _LessonPathView({
    required this.nodes,
    required this.domainId,
    required this.level,
    required this.haloSpin,
    required this.lineCtrl,
    required this.sprites,
    required this.finishSprite,
  });

  static const kOrange = Color(0xFFF09935);

  int get nextIndex {
    final i = nodes.indexWhere((n) => n.unlocked && !n.completed);
    return i != -1 ? i : nodes.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final maxW = c.maxWidth;
        final nodeSize = (maxW * 0.18).clamp(64.0, 96.0);
        final vGap = (nodeSize * 1.05).clamp(70.0, 110.0);
        final topPad = nodeSize * 0.95;
        // padding bas généreux pour éviter tout overflow, + inset appareil
        final bottomPad =
            nodeSize * 2.6 + MediaQuery.of(context).padding.bottom + 24;

        final leftX = nodeSize / 2 + 24;
        final rightX = maxW - nodeSize / 2 - 24;

        final points = List<Offset>.generate(nodes.length, (i) {
          final x = i.isEven ? leftX : rightX;
          final y = topPad + i * vGap;
          return Offset(x, y);
        });

        final totalHeight = topPad + (nodes.length - 1) * vGap + bottomPad;
        final hi = (nextIndex - 1).clamp(-1, nodes.length - 2);

        return Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  const Icon(Icons.pets, color: kOrange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Next up • Leçon ${nodes[nextIndex].order}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const _HeartPill(),
                ],
              ),
            ),
            const Divider(height: 1),

            // Chemin + nodes
            Expanded(
              child: AnimatedBuilder(
                animation: lineCtrl,
                builder: (ctx, __) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: SizedBox(
                      height: totalHeight,
                      width: maxW,
                      child: Stack(
                        clipBehavior:
                            Clip.none, // permet aux pastilles de dépasser sans overflow
                        children: [
                          // ligne grise + surbrillance orange animée
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(
                                painter: _PathPainter2(
                                  points: points,
                                  color: Colors.grey.shade400,
                                  highlightIndex: hi,
                                  highlightProgress: lineCtrl.value,
                                  highlightColor: kOrange,
                                ),
                              ),
                            ),
                          ),
                          // nodes
                          ...List.generate(nodes.length, (i) {
                            final p = points[i];
                            final node = nodes[i];
                            final isNext = i == nextIndex;

                            // mapping sprites: on décale de -1 pour que
                            // les images couvrent les leçons 2..9
                            int si =
                                ((i - 1) % sprites.length + sprites.length) %
                                sprites.length;

                            final spritePath =
                                node.isFinish ? finishSprite : sprites[si];

                            return Positioned(
                              left: p.dx - nodeSize / 2,
                              top: p.dy - nodeSize / 2,
                              child: SizedBox(
                                width: nodeSize, // pas de height -> s’adapte
                                child: _LessonDot(
                                  index: i,
                                  node: node,
                                  isNext: isNext,
                                  size: nodeSize,
                                  haloSpin: haloSpin,
                                  sprite: spritePath,
                                  onTap: (available) async {
                                    if (!available || node.isFinish) return;
                                    // petite anim, puis navigate
                                    lineCtrl
                                      ..stop()
                                      ..reset()
                                      ..forward();
                                    await Future.delayed(
                                      const Duration(milliseconds: 280),
                                    );
                                    if (!ctx.mounted) return;
                                    Navigator.pushReplacement(
                                      ctx,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => LessonPronunciationPage(
                                              domainId: domainId,
                                              lessonId: node.id,
                                              level: level,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/* ---------- Pastille ---------- */

class _LessonDot extends StatelessWidget {
  static const kOrange = Color(0xFFF09935);

  final int index;
  final _Node node;
  final bool isNext;
  final double size;
  final AnimationController haloSpin;
  final String sprite;
  final void Function(bool available) onTap;

  const _LessonDot({
    required this.index,
    required this.node,
    required this.isNext,
    required this.size,
    required this.haloSpin,
    required this.sprite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final available = node.unlocked;
    final completed = node.completed;

    Widget circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color:
            completed
                ? kOrange
                : (available ? Colors.white : Colors.grey.shade300),
        boxShadow: [
          if (available)
            const BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
        ],
        border: Border.all(
          color:
              completed
                  ? const Color(0xFFCE7C22)
                  : (available ? kOrange : Colors.grey.shade400),
          width: completed ? 0 : 2,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!completed)
            Padding(
              padding: EdgeInsets.all(size * 0.16),
              child: Image.asset(
                sprite,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder:
                    (ctx, __, ___) => const Icon(Icons.pets, color: kOrange),
              ),
            ),
          if (completed)
            Icon(Icons.check_rounded, color: Colors.white, size: size * 0.46),
          if (!available && !completed)
            Positioned(
              bottom: size * 0.12,
              right: size * 0.12,
              child: Icon(Icons.lock, size: size * 0.22, color: Colors.black45),
            ),
        ],
      ),
    );

    if (isNext && !completed && !node.isFinish) {
      circle = AnimatedBuilder(
        animation: haloSpin,
        builder: (ctx, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: haloSpin.value * 2 * math.pi,
                child: Container(
                  width: size + 18,
                  height: size + 18,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        Color(0x00F09935),
                        Color(0x66F09935),
                        Color(0x00F09935),
                      ],
                    ),
                  ),
                ),
              ),
              child!,
            ],
          );
        },
        child: circle,
      );
    }

    final title = node.isFinish ? "Finish" : "Leçon ${node.order}";

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => onTap(available || (isNext && !completed)),
          child: circle,
        ),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: (size * 0.17).clamp(12, 15).toDouble(),
            fontWeight: FontWeight.w600,
            color:
                completed
                    ? kOrange
                    : (available ? Colors.black87 : Colors.black38),
          ),
        ),
        if (isNext && !completed && !node.isFinish)
          const Text(
            "Commencer",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: kOrange),
          ),
      ],
    );
  }
}

/* ---------- Ligne pointillée avec highlight ---------- */

class _PathPainter2 extends CustomPainter {
  final List<Offset> points;
  final Color color;
  final int highlightIndex; // i (de i → i+1)
  final double highlightProgress; // 0..1
  final Color highlightColor;

  _PathPainter2({
    required this.points,
    required this.color,
    required this.highlightIndex,
    required this.highlightProgress,
    required this.highlightColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final base =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length - 1; i++) {
      _dashBezier(canvas, _pathFor(i), base, dash: 16, gap: 12);
    }

    if (highlightIndex >= 0 &&
        highlightIndex < points.length - 1 &&
        highlightProgress > 0) {
      final orange =
          Paint()
            ..color = highlightColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6
            ..strokeCap = StrokeCap.round;
      _dashBezier(
        canvas,
        _pathFor(highlightIndex),
        orange,
        dash: 16,
        gap: 12,
        progress: (highlightProgress.clamp(0.0, 1.0) as double),
      );
    }
  }

  Path _pathFor(int i) {
    final from = points[i];
    final to = points[i + 1];
    final midY = (from.dy + to.dy) / 2;
    final c1 = Offset(from.dx, midY);
    final c2 = Offset(to.dx, midY);
    return Path()
      ..moveTo(from.dx, from.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, to.dx, to.dy);
  }

  void _dashBezier(
    Canvas canvas,
    Path path,
    Paint paint, {
    double dash = 12,
    double gap = 8,
    double? progress,
  }) {
    for (final m in path.computeMetrics()) {
      double dist = 0;
      final maxLen = progress == null ? m.length : m.length * progress;
      while (dist < maxLen) {
        final len = math.min(dash, maxLen - dist);
        canvas.drawPath(m.extractPath(dist, dist + len), paint);
        dist += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter2 old) =>
      old.points != points ||
      old.color != color ||
      old.highlightIndex != highlightIndex ||
      old.highlightProgress != highlightProgress ||
      old.highlightColor != highlightColor;
}

/* ---------- Modèle & petits widgets ---------- */

class _Node {
  final String id;
  final int order;
  final bool completed;
  final bool unlocked;
  final bool isFinish;

  _Node({
    required this.id,
    required this.order,
    required this.completed,
    required this.unlocked,
    this.isFinish = false,
  });

  _Node copyWith({bool? isFinish}) => _Node(
    id: id,
    order: order,
    completed: completed,
    unlocked: unlocked,
    isFinish: isFinish ?? this.isFinish,
  );
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});
  @override
  Widget build(BuildContext context) =>
      Center(child: Text(message, textAlign: TextAlign.center));
}

class _HeartPill extends StatelessWidget {
  const _HeartPill();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.pink.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(Icons.favorite, size: 16, color: Colors.pink),
          SizedBox(width: 6),
          Text("5", style: TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
