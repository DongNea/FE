import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../mock/mock_data.dart';
import '../models/models.dart';
import 'explore.dart';

export 'explore.dart';

/// 아이템·티켓·방 API가 아직 없어 **예시 데이터**를 기기에 저장한다.
/// API가 생기면 이 파일의 저장·불러오기만 바꾸면 된다.
enum ItemKind { furniture, prop, rug, wall }

enum ItemSource { signature, my, gacha }

const kindLabels = {ItemKind.furniture: '가구', ItemKind.prop: '소품', ItemKind.rug: '러그', ItemKind.wall: '벽장식'};
const sourceLabels = {ItemSource.signature: '시그니처 아이템', ItemSource.my: '마이 아이템', ItemSource.gacha: '가챠 아이템'};

const makeCost = 20;
const gachaCost = 10;
const maxRooms = 3;

class RoomItem {
  const RoomItem(this.id, this.name, this.asset, this.kind, this.spot);
  final String id, name, asset;
  final ItemKind kind;

  /// 369x369 방 그림 기준 기본 위치(left, top)와 한 변 길이
  final (double, double, double) spot;
}

const _room = 'assets/room';
const catalog = <RoomItem>[
  RoomItem('pot_sage', '세이지 무늬 화분', '$_room/pot_sage.png', ItemKind.prop, (119, 106, 121)),
  RoomItem('rug_flower', '아이보리 스캘럽 러그', '$_room/rug_flower.png', ItemKind.rug, (87, 179, 159)),
  RoomItem('bookshelf', '분홍 튤립 원목 책장', '$_room/bookshelf.png', ItemKind.furniture, (58, 155, 100)),
  RoomItem('bed_check', '핑크 체크 플라워 침대', '$_room/bed_check.png', ItemKind.furniture, (125, 125, 159)),
  RoomItem('nightstand', '아이보리 협탁', '$_room/nightstand.png', ItemKind.furniture, (233, 175, 90)),
  RoomItem('wall_lamp', '금빛 곡선 벽등', '$_room/wall_lamp.png', ItemKind.wall, (107, 87, 49)),
  RoomItem('shelf_plant', '포토스 벽선반', '$_room/shelf_plant.png', ItemKind.wall, (263, 117, 61)),
  RoomItem('mirror', '금빛 타원 벽거울', '$_room/mirror.png', ItemKind.wall, (58, 94, 82)),
  RoomItem('bear', '초록 리본 곰인형', '$_room/bear.png', ItemKind.prop, (101, 240, 80)),
  RoomItem('frame_flower', '파란 꽃 액자', '$_room/frame_flower.png', ItemKind.wall, (192, 64, 81)),
  RoomItem('pot_blue', '크림빛 꽃무늬 화분', '$_room/pot_blue.png', ItemKind.prop, (41, 209, 72)),
  RoomItem('basket', '리본 바구니', '$_room/basket.png', ItemKind.prop, (278, 223, 50)),
  RoomItem('desk', '앤틱한 그린 우드 테이블', '$_room/desk.png', ItemKind.furniture, (120, 170, 140)),
  RoomItem('walnut_cabinet', '고풍스러운 월넛 장식장', '$_room/walnut_cabinet.png', ItemKind.furniture, (180, 140, 100)),
];

RoomItem itemById(String id) => catalog.firstWhere((e) => e.id == id);

class Placed {
  const Placed(this.id, this.x, this.y, {this.flipped = false});
  factory Placed.initial(String id) => Placed(id, itemById(id).spot.$1, itemById(id).spot.$2);
  final String id;
  final double x, y;
  final bool flipped;

  Placed copy({double? x, double? y, bool? flipped}) => Placed(id, x ?? this.x, y ?? this.y, flipped: flipped ?? this.flipped);
  Map<String, Object> toJson() => {'id': id, 'x': x, 'y': y, 'f': flipped};
  static Placed fromJson(Map<String, dynamic> j) =>
      Placed(j['id'] as String, (j['x'] as num).toDouble(), (j['y'] as num).toDouble(), flipped: j['f'] as bool);
}

class Room {
  const Room(this.name, this.items, this.savedAt);
  final String name;
  final List<Placed> items;
  final String savedAt;

  Room copy({String? name, List<Placed>? items, String? savedAt}) => Room(name ?? this.name, items ?? this.items, savedAt ?? this.savedAt);
  Map<String, Object> toJson() => {'name': name, 'items': [for (final i in items) i.toJson()], 'at': savedAt};
  static Room fromJson(Map<String, dynamic> j) =>
      Room(j['name'] as String, [for (final i in j['items'] as List) Placed.fromJson(i as Map<String, dynamic>)], j['at'] as String);
}

