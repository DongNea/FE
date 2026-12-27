import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../shared/models/models.dart';

/// 영수증에서 읽은 값. 사용자 데이터라 로그에 남기지 않는다.
class ReceiptInfo {
  const ReceiptInfo({
    required this.storeName,
    required this.address,
    required this.paidAt,
    required this.amount,
    required this.approvalNumber,
    required this.fingerprint,
  });
  final String storeName, address, paidAt, amount, approvalNumber;

  /// 같은 영수증 사진을 다시 쓰는지 확인하는 값
  final String fingerprint;
}

class ReceiptFailure implements Exception {
  const ReceiptFailure();
}

/// 인식(OCR) API가 아직 없어 **예시 값**을 돌려준다. API가 생기면 [recognize] 만 바꾸면 된다.
/// '영수증 1장은 1번만' 규칙은 같은 사진 파일인지로 기기 안에서 확인한다.
class ReceiptService {
  static const _key = 'used_receipts';
  static const _storage = FlutterSecureStorage();

  Future<ReceiptInfo> recognize(String path, Store? store) async {
    final List<int> bytes;
    try {
      bytes = await File(path).readAsBytes();
    } on FileSystemException {
      throw const ReceiptFailure();
    }
    await Future<void>.delayed(const Duration(seconds: 2));
    final fingerprint = _fingerprint(bytes);
    if ((await _used()).contains(fingerprint)) throw const ReceiptFailure();

    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    const days = ['월', '화', '수', '목', '금', '토', '일'];
    return ReceiptInfo(
      storeName: storeDisplayName(store),
      address: '서울 성북구 동선동 1가 00-0',
      paidAt: '${now.year}.${two(now.month)}.${two(now.day)} (${days[now.weekday - 1]}) ${two(now.hour)}:${two(now.minute)}',
      amount: '8,500원',
      approvalNumber: '1234 5678',
      fingerprint: fingerprint,
    );
  }

  Future<void> markUsed(ReceiptInfo info) async {
    final used = await _used()..add(info.fingerprint);
    await _storage.write(key: _key, value: used.join(','));
  }

  Future<Set<String>> _used() async => (await _storage.read(key: _key))?.split(',').toSet() ?? <String>{};

  String _fingerprint(List<int> bytes) {
    var hash = 0x811c9dc5;
    for (final byte in bytes) {
      hash = ((hash ^ byte) * 0x01000193) & 0xffffffff;
    }
    return '${bytes.length}-$hash';
  }
}

/// 예시 데이터의 '가게명'은 시안에 나온 매장 이름으로 보여준다.
String storeDisplayName(Store? store) => store == null || store.name == '가게명' ? '프린샌드위치' : store.name;
