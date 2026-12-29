import 'package:dongne_front/features/receipt/data/receipt_parser.dart';
import 'package:dongne_front/shared/mock/mock_data.dart';
import 'package:dongne_front/shared/state/explore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 29, 20);

  test('영수증에서 날짜·금액·승인번호를 읽는다', () {
    final r = parseReceipt([
      '[매장명] 프린샌드위치 성신여대점',
      '사업자 123-45-67890  TEL 02-123-4567',
      '서울 성북구 동선동1가 12-3',
      '거래일시 2026-12-29 18:30:11',
      '샌드위치 1 8,500',
      '합 계 8,500',
      '승인번호 1234 5678',
    ], now: now);
    expect(r.paidDate, '2026.12.29');
    expect(r.paidTime, '18:30');
    expect(r.amount, 8500);
    expect(r.approval, '12345678');
    expect(r.storeName, '프린샌드위치 성신여대점');
    expect(r.isReceipt, isTrue);
    expect(receiptMentions(['프린샌드위치 성신여대점'], '프린샌드위치 본점'), isTrue);
    expect(receiptMentions(['다른 가게'], '프린샌드위치'), isFalse);
  });

  test('영수증이 아니면 거른다', () {
    expect(parseReceipt(['안녕하세요', '02-123-4567'], now: now).isReceipt, isFalse);
  });

  test('일일 퀘스트는 5곳이고 같은 날에는 같다', () {
    final a = dailyQuests(mockStores, '2026.12.29');
    final b = dailyQuests(mockStores, '2026.12.29');
    expect(a.length, suggestedQuests);
    expect([for (final q in a) storeId(q.store)], [for (final q in b) storeId(q.store)]);
  });
}