class Owned {
  const Owned(this.id, this.source, this.store, this.address, this.firstAt, this.lastAt, this.visits, {this.isNew = false});
  final String id, store, address, firstAt, lastAt;
  final ItemSource source;
  final int visits;
  final bool isNew;

  Owned seen() => Owned(id, source, store, address, firstAt, lastAt, visits);
  Map<String, Object> toJson() => {'id': id, 's': source.index, 'st': store, 'a': address, 'f': firstAt, 'l': lastAt, 'v': visits, 'n': isNew};
  static Owned fromJson(Map<String, dynamic> j) => Owned(
    j['id'] as String,
    ItemSource.values[j['s'] as int],
    j['st'] as String,
    j['a'] as String,
    j['f'] as String,
    j['l'] as String,
    j['v'] as int,
    isNew: j['n'] as bool,
  );
}

String today() => _date(DateTime.now());

String _date(DateTime d) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year}.${two(d.month)}.${two(d.day)}';
}

class GameState extends ChangeNotifier {
  GameState._();
  static final instance = GameState._();
  static const _key = 'game_state';
  static const _storage = FlutterSecureStorage();

  int tickets = 45;

  final _questClock = QuestClock();

  /// 설정에서 고른 리셋 시각 (자정부터 센 분). 기본 오전 9시.
  int get questResetMinutes => _questClock.chosenMinutes;

  /// 리셋 시각 전이면 아직 어제의 퀘스트다.
  String get questDay => _date(_questClock.dayAt(DateTime.now()));

  /// 바꾼 시각은 다음 날부터 적용된다.
  void setQuestReset(int minutes) {
    _questClock.change(minutes, DateTime.now());
    _changed();
  }
  List<Owned> owned = _sampleOwned();
  List<Room> rooms = _sampleRooms();

  static List<Owned> _sampleOwned() => [
    for (final item in catalog.take(12))
      Owned(item.id, ItemSource.signature, '프린 샌드위치 봉담점', '경기 화성시 효행구 봉담읍 와우로 110 1층 101호', '2026.12.05', '2026.12.19', 3,
          isNew: item.id == 'bear'),
  ];
  static List<Room> _sampleRooms() => [Room('마이 룸 1', [for (final item in catalog.take(12)) Placed.initial(item.id)], '2026.12.19')];
  int active = 0;

  /// 영수증 인증 기록, 확성기 소식 (서버 API가 생기기 전까지 기기에만 둔다)
  List<Visit> visits = [];
  List<News> news = [];
  String nickname = '나';

  /// 카카오에서 불러온 주변 가게. 저장하지 않는다.
  List<Store> places = const [];

  /// 오늘의 퀘스트를 뽑는 가게 목록. 이동할 때마다 퀘스트가 바뀌지 않게 하루 동안 고정한다.
  /// 다만 내 위치를 모를 때 뽑았다면, 위치를 처음 알게 된 순간 한 번 바꾼다.
  List<Store> _questPool = const [];
  String _questDate = '';
  bool _questNearMe = false;

  void setPlaces(List<Store> value, {bool nearMe = false}) {
    places = value;
    if (_questPool.isEmpty || _questDate != questDay || (nearMe && !_questNearMe)) {
      _questPool = value;
      _questDate = questDay;
      _questNearMe = nearMe;
    }
    notifyListeners();
  }

  bool usedReceipt(String key) => visits.any((v) => v.key == key);
  bool visited(Store store) => visits.any((v) => v.storeId == storeId(store));
  List<Visit> visitsOf(Store store) => visits.where((v) => v.storeId == storeId(store)).toList();
  List<Visit> get completedQuests => visits.where((v) => v.quest).toList();

  /// 오늘 제안하는 퀘스트 5곳. 날짜가 바뀌면 새로 뽑힌다.
  List<Quest> get quests {
    final pool = _questPool.isEmpty ? mockStores : _questPool;
    return dailyQuests(pool, questDay, done: {for (final v in completedQuests) if (v.questDay == questDay) v.storeId});
  }

  int get questsDoneToday => completedQuests.where((v) => v.questDay == questDay).length;

  /// 영수증 인증을 기록하고 보상을 준다. 돌려주는 값은 받은 티켓 수.
  int recordVisit({required Store? store, required String name, required String address, required String paidDate, required String key}) {
    final id = store == null ? 'name:$name' : storeId(store);
    // 오늘의 퀘스트 가게에서 오늘 결제했고, 3곳을 아직 안 채웠을 때만 티켓을 준다. (한 가게는 한 번)
    final quest = paidDate == today() &&
        questsDoneToday < maxQuestsPerDay &&
        quests.any((q) => !q.done && storeId(q.store) == id);
    final itemId = signatureItemFor(id);
    visits = [
      Visit(
        storeId: id,
        store: name,
        address: address,
        category: store?.category.index ?? StoreCategory.food.index,
        latitude: store?.latitude,
        longitude: store?.longitude,
        paidDate: paidDate,
        verifiedOn: today(),
        questDay: questDay,
        itemId: itemId,
        key: key,
        quest: quest,
      ),
      ...visits,
    ];
    if (quest) tickets += questReward;
    acquire(itemId, ItemSource.signature, store: name, address: address);
    return quest ? questReward : 0;
  }

