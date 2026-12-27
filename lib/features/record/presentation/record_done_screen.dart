import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';

class RecordDoneScreen extends StatefulWidget {
  const RecordDoneScreen({super.key, required this.preview, required this.file, required this.video});
  final Widget preview;
  final File file;
  final bool video;

  @override
  State<RecordDoneScreen> createState() => _RecordDoneScreenState();
}

class _RecordDoneScreenState extends State<RecordDoneScreen> {
  bool _saved = false;

  Future<void> _save() async {
    try {
      widget.video ? await Gal.putVideo(widget.file.path) : await Gal.putImage(widget.file.path);
      if (mounted) setState(() => _saved = true);
    } on GalException catch (e) {
      debugPrint('앨범 저장 실패: ${e.type}');
      if (mounted) showNotReady(context, '저장하지 못했어요. 사진 접근 권한을 확인해주세요');
    }
  }

  Future<void> _share() async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(widget.file.path)],
        // 아이패드는 공유 시트가 뜰 위치가 필요하다.
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppTopBar(''),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (_saved) ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(color: AppColors.fill, borderRadius: BorderRadius.circular(8)),
              child: Text(
                '앨범에 ${widget.video ? '영상' : '이미지'}을 성공적으로 저장했습니다!',
                textAlign: TextAlign.center,
                style: ts(14, weight: medium),
              ),
            ),
            const SizedBox(height: 24),
          ],
          const CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.primary,
            child: Icon(Icons.check, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 8),
          Text(
            '생성완료!\n내 기록을 자랑해봐요!',
            textAlign: TextAlign.center,
            style: ts(20, weight: semiBold),
          ),
          const SizedBox(height: 24),
          ClipRRect(borderRadius: BorderRadius.circular(16), child: widget.preview),
          const SizedBox(height: 40),
          Row(
            children: [
              Expanded(
                child: PrimaryButton('공유하기', color: AppColors.fill, textColor: AppColors.gray600, onPressed: _share),
              ),
              const SizedBox(width: 9),
              Expanded(child: PrimaryButton('저장하기', color: AppColors.black, onPressed: _save)),
            ],
          ),
        ],
      ),
    ),
  );
}
