import 'package:flutter/material.dart';

import '../../core/constants/assets.dart';
import '../models/models.dart';

/// 백엔드에 가게·퀘스트 API가 아직 없어 시안의 예시 데이터를 쓴다. 좌표도 실제 매장이 아닌 예시다.
class Arts {
  static const bear = ItemArt(AppItems.bear, w: 2.7407, h: 1.3704, left: -0.2794, top: -0.1852);
  static const bed = ItemArt(AppItems.bed, w: 2.026);
  static const woodSofa = ItemArt(AppItems.woodSofa, w: 4.303, h: 2.8837, left: -0.0555);
  static const recordPlayer = ItemArt(AppItems.recordPlayer, w: 2);
  static const beigeSofa = ItemArt(AppItems.beigeSofa, w: 2, left: -0.987);
  static const espresso = ItemArt(AppItems.espresso);
  static const espressoPin = ItemArt(AppItems.espressoPin);
  static const mysteryPin = ItemArt(AppItems.mysteryPin);
  static const mystery = ItemArt(AppItems.mystery);
  static const mysteryBox = ItemArt(AppItems.mysteryBox);
  static const bookshelf = ItemArt(AppItems.bookshelf, w: 4.45, h: 2.9667, left: -3.318);
  static const toaster = ItemArt(AppItems.toaster, w: 4, h: 1.1976, top: -0.0946);
}

const mockStores = <Store>[
  Store(name: '가게명', kind: '소품샵', category: StoreCategory.spot, art: Arts.woodSofa, position: Offset(48, 214), latitude: 37.5934, longitude: 127.0158),
  Store(name: '가게명', kind: '카페', category: StoreCategory.cafe, art: Arts.bear, position: Offset(342, 227), latitude: 37.5931, longitude: 127.0205, state: PinState.quest),
  Store(
    name: '가게명',
    kind: '음식점',
    category: StoreCategory.food,
    art: Arts.mysteryPin,
    position: Offset(125, 274), latitude: 37.5926, longitude: 127.0172,
    state: PinState.undiscovered,
  ),
  Store(name: '가게명', kind: '음식점', category: StoreCategory.food, art: Arts.bed, position: Offset(63, 325), latitude: 37.5919, longitude: 127.0161, state: PinState.quest),
  Store(
    name: '가게명',
    kind: '문화시설',
    category: StoreCategory.culture,
    art: Arts.recordPlayer,
    position: Offset(145, 407), latitude: 37.5914, longitude: 127.0181,
    state: PinState.quest,
  ),
  Store(name: '가게명', kind: '문화시설', category: StoreCategory.culture, art: Arts.woodSofa, position: Offset(339, 397), latitude: 37.5917, longitude: 127.0204),
  Store(name: '가게명', kind: '카페', category: StoreCategory.cafe, art: Arts.beigeSofa, position: Offset(97, 443), latitude: 37.5908, longitude: 127.0167),
  Store(name: '가게명', kind: '카페', category: StoreCategory.cafe, art: Arts.espressoPin, position: Offset(214, 520), latitude: 37.5902, longitude: 127.0189),
];

/// 다른 사람 소식 예시. 서버 API가 생기면 바꾼다.
const megaphoneNews = <(ItemArt, String, String)>[
  (Arts.toaster, '아이템 획득', '00님이 [가게]에서 000아이템을 획득하였습니다!'),
  (Arts.recordPlayer, '아이템 획득', '00님이 [가게]에서 000아이템을 획득하였습니다!'),
  (Arts.beigeSofa, '마이 아이템 생성', '00님이 [가게]에서 000아이템을 획득하였습니다!'),
  (Arts.recordPlayer, '마이 아이템 생성', '00님이 마이아이템 000을 제작에 성공하였습니다!'),
  (Arts.bed, '아이템 획득', '00님이 [가게]에서 000아이템을 획득하였습니다!!'),
  (Arts.espressoPin, '아이템 획득', '00님이 [가게]에서 000아이템을 획득하였습니다!!'),
];
