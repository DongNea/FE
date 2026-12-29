import 'package:flutter/material.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/game_ui.dart';
import '../../quest/presentation/quest_status_screen.dart';
import '../../record/presentation/record_style_controls.dart';

const _colors = <(String, Color)>[
  ('레드', Color(0xFFFF6557)),
  ('옐로우', Color(0xFFFFD712)),
  ('그린', Color(0xFF84DB2D)),
  ('블루', Color(0xFF3E8BFF)),
  ('퍼플', Color(0xFF8B5CF6)),
  ('블랙', Color(0xFF212121)),
];
const _materials = ['우드', '라탄', '벨벳', '패브릭', '대리석', '플라스틱', '가죽', '금속', '유리', '세라믹', '석재', '자개'];
const _moods = ['아늑한', '아기자기한', '청량한', '싱그러운', '차분한', '심플한', '모던한', '우아한', '빈티지한', '앤틱한', '클래식한', '몽환적인', '키치한'];
const _themes = ['크리스마스', '할로윈', '설날', '생일', '놀이공원', '서커스', '우주', 'Y2K', '사이버펑크', '판타지', '트로피컬', '디저트', '동화'];

/// MAKE-01~05 가구 주문서
class MakeScreen extends StatefulWidget {
  const MakeScreen({super.key});

  @override
  State<MakeScreen> createState() => _MakeScreenState();
}

class _MakeScreenState extends State<MakeScreen> {
  int _step = 0;
  Color _color = _colors.last.$2;
  final _shape = TextEditingController();
  final _material = <String>{};
  final _mood = <String>{};
  final _theme = <String>{};