  /// 후기 키워드는 영수증 1장에 한 번만 남는다.
  void saveReview(String key, List<String> keywords) {
    visits = [for (final v in visits) v.key == key && v.keywords.isEmpty ? v.withKeywords(keywords) : v];
    _changed();
  }

  /// 같은 아이템을 두 번 자랑하지 않는다. 이미 올렸으면 false
  bool addNews(String itemId, String title, String body) {
    if (news.any((n) => n.itemId == itemId)) return false;
    news = [News(itemId, title, body), ...news];
    _changed();
    return true;
  }

  /// 계정 탈퇴: 기기에 남은 기록을 모두 지운다.
  Future<void> reset() async {
    await _storage.delete(key: _key);
    tickets = 45;
    _questClock.load(const {});
    visits = [];
    news = [];
    owned = _sampleOwned();
    rooms = _sampleRooms();
    active = 0;
    notifyListeners();
  }

  Room get room => rooms[active];
  bool owns(String id) => owned.any((o) => o.id == id);

  Future<void> load() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final loadedRooms = [for (final r in j['rooms'] as List) Room.fromJson(r as Map<String, dynamic>)];
      final loadedOwned = [for (final o in j['owned'] as List) Owned.fromJson(o as Map<String, dynamic>)];
      tickets = j['tickets'] as int;
      _questClock.load(j);
      visits = [for (final v in (j['visits'] as List? ?? const [])) Visit.fromJson(v as Map<String, dynamic>)];
      news = [for (final n in (j['news'] as List? ?? const [])) News.fromJson(n as Map<String, dynamic>)];
      owned = loadedOwned;
      rooms = loadedRooms;
      active = (j['active'] as int).clamp(0, rooms.length - 1);
      notifyListeners();
    } catch (_) {
      // 저장 형식이 달라졌으면 예시 데이터로 시작한다.
    }
  }

  void _changed() {
    notifyListeners();
    _storage
        .write(
          key: _key,
          value: jsonEncode({
            'tickets': tickets,
            ..._questClock.toJson(),
            'owned': [for (final o in owned) o.toJson()],
            'rooms': [for (final r in rooms) r.toJson()],
            'active': active,
            'visits': [for (final v in visits) v.toJson()],
            'news': [for (final n in news) n.toJson()],
          }),
        )
        .catchError((_) {});
  }

  /// 티켓이 모자라면 false
  bool spend(int cost) {
    if (tickets < cost) return false;
    tickets -= cost;
    _changed();
    return true;
  }

  void earn(int amount) {
    tickets += amount;
    _changed();
  }

  void acquire(String id, ItemSource source, {String store = '', String address = ''}) {
    final at = owned.indexWhere((o) => o.id == id);
    if (at < 0) {
      owned = [Owned(id, source, store, address, today(), today(), 1, isNew: true), ...owned];
    } else if (source == ItemSource.signature && store.isNotEmpty && owned[at].store != store) {
      // 예시 데이터에 이미 있던 아이템이면 실제로 인증한 가게 정보로 바꾼다.
      owned = [Owned(id, source, store, address, today(), today(), 1, isNew: true), ...owned.where((o) => o.id != id)];
    } else {
      final o = owned[at];
      owned = [...owned]..[at] = Owned(o.id, o.source, o.store, o.address, o.firstAt, today(), o.visits + 1, isNew: o.isNew);
    }
    _changed();
  }

  void markSeen(String id) {
    owned = [for (final o in owned) o.id == id ? o.seen() : o];
    _changed();
  }

  void saveItems(List<Placed> items) {
    rooms = [...rooms]..[active] = room.copy(items: items, savedAt: today());
    _changed();
  }

  void rename(String name) {
    rooms = [...rooms]..[active] = room.copy(name: name);
    _changed();
  }

  void addRoom() {
    if (rooms.length >= maxRooms) return;
    rooms = [...rooms, Room('마이 룸 ${rooms.length + 1}', const [], today())];
    _changed();
  }

  void apply(int index) {
    active = index;
    _changed();
  }

  void placeInRoom(String id) {
    if (room.items.any((p) => p.id == id)) return;
    saveItems([...room.items, Placed.initial(id)]);
  }
}
