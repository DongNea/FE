import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/data_en.dart';
import '../../core/l10n/l10n.dart';
import '../../core/constants/assets.dart';
import '../../core/theme/app_theme.dart';
import '../state/game_state.dart';
import 'common.dart';

/// 방·컬렉션·가챠 화면이 같이 쓰는 게임풍 위젯 (피그마 '퍼블리싱' 섹션)
class GameColors {
  static const dark = Color(0xFF4E281B);
  static const brown = Color(0xFF997365);
  static const brownLine = Color(0xFF856255);
  static const brownFrame = Color(0xFFA68376);
  static const cream = Color(0xFFFFFCFB);
  static const creamLine = Color(0xFFFBDBCE);
  static const peach = Color(0xFFFFF5F1);
  static const peachLine = Color(0xFFFFC7B2);
  static const roomBg = Color(0xFFFFE9E1);
}

class StrokeText extends StatelessWidget {
  const StrokeText(this.text, {super.key, required this.size, required this.stroke, this.color = Colors.white});
  final String text;
  final double size;
  final Color stroke, color;

  @override
  Widget build(BuildContext context) {
    final style = ts(size, weight: semiBold, color: color);
    return Stack(
      children: [
        ExcludeSemantics(
          child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: style.fontFamily,
            fontSize: size,
            fontWeight: semiBold,
            height: style.height,
            letterSpacing: style.letterSpacing,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..strokeJoin = StrokeJoin.round
              ..color = stroke,
          ),
        ),
        ),
        Text(text, textAlign: TextAlign.center, style: style),
      ],
    );
  }
}

enum GameButtonKind { primary, secondary, tertiary }

class GameButton extends StatelessWidget {
  const GameButton(this.label, {super.key, required this.onTap, this.kind = GameButtonKind.primary, this.icon});
  final String label;
  final VoidCallback? onTap;
  final GameButtonKind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (fill, line, stroke, gloss) = switch (kind) {
      GameButtonKind.primary => (const Color(0xFFFF6557), const Color(0xFFD8493C), const Color(0xFFBE3D32), 0.15),
      GameButtonKind.secondary => (const Color(0xFFFFC7B2), const Color(0xFFFFB79C), const Color(0xFFA4573A), 0.3),
      GameButtonKind.tertiary => (const Color(0xFFC28F7C), GameColors.brown, const Color(0xFF856255), 0.15),
    };
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 56,
          decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(12), border: Border.all(color: line, width: 2)),
          padding: const EdgeInsets.all(4),
          child: DecoratedBox(
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: gloss), borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, size: 20, color: Colors.white), const SizedBox(width: 5)],
                Flexible(
                  child: FittedBox(fit: BoxFit.scaleDown, child: StrokeText(label, size: 18, stroke: stroke)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 두 버튼 한 줄
class ButtonPair extends StatelessWidget {
  const ButtonPair(this.left, this.right, {super.key});
  final Widget left, right;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: left),
      const SizedBox(width: 8),
      Expanded(child: right),
    ],
  );
}

enum GamePattern { diamond, stripe, star }

class PatternBackground extends StatelessWidget {
  const PatternBackground({super.key, this.pattern = GamePattern.diamond, required this.child});
  final GamePattern pattern;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _PatternPainter(pattern), child: child);
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter(this.pattern);
  final GamePattern pattern;

  @override
  void paint(Canvas canvas, Size size) {
    final (base, mark) = switch (pattern) {
      GamePattern.diamond => (GameColors.roomBg, const Color(0xFFFFEFE7)),
      GamePattern.stripe => (const Color(0xFFFFE9E1), const Color(0xFFFFEFE7)),
      GamePattern.star => (const Color(0xFFFFEBAE), const Color(0xFFFFF2C8)),
    };
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final paint = Paint()..color = mark;
    switch (pattern) {
      case GamePattern.diamond:
        const step = 131.0;
        for (var y = -step; y < size.height + step; y += step) {
          for (var x = -step / 2; x < size.width + step; x += step) {
            canvas.drawPath(
              Path()
                ..moveTo(x, y - 65)
                ..lineTo(x + 65, y)
                ..lineTo(x, y + 65)
                ..lineTo(x - 65, y)
                ..close(),
              paint,
            );
          }
        }
      case GamePattern.stripe:
        for (var x = 0.0; x < size.width; x += 56) {
          canvas.drawRect(Rect.fromLTWH(x, 0, 28, size.height), paint);
        }
      case GamePattern.star:
        var row = 0;
        for (var y = 40.0; y < size.height + 60; y += 96, row++) {
          for (var x = row.isEven ? 30.0 : 92.0; x < size.width + 40; x += 124) {
            final path = Path();
            for (var i = 0; i < 10; i++) {
              final a = -math.pi / 2 + i * math.pi / 5 + 0.3;
              final r = i.isEven ? 34.0 : 17.0;
              final p = Offset(x + r * math.cos(a), y + r * math.sin(a));
              i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
            }
            canvas.drawPath(path..close(), paint);
          }
        }
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) => old.pattern != pattern;
}

