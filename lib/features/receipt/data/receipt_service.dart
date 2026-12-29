import 'package:flutter/services.dart';

import '../../../shared/models/models.dart';
import '../../../shared/state/game_state.dart';
import 'receipt_parser.dart';

/// 영수증에서 읽은 값. 사용자 데이터라 로그에 남기지 않는다.
class ReceiptInfo {
  const ReceiptInfo({
    required this.storeName,
    required this.address,
    required this.paidDate,
    required this.paidTime,
    required this.amount,
    required this.approvalNumber,
    required this.key,
    required this.store,
  });
  final String storeName, address, paidDate, paidTime, amount, approvalNumber;

  /// 같은 영수증을 다시 쓰는지 확인하는 값
  final String key;

  /// 지도에서 찾은 매장. 주변 가게를 못 불러온 상태면 없을 수 있다.
  final Store? store;

  String get paidAt => '$paidDate $paidTime'.trim();
}

class ReceiptFailure implements Exception {
  const ReceiptFailure(this.title, this.body);
  final String title, body;
}

/// 기기 안에서 글자를 읽는다 (iOS Vision, Android ML Kit). 사진과 인식 결과는 밖으로 보내지 않는다.
class ReceiptService {
  static const _channel = MethodChannel('dongne/ocr');

  /// 테스트용: 오늘이 아닌 영수증도 받는다.
  static const _allowOld = bool.fromEnvironment('ALLOW_OLD_RECEIPTS');

  Future<ReceiptInfo> recognize(String path, Store? store) async {
    final List<String> lines;
    try {
      lines = await _channel.invokeListMethod<String>('recognize', path) ?? const [];
    } on MissingPluginException {
      throw const ReceiptFailure('아직 지원하지 않는 기기예요', '영수증 글자 인식은 휴대폰에서만 돼요');
    } on PlatformException {
      throw const ReceiptFailure('글자를 읽지 못했어요', '잠시 후 다시 시도해주세요');
    }
    final parsed = parseReceipt(lines);
    if (!parsed.isReceipt) {
      throw const ReceiptFailure('빛 반사 · 흔들림', '결제 날짜와 금액이 보이도록 영수증 전체를 선명하게 촬영해주세요');
    }
    if (!_allowOld && parsed.paidDate != today()) {
      throw const ReceiptFailure('오늘 영수증이 아니에요', '오늘 결제한 영수증만 인증할 수 있어요');
    }

    final state = GameState.instance;
    var matched = store;
    if (matched == null) {
      // 가운데 촬영 버튼으로 들어온 경우: 지도에 있는 가게 중에서 찾는다.
      for (final place in state.places) {
        if (receiptMentions(lines, place.name)) {
          matched = place;
          break;
        }
      }
      if (matched == null && state.places.isNotEmpty) {
        throw const ReceiptFailure('등록되지 않은 매장이에요', '지도에서 가게를 고른 뒤 인증해주세요');
      }
    } else if (matched.isReal && !receiptMentions(lines, matched.name)) {
      throw ReceiptFailure('다른 가게의 영수증 같아요', "영수증에서 '${matched.name}'을(를) 찾지 못했어요");
    }

    final name = matched != null ? storeDisplayName(matched) : parsed.storeName ?? (lines.isEmpty ? '우리 동네 가게' : lines.first);
    final key = parsed.approval != null
        ? 'a:${parsed.approval}:${parsed.paidDate}'
        : '${parsed.paidDate}:${parsed.paidTime}:${parsed.amount}:${normalizeText(name)}';
    if (state.usedReceipt(key)) {
      throw const ReceiptFailure('이미 인증된 영수증', '같은 영수증은 한 번만 인증할 수 있어요');
    }

    return ReceiptInfo(
      storeName: name,
      address: matched?.address ?? parsed.address ?? '',
      paidDate: parsed.paidDate!,
      paidTime: parsed.paidTime ?? '',
      amount: won(parsed.amount!),
      approvalNumber: parsed.approval ?? '-',
      key: key,
      store: matched,
    );
  }
}

/// 예시 데이터의 '가게명'은 시안에 나온 매장 이름으로 보여준다.
String storeDisplayName(Store? store) => store == null || store.name == '가게명' ? '프린샌드위치' : store.name;
