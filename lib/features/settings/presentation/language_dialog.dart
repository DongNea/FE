import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/game_ui.dart';
import '../../../shared/widgets/language_option.dart';

/// HOME-07 언어 변경 팝업. 바꾸면 앱이 새 언어로 다시 그려진다.
Future<void> showLanguageDialog(BuildContext context) async {
  var code = L10n.locale.value;
  final chosen = await showDialog<String>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 30),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 22),
              padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
              decoration: BoxDecoration(color: GameColors.cream, borderRadius: BorderRadius.circular(26), border: Border.all(color: GameColors.brown, width: 3)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LanguageOption(badge: '가', title: '한국어', selected: code == 'ko', onTap: () => setState(() => code = 'ko')),
                  const SizedBox(height: 8),
                  LanguageOption(badge: 'A', title: 'English', selected: code == 'en', onTap: () => setState(() => code = 'en')),
                  const SizedBox(height: 24),
                  ButtonPair(
                    GameButton(tr('취소', 'Cancel'), kind: GameButtonKind.secondary, onTap: () => Navigator.pop(context)),
                    GameButton(tr('변경하기', 'Change'), onTap: () => Navigator.pop(context, code)),
                  ),
                ],
              ),
            ),
            GameBanner(tr('언어 변경', 'Change Language'), width: 220, size: 18),
          ],
        ),
      ),
    ),
  );
  if (chosen != null) await L10n.set(chosen);
}