class TicketBadge extends StatelessWidget {
  const TicketBadge({super.key, required this.onPlus});
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: GameState.instance,
    builder: (context, _) => GestureDetector(
      onTap: onPlus,
      child: SizedBox(
        width: 86,
        height: 42,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 5,
              width: 78,
              height: 34,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [GameColors.cream, Color(0xFFFFEEDF)]),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: GameColors.brown, width: 2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AppIcon(AppIcons.ticketRed, size: 20),
                    const SizedBox(width: 5),
                    Text('${GameState.instance.tickets}', style: ts(16, weight: medium, color: GameColors.dark, height: 1.2)),
                  ],
                ),
              ),
            ),
            const Positioned(
              right: 0,
              top: 0,
              child: CircleAvatar(radius: 11, backgroundColor: AppColors.success, child: Icon(Icons.add, size: 18, color: Colors.white)),
            ),
          ],
        ),
      ),
    ),
  );
}

/// 갈색 리본 배너
class GameBanner extends StatelessWidget {
  const GameBanner(this.text, {super.key, this.width = 300, this.size = 24});
  final String text;
  final double width, size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width * 252 / 900,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(child: Image.asset('assets/room/banner.png', fit: BoxFit.fill)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.14),
          child: FittedBox(fit: BoxFit.scaleDown, child: StrokeText(text, size: size, stroke: GameColors.dark)),
        ),
      ],
    ),
  );
}

/// 양옆에 점이 있는 이름표
class NamePill extends StatelessWidget {
  const NamePill(this.text, {super.key, this.size = 20});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    const dot = CircleAvatar(radius: 3, backgroundColor: GameColors.dark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [GameColors.cream, Color(0xFFFFEBDA)]),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: GameColors.brown, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          dot,
          const SizedBox(width: 10),
          Flexible(
            child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(size, weight: semiBold, color: GameColors.dark)),
          ),
          const SizedBox(width: 10),
          dot,
        ],
      ),
    );
  }
}

class FolderTabs extends StatelessWidget {
  const FolderTabs(this.labels, {super.key, required this.selected, required this.onSelect});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < labels.length; i++)
          Flexible(
            child: GestureDetector(
              onTap: () => onSelect(i),
              child: Container(
                width: 66,
                height: i == selected ? 40 : 36,
                margin: const EdgeInsets.only(right: 3),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == selected ? GameColors.cream : GameColors.brown,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                  border: Border.all(color: GameColors.brownLine, width: 2),
                ),
                child: i == selected
                    ? Text(trData(labels[i]), style: ts(16, weight: semiBold, color: GameColors.dark, height: 1.2))
                    : StrokeText(trData(labels[i]), size: 16, stroke: GameColors.dark),
              ),
            ),
          ),
      ],
    ),
  );
}

/// 둥근 필터 버튼. 누르면 라디오 목록이 뜬다.
class FilterPill<T> extends StatelessWidget {
  const FilterPill({super.key, required this.options, required this.value, required this.onSelect, this.label});
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onSelect;
  final String? label;

  @override
  Widget build(BuildContext context) => PopupMenuButton<T>(
    onSelected: onSelect,
    color: GameColors.cream,
    position: PopupMenuPosition.under,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: GameColors.brown, width: 2)),
    itemBuilder: (_) => [
      for (final e in options.entries)
        PopupMenuItem<T>(
          value: e.key,
          height: 36,
          child: Row(
            children: [
              Icon(e.key == value ? Icons.radio_button_checked : Icons.radio_button_off, size: 18, color: GameColors.brown),
              const SizedBox(width: 6),
              Text(trData(e.value), style: ts(14, color: GameColors.dark)),
            ],
          ),
        ),
    ],
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: GameColors.cream, borderRadius: BorderRadius.circular(100), border: Border.all(color: GameColors.brown, width: 2)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(trData(label ?? options[value]!), style: ts(14, weight: semiBold, color: GameColors.dark, height: 1.2)),
          const Icon(Icons.keyboard_arrow_down, size: 18, color: GameColors.dark),
        ],
      ),
    ),
  );
}

