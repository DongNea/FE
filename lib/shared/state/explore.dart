import 'dart:math';

import '../../core/theme/app_theme.dart';
import '../mock/mock_data.dart';
import '../models/models.dart';

/// 영수증 인증·퀘스트 규칙. 화면과 저장소에 기대지 않는 값만 둔다.
const maxQuestsPerDay = 3;
const suggestedQuests = 5;
const questReward = 2;

/// 가게 API가 없어 좌표와 이름으로 가게를 구분한다.
String storeId(Store store) => '${store.name}@${store.latitude.toStringAsFixed(5)},${store.longitude.toStringAsFixed(5)}';

/// 가게마다 항상 같은 시그니처 아이템. AI 생성 API가 생기면 바꾼다.
String signatureItemFor(String id) {
  const items = ['walnut_cabinet', 'desk', 'bed_check', 'nightstand', 'wall_lamp', 'mirror', 'bear', 'pot_blue'];
  return items[id.codeUnits.fold<int>(0, (sum, c) => (sum * 31 + c) & 0x7fffffff) % items.length];
}

/// 날짜를 씨앗으로 섞어서, 같은 날에는 같은 5곳이 나온다.
List<Quest> dailyQuests(List<Store> pool, String date, {Set<String> done = const {}}) {
  final sorted = [...pool]..sort((a, b) => storeId(a).compareTo(storeId(b)));
  sorted.shuffle(Random(int.parse(date.replaceAll('.', ''))));
  const arts = [Arts.bear, Arts.woodSofa, Arts.recordPlayer, Arts.bed, Arts.espresso];
  const colors = [AppColors.cardYellow, AppColors.cardPink, AppColors.cardYellow, AppColors.cardGreen, AppColors.cardBlue];
  return [
    for (final (i, store) in sorted.take(suggestedQuests).indexed)
      Quest(store: store, art: store.isReal ? ItemArt('assets/room/${signatureItemFor(storeId(store))}.png') : arts[i], color: colors[i], tickets: questReward, done: done.contains(storeId(store))),
  ];
}

class Visit {
  const Visit({
    required this.storeId,
    required this.store,
    required this.address,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.paidDate,
    required this.verifiedOn,
    required this.itemId,
    required this.key,
    this.quest = false,
    this.keywords = const [],
    String? questDay,
  }) : questDay = questDay ?? verifiedOn;
  final String storeId, store, address, itemId, key;

  /// 'yyyy.MM.dd'. 탐험 기록은 결제 날짜를 쓴다.
  final String paidDate, verifiedOn;

  /// 퀘스트에서 치는 날짜. 리셋 시간 전에 인증하면 전날이 된다.
  final String questDay;
  final int category;
  final double? latitude, longitude;
  final bool quest;
  final List<String> keywords;

  Visit withKeywords(List<String> value) => Visit(
    storeId: storeId,
    store: store,
    address: address,
    category: category,
    latitude: latitude,
    longitude: longitude,
    paidDate: paidDate,
    verifiedOn: verifiedOn,
    itemId: itemId,
    key: key,
    quest: quest,
    keywords: value,
    questDay: questDay,
  );

  Map<String, Object?> toJson() => {
    'id': storeId, 'st': store, 'a': address, 'c': category, 'lat': latitude, 'lng': longitude,
    'p': paidDate, 'v': verifiedOn, 'i': itemId, 'k': key, 'q': quest, 'w': keywords, 'd': questDay,
  };

  static Visit fromJson(Map<String, dynamic> j) => Visit(
    storeId: j['id'] as String,
    store: j['st'] as String,
    address: j['a'] as String,
    category: j['c'] as int,
    latitude: (j['lat'] as num?)?.toDouble(),
    longitude: (j['lng'] as num?)?.toDouble(),
    paidDate: j['p'] as String,
    verifiedOn: j['v'] as String,
    itemId: j['i'] as String,
    key: j['k'] as String,
    quest: j['q'] as bool,
    keywords: [for (final w in j['w'] as List) w as String],
    questDay: j['d'] as String?,
  );
}

class News {
  const News(this.itemId, this.title, this.body);
  final String itemId, title, body;
  Map<String, Object> toJson() => {'i': itemId, 't': title, 'b': body};
  static News fromJson(Map<String, dynamic> j) => News(j['i'] as String, j['t'] as String, j['b'] as String);
}

/// 일일 퀘스트 리셋 시각. 바꾼 시각은 다음 날부터 적용한다.
/// 바로 적용하면 '오늘'이 어제로 밀려서 하루 3개 제한이 다시 풀린다.
class QuestClock {
  static const defaultMinutes = 9 * 60;

  /// 자정부터 센 분
  int minutes = defaultMinutes;
  int? pendingMinutes;
  DateTime? pendingFrom;

  /// 설정 화면에 보여줄 값
  int get chosenMinutes => pendingMinutes ?? minutes;

  /// [now]에 해당하는 퀘스트 날짜. 리셋 전이면 전날이다.
  DateTime dayAt(DateTime now) {
    final from = pendingFrom;
    if (from != null && !now.isBefore(from)) {
      minutes = pendingMinutes!;
      pendingMinutes = pendingFrom = null;
    }
    final passed = now.hour * 60 + now.minute >= minutes;
    return DateTime(now.year, now.month, passed ? now.day : now.day - 1);
  }

  void change(int value, DateTime now) {
    final day = dayAt(now);
    if (value == minutes) {
      pendingMinutes = pendingFrom = null;
      return;
    }
    var from = DateTime(day.year, day.month, day.day + 1, value ~/ 60, value % 60);
    if (!from.isAfter(now)) from = DateTime(from.year, from.month, from.day + 1, value ~/ 60, value % 60);
    pendingMinutes = value;
    pendingFrom = from;
  }

  void load(Map<String, dynamic> j) {
    minutes = j['reset'] as int? ?? defaultMinutes;
    pendingMinutes = j['resetNext'] as int?;
    pendingFrom = DateTime.tryParse(j['resetFrom'] as String? ?? '');
    if (pendingFrom == null) pendingMinutes = null;
    if (pendingMinutes == null) pendingFrom = null;
  }

  Map<String, dynamic> toJson() => {'reset': minutes, 'resetNext': pendingMinutes, 'resetFrom': pendingFrom?.toIso8601String()};
}
