import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/l10n/store_name.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/common.dart';
import '../data/receipt_service.dart';
import 'item_create_screen.dart';
import 'reward_screen.dart';
import '../../../shared/state/game_state.dart';

/// 스캔 중 → 인증 정보 확인. 인식에 실패하면 이유를 돌려주며 닫힌다.
class ReceiptScanScreen extends StatefulWidget {
  const ReceiptScanScreen({super.key, required this.path, this.store});
  final String path;
  final Store? store;

  @override
  State<ReceiptScanScreen> createState() => _ReceiptScanScreenState();
}

class _ReceiptScanScreenState extends State<ReceiptScanScreen> with SingleTickerProviderStateMixin {
  final _service = ReceiptService();
  late final _bob = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  ReceiptInfo? _info;
  bool _confirming = false;

  @override
  void initState() {
    super.initState();
    _recognize();
  }

  Future<void> _recognize() async {
    try {
      final info = await _service.recognize(widget.path, widget.store);
      if (!mounted) return;
      _bob.stop();
      setState(() => _info = info);
    } on ReceiptFailure catch (failure) {
      // 사용자가 이미 뒤로 나갔으면 다른 화면을 닫지 않는다.
      if (mounted) Navigator.pop(context, failure);
    }
  }

  Future<void> _confirm() async {
    setState(() => _confirming = true);
    final info = _info!;
    final state = GameState.instance;
    final store = info.store;
    // 처음 인증하는 가게면 시그니처 아이템 생성 연출부터 보여준다.
    final firstVisit = store == null || !state.visited(store);
    final tickets = state.recordVisit(store: store, name: info.storeName, address: info.address, paidDate: info.paidDate, key: info.key);
    final reward = RewardScreen(storeName: info.storeName, receiptKey: info.key, itemId: state.visits.first.itemId, tickets: tickets);
    // 인증이 끝나면 카메라·확인 화면은 지워서, 뒤로 가면 지도로 돌아간다.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => firstVisit ? ItemCreateScreen(storeName: info.storeName, item: itemById(reward.itemId).asset, next: reward) : reward),
      (route) => route.isFirst,
    );
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppTopBar(info == null ? '' : tr('인증 정보 확인', 'Confirm Details')),
      body: SafeArea(child: info == null ? _scanning() : _result(info)),
    );
  }

  Widget _scanning() {
    Widget line(double width) => Container(
      width: width,
      height: 13,
      margin: const EdgeInsets.only(bottom: 7),
      decoration: BoxDecoration(color: const Color(0xFFE9EBF2), borderRadius: BorderRadius.circular(5)),
    );
    return Align(
      alignment: Alignment.topCenter,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 390,
          height: 460,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 20,
                child: Text(tr('영수증 정보 스캔 중....', 'Scanning receipt...'), textAlign: TextAlign.center, style: ts(22, weight: semiBold, height: 1.4)),
              ),
              Positioned(
                left: 80,
                top: 127,
                child: Container(
                  width: 229,
                  height: 282,
                  padding: const EdgeInsets.fromLTRB(15, 22, 15, 0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE0E5EC)),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.white, Color(0xFFEFF1F4)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          'RECEIPT',
                          style: ts(16, weight: semiBold, color: const Color(0xFFA1ADC0)).copyWith(letterSpacing: 2.9),
                        ),
                      ),
                      const SizedBox(height: 30),
                      line(197),
                      line(197),
                      line(95),
                      const SizedBox(height: 17),
                      line(197),
                      line(95),
                    ],
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _bob,
                builder: (_, child) => Positioned(left: 204 - _bob.value * 40, top: 257 + _bob.value * 14, child: child!),
                child: SvgPicture.asset(AppIcons.receiptMagnifier, width: 189, height: 206),
              ),
              Positioned(left: 317, top: 254, child: SvgPicture.asset(AppIcons.receiptStar, width: 35, height: 35)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _result(ReceiptInfo info) {
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Text(label, style: ts(16, weight: medium, color: const Color(0xFF997365))),
          const SizedBox(width: 12),
          Expanded(
            child: Text(value, textAlign: TextAlign.right, style: ts(16, weight: semiBold)),
          ),
        ],
      ),
    );
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            children: [
              Text(tr('영수증 내용을 스캔했어요\n내용을 확인해주세요', 'We scanned your receipt\nPlease check the details'), style: ts(22, weight: semiBold, color: const Color(0xFF4E281B), height: 1.4)),
              const SizedBox(height: 31),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(File(widget.path), height: 206, width: double.infinity, fit: BoxFit.cover),
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5F1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFBDBCE)),
                ),
                child: Column(
                  children: [
                    row(tr('매장명', 'Shop'), storeLabel(info.storeName)),
                    row(tr('주소', 'Address'), info.address),
                    row(tr('결제 일시', 'Paid on'), info.paidAt),
                    row(tr('결제 금액', 'Amount'), info.amount),
                    row(tr('승인 번호', 'Approval No.'), info.approvalNumber),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  tr('다시 촬영', 'Retake'),
                  color: const Color(0xFFF7F8FB),
                  textColor: AppColors.gray600,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: PrimaryButton(tr('인증하기', 'Verify'), onPressed: _confirming ? null : _confirm)),
            ],
          ),
        ),
      ],
    );
  }
}