/// 클립보드 모양 카드
class ClipboardCard extends StatelessWidget {
  const ClipboardCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.topCenter,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 35),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: GameColors.brownFrame, borderRadius: BorderRadius.circular(28), border: Border.all(color: GameColors.brownLine, width: 2)),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 30, 16, 16),
            decoration: BoxDecoration(color: GameColors.cream, borderRadius: BorderRadius.circular(22), border: Border.all(color: GameColors.creamLine, width: 2)),
            child: child,
          ),
        ),
      ),
      Image.asset('assets/room/clip.png', width: 131),
      const Positioned(top: 13, child: CircleAvatar(radius: 7, backgroundColor: Colors.white)),
    ],
  );
}

/// 티켓을 쓰기 전 확인 팝업. 확인하면 true
Future<bool> confirmSpend(BuildContext context, {required String title, required String question, required String action, required int cost, bool charge = true}) async {
  final tickets = GameState.instance.tickets;
  if (tickets < cost) {
    showNotReady(context, tr('티켓이 ${cost - tickets}장 모자라요', 'You need ${cost - tickets} more ticket(s)'));
    return false;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 30),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 22),
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
            decoration: BoxDecoration(color: GameColors.cream, borderRadius: BorderRadius.circular(26), border: Border.all(color: GameColors.brown, width: 3)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: tr('티켓 $cost', '$cost tickets'), style: const TextStyle(color: Color(0xFFFF6557))),
                      TextSpan(text: tr('개를 소모하여\n$question', ' will be used.\n$question')),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: ts(18, weight: semiBold, color: GameColors.dark),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(color: const Color(0xFFFFEFE7), borderRadius: BorderRadius.circular(12), border: Border.all(color: GameColors.roomBg)),
                  child: Column(
                    children: [
                      Text(tr('보유 재화 변동사항', 'Balance change'), style: ts(12, color: GameColors.brown)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const AppIcon(AppIcons.ticketRed, size: 20),
                          const SizedBox(width: 4),
                          Text('$tickets → ', style: ts(16, color: GameColors.dark)),
                          Text('${tickets - cost}', style: ts(16, weight: semiBold, color: GameColors.dark)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ButtonPair(
                  GameButton(tr('취소하기', 'Cancel'), kind: GameButtonKind.secondary, onTap: () => Navigator.pop(context, false)),
                  GameButton(action, onTap: () => Navigator.pop(context, true)),
                ),
              ],
            ),
          ),
          GameBanner(title, width: 220, size: 18),
        ],
      ),
    ),
  );
  return ok == true && (!charge || GameState.instance.spend(cost));
}

/// 새 아이템이 나왔을 때의 빛 + 이름표 영역
class ItemShowcase extends StatelessWidget {
  const ItemShowcase({super.key, required this.asset, required this.name, required this.tags, this.badge, this.spin, this.pop});
  final String asset, name, tags;
  final String? badge;

  /// 뒤 빛줄기 회전, 아이템 등장 확대 (가챠 결과에서만 사용)
  final Animation<double>? spin, pop;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: 350,
        height: 350,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: RotationTransition(turns: spin ?? const AlwaysStoppedAnimation(0), child: const CustomPaint(painter: _RaysPainter()))),
            ScaleTransition(scale: pop ?? const AlwaysStoppedAnimation(1), child: Image.asset(asset, width: 257, height: 257, fit: BoxFit.contain)),
            if (badge != null)
              Positioned(
                top: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 2),
                  decoration: BoxDecoration(color: GameColors.brownLine, borderRadius: BorderRadius.circular(5)),
                  child: StrokeText(badge!, size: 20, stroke: GameColors.dark),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      NamePill(name),
      const SizedBox(height: 6),
      Text(tags, style: ts(16, color: const Color(0xFF8C8C8C))),
    ],
  );
}

class _RaysPainter extends CustomPainter {
  const _RaysPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * 0.72;
    final rays = Paint()
      ..shader = const RadialGradient(colors: [Color(0xCCFFFFFF), Color(0x00FFFFFF)]).createShader(Rect.fromCircle(center: center, radius: radius));
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi / 5;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), a, math.pi / 12, true, rays);
    }
    for (final r in [0.5, 0.38, 0.22]) {
      canvas.drawCircle(center, size.width * r, Paint()..color = const Color(0x33FFFFFF));
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => false;
}
