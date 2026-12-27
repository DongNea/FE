import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/mock/mock_data.dart';
import '../../../shared/widgets/common.dart';

class MegaphoneScreen extends StatelessWidget {
  const MegaphoneScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppTopBar('확성기'),
    body: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: megaphoneNews.value.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
      itemBuilder: (context, i) {
        final (art, title, body) = megaphoneNews.value[i];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.fill, borderRadius: BorderRadius.circular(10)),
                child: Sprite(art, size: 46),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: ts(16, weight: semiBold)),
                    Text(body, style: ts(14)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
