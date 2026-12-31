import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/data_en.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/game_ui.dart';
import '../../quest/presentation/quest_status_screen.dart';
import 'gacha_balls.dart';
import 'gacha_effects.dart';

/// 가챠 API(다른 사용자가 만든 아이템)가 없어 예시 목록에서 뽑는다.
/// 규칙: 중복은 허용, 내가 만든 마이 아이템은 제외.
List<RoomItem> _pool() {
  final mine = {for (final o in GameState.instance.owned) if (o.source == ItemSource.my) o.id};
  return [for (final id in ['walnut_cabinet', 'desk', 'pot_sage', 'rug_flower', 'mirror', 'nightstand']) if (!mine.contains(id)) itemById(id)];
}

/// GACHA-01·02 가챠 메인
class GachaScreen extends StatefulWidget {
  const GachaScreen({super.key});

  @override
  State<GachaScreen> createState() => _GachaScreenState();
}

class _GachaScreenState extends State<GachaScreen> with SingleTickerProviderStateMixin {
  /// 손잡이 돌리기(0~0.68) → 캡슐이 굴러 나오기(0.68~1)
  late final AnimationController _play = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))..addListener(_haptics);
  bool _busy = false;
  int _tick = 0;

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  void _haptics() {
    final t = _play.value;
    if (t < 0.68) {
      // 손잡이가 한 칸 돌 때마다 딸깍
      final tick = (_turns(t) * 8).floor();
      if (tick != _tick) {
        _tick = tick;
        HapticFeedback.selectionClick();
      }
    } else if (_tick >= 0) {
      _tick = -1;
      HapticFeedback.heavyImpact();
    }
  }

  double _turns(double t) => 3 * Curves.easeInOutSine.transform((t / 0.68).clamp(0, 1));

  Widget _machine() => Center(
    child: AspectRatio(
      aspectRatio: 588 / 905,
      child: LayoutBuilder(
        builder: (context, box) {
          final s = box.maxWidth / 588;
          return AnimatedBuilder(
            animation: _play,
            builder: (context, _) {
              final t = _play.value;
              final spinning = t > 0 && t < 0.68;
              final shake = spinning ? math.sin(t * 150) * 5 * math.sin(math.pi * t / 0.68) : 0.0;
              final out = ((t - 0.68) / 0.32).clamp(0.0, 1.0);
              final fall = Curves.bounceOut.transform(out);
              return Transform.translate(
                offset: Offset(shake, 0),
                child: Transform.rotate(
                  angle: shake * 0.003,
                  alignment: Alignment.bottomCenter,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 10 * s,
                        right: 10 * s,
                        bottom: -40 * s,
                        height: 110 * s,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(color: Color(0x1A856255), borderRadius: BorderRadius.all(Radius.elliptical(200, 40))),
                        ),
                      ),
                      Positioned.fill(child: Image.asset('assets/room/gacha_glass.png', fit: BoxFit.fill)),
                      Positioned(left: 35 * s, top: 122.5 * s, width: 515 * s, height: 557.5 * s, child: const GachaBalls()),
                      Positioned.fill(child: Image.asset('assets/room/gacha_body.png', fit: BoxFit.fill)),
                      Positioned(
                        left: (296 - 89) * s,
                        top: (663 - 89) * s,
                        width: 178 * s,
                        height: 178 * s,
                        child: Transform.rotate(angle: _turns(t) * math.pi * 2, child: const CustomPaint(painter: DialPainter())),
                      ),
                      if (out > 0)
                        Positioned(
                          left: (296 - 70) * s,
                          top: (770 + 90 * fall) * s,
                          child: Transform.rotate(angle: (1 - out) * -3, child: Capsule(size: 140 * s)),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    ),
  );

  void _info(BuildContext context, String title, List<String> lines) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: GameColors.cream,
      title: Text(title, style: ts(18, weight: semiBold)),
      content: SingleChildScrollView(child: Text(lines.join('\n'), style: ts(14))),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('닫기', 'Close')))],
    ),
  );

  Future<void> _draw() async {
    if (_busy) return;
    final pool = _pool();
    if (pool.isEmpty) return showNotReady(context, tr('지금은 뽑을 아이템이 없어요', 'Nothing to draw right now'));
    setState(() => _busy = true);
    final ok = await confirmSpend(context, title: tr('마이 아이템 가챠', 'My Item Gacha'), question: tr('가챠를 진행하시겠습니까?', 'Play the Gacha?'), action: tr('가챠 뽑기!', 'Draw!'), cost: gachaCost);
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    final item = pool[math.Random().nextInt(pool.length)];
    final isNew = !GameState.instance.owns(item.id);
    GameState.instance.acquire(item.id, ItemSource.gacha);
    _tick = 0;
    await _play.forward(from: 0);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    await Navigator.of(context).push(_fade(_CapsuleScreen(item: item, isNew: isNew)));
    if (!mounted) return;
    _play.reset();
    setState(() => _busy = false);
  }

  Widget _chip(String label, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(left: 5),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(color: GameColors.brown, borderRadius: BorderRadius.circular(100), border: Border.all(color: GameColors.brownLine, width: 2)),
      child: StrokeText(label, size: 13, stroke: GameColors.dark),
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
    body: PatternBackground(
      pattern: GamePattern.star,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 256,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: [0.4, 1], colors: [Colors.white, Color(0x00FFFFFF)]),
              ),
            ),
          ),
          SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    IconButton(tooltip: tr('뒤로', 'Back'), onPressed: _busy ? null : () => Navigator.pop(context), icon: const AppIcon(AppIcons.back)),
                    const Spacer(),
                    TicketBadge(onPlus: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QuestStatusScreen()))),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(tr('동네 친구가 만든\n마이 아이템 뽑기', 'Draw My Items\nby local friends'), style: ts(22, weight: semiBold, color: GameColors.dark))),
                  _chip(tr('획득 확률', 'Odds'), () => _info(context, tr('획득 확률', 'Odds'), [for (final i in _pool()) '${trData(i.name)}  ${(100 / _pool().length).toStringAsFixed(1)}%'])),
                  _chip(tr('출현 아이템', 'Prizes'), () => _info(context, tr('출현 아이템', 'Prizes'), [for (final i in _pool()) trData(i.name)])),
                ],
              ),
            ),
            Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), child: _machine())),
            SizedBox(
              height: 85,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final item in _pool())
                    Container(
                      width: 85,
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: GameColors.cream, borderRadius: BorderRadius.circular(14), border: Border.all(color: GameColors.peachLine, width: 1.5)),
                      child: Image.asset(item.asset),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AppIcon(AppIcons.ticketRed, size: 22),
                const SizedBox(width: 4),
                Text(tr('$gachaCost장 ', '$gachaCost tickets '), style: ts(14, color: GameColors.dark)),
                Text(tr('1회', '/ draw'), style: ts(14, weight: semiBold, color: const Color(0xFFFF5647))),
              ],
            ),
            Padding(padding: const EdgeInsets.fromLTRB(24, 8, 24, 12), child: GameButton(tr('가챠 뽑기', 'Draw Gacha'), onTap: _draw)),
          ],
        ),
      ),
        ],
      ),
    ),
    ),
  );
}