  @override
  void dispose() {
    _shape.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    if (_step == 0 && _shape.text.trim().isEmpty) return showNotReady(context, '가구 형태를 입력해주세요');
    if (_step == 1 && (_material.isEmpty || _mood.isEmpty)) return showNotReady(context, '재질과 분위기를 골라주세요');
    if (_step < 2) return setState(() => _step++);
    final ok = await confirmSpend(context, title: '아이템 생성', question: '마이 아이템을 생성하시겠습니까?', action: '생성하기!', cost: makeCost, charge: false);
    if (!ok || !mounted) return;
    final tags = [..._material, ..._mood, ..._theme].join(', ');
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => MakeDoneScreen(tags: tags)));
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Align(alignment: Alignment.centerLeft, child: Text(text, style: ts(14, weight: medium, color: const Color(0xFF5F5F5F)))),
  );

  Widget _chips(List<String> all, Set<String> picked, {int max = 2}) => Align(
    alignment: Alignment.centerLeft,
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final value in all)
          GestureDetector(
            onTap: () => setState(() {
              if (!picked.remove(value)) {
                if (picked.length >= max) picked.remove(picked.first);
                picked.add(value);
              }
            }),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              decoration: BoxDecoration(
                color: picked.contains(value) ? const Color(0xFFFFE3DE) : Colors.white,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: picked.contains(value) ? const Color(0xFFFFB79C) : const Color(0xFFD9D9D9)),
              ),
              child: Text(value, style: ts(13, color: picked.contains(value) ? const Color(0xFFFF5647) : AppColors.black, height: 1.2)),
            ),
          ),
      ],
    ),
  );

  Widget _dot(Color color, {required bool selected, required VoidCallback onTap, Gradient? gradient}) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(color: color, gradient: gradient, shape: BoxShape.circle),
      // 무지개 버튼은 가운데가 하얗게 번진다
      foregroundDecoration: gradient == null ? null : const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0xE6FFFFFF), Color(0x00FFFFFF)])),
      child: selected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
    ),
  );

  List<Widget> get _fields => switch (_step) {
    0 => [
      _label('컬러'),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (_, c) in _colors) _dot(c, selected: _color == c, onTap: () => setState(() => _color = c)),
          _dot(
            Colors.white,
            gradient: const SweepGradient(colors: [Colors.red, Colors.yellow, Colors.green, Colors.cyan, Colors.blue, Colors.purple, Colors.red]),
            selected: !_colors.any((c) => c.$2 == _color),
            onTap: () async {
              final picked = await showColorGrid(context, _color);
              if (picked != null && mounted) setState(() => _color = picked);
            },
          ),
        ],
      ),
      const SizedBox(height: 24),
      _label('가구 형태'),
      TextField(
        controller: _shape,
        maxLines: 5,
        maxLength: 100,
        style: ts(14),
        decoration: InputDecoration(
          hint: Text.rich(
            TextSpan(
              text: '가구 형태를 입력해주세요\n\n',
              style: ts(14, color: const Color(0xFF5F5F5F)),
              children: [TextSpan(text: '규정에 위반되는 형태의 가구를 작성할 경우\n랜덤으로 가구가 생성됩니다.', style: ts(12, color: AppColors.gray400))],
            ),
          ),
          counterText: '',
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
        ),
      ),
    ],
    1 => [_label('재질'), _chips(_materials, _material, max: 1), const SizedBox(height: 24), _label('분위기'), _chips(_moods, _mood)],
    _ => [_label('테마 ( 선택 )'), _chips(_themes, _theme)],
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PatternBackground(
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 52,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text('마이 아이템', style: ts(18, weight: semiBold)),
                  Positioned(left: 12, child: IconButton(tooltip: '뒤로', onPressed: () => Navigator.pop(context), icon: const AppIcon(AppIcons.back))),
                  Positioned(
                    right: 20,
                    child: TicketBadge(onPlus: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QuestStatusScreen()))),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: ClipboardCard(
                  child: Column(
                    children: [
                      Text('가구 주문서', style: ts(20, weight: semiBold, color: GameColors.dark)),
                      Text('티켓 $makeCost개를 사용하여\n원하는 아이템의 디자인을 생성해요', textAlign: TextAlign.center, style: ts(12, color: const Color(0xFF8C8C8C))),
                      const SizedBox(height: 16),
                      Expanded(child: SingleChildScrollView(child: Column(children: _fields))),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text.rich(
                          TextSpan(
                            text: '${_step + 1}',
                            style: ts(16, weight: semiBold, color: GameColors.dark),
                            children: [TextSpan(text: '/3', style: ts(16, color: AppColors.gray400))],
                          ),
                        ),
                      ),
                      if (_step == 0)
                        GameButton('다음 →', onTap: _next)
                      else
                        ButtonPair(
                          GameButton('← 이전', kind: GameButtonKind.tertiary, onTap: () => setState(() => _step--)),
                          GameButton(_step == 2 ? '생성하기!' : '다음 →', onTap: _next),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// MAKE-06 생성 완료. 생성(AI) API가 없어 항상 예시 가구가 나온다.
class MakeDoneScreen extends StatelessWidget {
  const MakeDoneScreen({super.key, required this.tags});
  final String tags;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PatternBackground(
      pattern: GamePattern.star,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(tooltip: '뒤로', onPressed: () => Navigator.pop(context), icon: const AppIcon(AppIcons.back)),
              ),
              const GameBanner('나만의 아이템 완성!!'),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ItemShowcase(asset: itemById('desk').asset, name: itemById('desk').name, tags: tags),
                ),
              ),
              ButtonPair(
                GameButton(
                  '다시 생성하기',
                  kind: GameButtonKind.secondary,
                  onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const MakeScreen())),
                ),
                GameButton(
                  '확정하기',
                  onTap: () {
                    // 결과를 확정할 때만 티켓을 쓴다. 생성에 실패하거나 그냥 나가면 차감하지 않는다.
                    if (!GameState.instance.spend(makeCost)) return showNotReady(context, '티켓이 모자라요');
                    GameState.instance.acquire('desk', ItemSource.my);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
