/// 인식한 글자(줄 단위)에서 영수증 값을 뽑는다. Flutter 에 기대지 않아 단독으로 시험할 수 있다.
class ParsedReceipt {
  const ParsedReceipt({this.paidDate, this.paidTime, this.amount, this.approval, this.address, this.storeName});

  /// '2026.12.29'
  final String? paidDate, paidTime;
  final int? amount;
  final String? approval, address, storeName;

  /// 결제 날짜와 금액을 읽지 못하면 영수증으로 보지 않는다.
  bool get isReceipt => paidDate != null && amount != null;
}

String _two(int v) => v.toString().padLeft(2, '0');

/// 비교용: 공백·기호를 빼고 소문자로
String normalizeText(String value) => value.toLowerCase().replaceAll(RegExp(r'[^0-9a-z가-힣]'), '');

/// 가게 이름의 앞 단어가 영수증 어딘가에 있으면 같은 가게로 본다. ('스타벅스 성신여대점' → '스타벅스')
bool receiptMentions(List<String> lines, String storeName) {
  final text = normalizeText(lines.join());
  final words = storeName.split(RegExp(r'\s+')).where((w) => normalizeText(w).length >= 2);
  if (words.isEmpty) return text.contains(normalizeText(storeName));
  final first = normalizeText(words.first);
  return text.contains(first.length > 5 ? first.substring(0, 5) : first);
}

ParsedReceipt parseReceipt(List<String> lines, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final date = RegExp(r'(?<!\d)(20\d{2}|\d{2})\s*[.\-/년]\s*(\d{1,2})\s*[.\-/월]\s*(\d{1,2})(?!\d)');
  final time = RegExp(r'(?<!\d)([01]?\d|2[0-3])\s*:\s*([0-5]\d)(?!\d)');
  String? paidDate, paidTime;
  for (final line in lines) {
    for (final m in date.allMatches(line)) {
      var year = int.parse(m[1]!);
      if (year < 100) year += 2000;
      final month = int.parse(m[2]!), day = int.parse(m[3]!);
      final value = DateTime(year, month, day);
      // 없는 날짜, 미래, 너무 오래된 값은 날짜가 아니다.
      if (value.month != month || value.day != day || value.isAfter(current) || year < 2020) continue;
      paidDate = '$year.${_two(month)}.${_two(day)}';
      final t = time.firstMatch(line.substring(m.end));
      if (t != null) paidTime = '${_two(int.parse(t[1]!))}:${t[2]}';
      break;
    }
    if (paidDate != null) break;
  }

  final money = RegExp(r'(?<![\d\-])(\d{1,3}(?:[,.]\s?\d{3})+|\d{3,7})\s*(?:원)?(?![\d\-:])');
  int? moneyIn(String line) {
    final found = money.allMatches(line).map((m) => int.parse(m[1]!.replaceAll(RegExp(r'[^0-9]'), ''))).where((v) => v >= 100);
    return found.isEmpty ? null : found.last;
  }

  int? amount;
  final totalLabel = RegExp(r'(합\s*계|결\s*제\s*금\s*액|총\s*액|총\s*금\s*액|받\s*을\s*금\s*액|승\s*인\s*금\s*액|판\s*매\s*금\s*액|청\s*구\s*금\s*액|total)', caseSensitive: false);
  for (var i = 0; i < lines.length; i++) {
    if (!totalLabel.hasMatch(lines[i])) continue;
    amount = moneyIn(lines[i]) ?? (i + 1 < lines.length ? moneyIn(lines[i + 1]) : null);
    if (amount != null) break;
  }
  if (amount == null) {
    // 합계 글자를 못 읽었으면 '1,000' 처럼 쉼표가 있거나 '원' 이 붙은 값 중 가장 큰 것
    final priced = RegExp(r'(?<![\d\-])(\d{1,3}(?:,\d{3})+|\d{3,7}(?=\s*원))');
    for (final line in lines) {
      for (final m in priced.allMatches(line)) {
        final value = int.parse(m[1]!.replaceAll(',', ''));
        if (amount == null || value > amount) amount = value;
      }
    }
  }

  String? first(RegExp pattern) {
    for (final line in lines) {
      final m = pattern.firstMatch(line);
      if (m != null) return m[1]!.trim();
    }
    return null;
  }

  return ParsedReceipt(
    paidDate: paidDate,
    paidTime: paidTime,
    amount: amount,
    approval: first(RegExp(r'승\s*인\s*(?:번\s*호)?\s*(?:NO\.?)?\s*[:：]?\s*(\d[\d ]{5,11}\d)'))?.replaceAll(' ', ''),
    address: first(RegExp(r'((?:서울|부산|대구|인천|광주|대전|울산|세종|경기|강원|충청|충북|충남|전라|전북|전남|경상|경북|경남|제주)\S*\s.*(?:로|길|동|가|읍|면)\s*\d.*)')) ??
        first(RegExp(r'(\S+구\s+\S+(?:로|길|동)\s*\d.*)')),
    storeName: first(RegExp(r'(?:매\s*장\s*명|가\s*맹\s*점\s*명|상\s*호\s*명?)\s*[:：\]]?\s*(\S.*)')),
  );
}

String won(int value) => '${value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}원';