PageRoute<void> _fade(Widget page) => PageRouteBuilder<void>(
  transitionDuration: const Duration(milliseconds: 350),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
);

/// GACHA-03 캡슐 열기: 떨어지기 → 두근두근 → 흔들림 → 반으로 열리며 빛과 색종이
class _CapsuleScreen extends StatefulWidget {
  const _CapsuleScreen({required this.item, required this.isNew});
  final RoomItem item;
  final bool isNew;

  @override
  State<_CapsuleScreen> createState() => _CapsuleScreenState();
}

class _CapsuleScreenState extends State<_CapsuleScreen> with TickerProviderStateMixin {
  late final _drop = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  late final _idle = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
  late final _open = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  bool _burst = false;

  @override
  void initState() {
    super.initState();
    _open.addListener(() {
      if (!_burst && _open.value >= 0.45) {
        _burst = true;
        HapticFeedback.heavyImpact();
      } else if (!_burst && (_open.value * 100).floor() % 8 == 0) {
        HapticFeedback.lightImpact();
      }
    });
  }

  @override
  void dispose() {
    _drop.dispose();
    _idle.dispose();
    _open.dispose();
    super.dispose();
  }

  Future<void> _tap() async {
    if (_open.isAnimating || _open.isCompleted || !_drop.isCompleted) return;
    HapticFeedback.mediumImpact();
    await _open.forward();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(_fade(_ResultScreen(item: widget.item, isNew: widget.isNew)));
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      body: PatternBackground(
        pattern: GamePattern.star,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _tap,
          child: AnimatedBuilder(
            animation: Listenable.merge([_drop, _idle, _open]),
            builder: (context, _) {
              const size = 226.0;
              final t = _open.value;
              final charge = (t / 0.45).clamp(0.0, 1.0);
              final split = Curves.easeOutBack.transform(((t - 0.45) / 0.3).clamp(0.0, 1.0));
              final flash = ((t - 0.72) / 0.28).clamp(0.0, 1.0);
              final shake = t > 0 && t < 0.45 ? math.sin(t * 190) * 14 * charge : 0.0;
              final wobble = t == 0 && _drop.isCompleted ? math.sin(_idle.value * math.pi * 6) * 0.07 * math.max(0, 1 - _idle.value * 2) : 0.0;
              final fall = (1 - Curves.bounceOut.transform(_drop.value)) * -500;
              final waiting = t == 0 && _drop.isCompleted;
              // 화면 전체를 쓰도록 크기를 고정한다
              return SizedBox.expand(
                child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(child: ColoredBox(color: Color.fromRGBO(78, 40, 27, 0.35 * (charge - flash).clamp(0.0, 1.0)))),
                  Positioned.fill(child: CustomPaint(painter: LightPainter(angle: t * 3, strength: t <= 0.45 ? charge * 0.6 : 1))),
                  Transform.translate(
                    offset: Offset(shake, fall),
                    child: Transform.rotate(
                      angle: wobble + shake * 0.006,
                      child: Transform.scale(
                        scale: 1 + 0.08 * charge,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform.translate(
                              offset: Offset(-40 * split, -190 * split),
                              child: Transform.rotate(angle: -0.7 * split, child: const CapsuleHalf(top: true, size: size)),
                            ),
                            Transform.translate(
                              offset: Offset(25 * split, 160 * split),
                              child: Transform.rotate(angle: 0.35 * split, child: const CapsuleHalf(top: false, size: size)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (split > 0)
                    Transform.scale(scale: split, child: Image.asset(widget.item.asset, width: 190, height: 190, fit: BoxFit.contain)),
                  Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: ConfettiPainter(((t - 0.45) / 0.55).clamp(0.0, 1.0), burst: true)))),
                  if (waiting)
                    Transform.translate(
                      offset: Offset(0, -170 - math.sin(_idle.value * math.pi * 2).abs() * 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
                            decoration: BoxDecoration(color: GameColors.brownLine, borderRadius: BorderRadius.circular(5)),
                            child: Text('TOUCH!', style: ts(28, weight: semiBold, color: Colors.white)),
                          ),
                          const SizedBox(height: 0, child: OverflowBox(maxHeight: 24, child: Icon(Icons.arrow_drop_down, color: GameColors.brownLine))),
                        ],
                      ),
                    ),
                  Positioned.fill(child: IgnorePointer(child: ColoredBox(color: Color.fromRGBO(255, 255, 255, flash)))),
                ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

/// GACHA-04 획득
class _ResultScreen extends StatefulWidget {
  const _ResultScreen({required this.item, required this.isNew});
  final RoomItem item;
  final bool isNew;

  @override
  State<_ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<_ResultScreen> with TickerProviderStateMixin {
  late final _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  late final _spin = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  late final _confetti = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..forward();
  late final _banner = CurvedAnimation(parent: _intro, curve: const Interval(0, 0.7, curve: Curves.elasticOut));
  late final _pop = CurvedAnimation(parent: _intro, curve: const Interval(0.2, 1, curve: Curves.elasticOut));

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _banner.dispose();
    _pop.dispose();
    _intro.dispose();
    _spin.dispose();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PatternBackground(
      pattern: GamePattern.star,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 16),
              child: Column(
                children: [
                  ScaleTransition(scale: _banner, child: GameBanner(widget.isNew ? tr('신규 아이템 획득!', 'New Item Unlocked!') : tr('아이템 획득!', 'Item get!'))),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ItemShowcase(
                        asset: widget.item.asset,
                        name: trData(widget.item.name),
                        tags: trData(kindLabels[widget.item.kind]!),
                        badge: widget.isNew ? 'NEW!' : null,
                        spin: _spin,
                        pop: _pop,
                      ),
                    ),
                  ),
                  GameButton(tr('확정하기', 'Confirm'), onTap: () => Navigator.pop(context)),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(animation: _confetti, builder: (_, _) => CustomPaint(painter: ConfettiPainter(_confetti.value))),
            ),
          ),
        ],
      ),
    ),
  );
}
