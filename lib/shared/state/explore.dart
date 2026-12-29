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
  });
  final String storeId, store, address, itemId, key;

  /// 'yyyy.MM.dd'. 탐험 기록은 결제 날짜를 쓴다.
  final String paidDate, verifiedOn;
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
  );

  Map<String, Object?> toJson() => {
    'id': storeId, 'st': store, 'a': address, 'c': category, 'lat': latitude, 'lng': longitude,
    'p': paidDate, 'v': verifiedOn, 'i': itemId, 'k': key, 'q': quest, 'w': keywords,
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
  );
}

class News {
  const News(this.itemId, this.title, this.body);
  final String itemId, title, body;
  Map<String, Object> toJson() => {'i': itemId, 't': title, 'b': body};
  static News fromJson(Map<String, dynamic> j) => News(j['i'] as String, j['t'] as String, j['b'] as String);
}
