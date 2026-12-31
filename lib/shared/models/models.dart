import 'package:flutter/material.dart';


enum StoreCategory { food, cafe, culture, spot }

enum PinState { normal, quest, undiscovered }

/// 스프라이트 이미지에서 잘라 쓰는 영역 (피그마의 % 값을 배율로 옮긴 것)
class ItemArt {
  const ItemArt(this.asset, {this.w = 1, this.h = 1, this.left = 0, this.top = 0});
  final String asset;
  final double w, h, left, top;
}

class Store {
  const Store({
    required this.name,
    required this.kind,
    required this.category,
    required this.art,
    required this.position,
    required this.latitude,
    required this.longitude,
    this.state = PinState.normal,
    this.address,
    this.phone,
    this.visitedAsset,
    this.bubble = false,
  });
  final String name, kind;
  final StoreCategory category;
  final ItemArt art;

  /// 390x844 시안 기준 좌표. 지도 키가 없을 때의 대체 화면에서만 쓴다.
  final Offset position;
  final double latitude, longitude;
  final PinState state;

  /// 카카오에서 가져온 실제 장소만 값이 있다.
  final String? address, phone;
  bool get isReal => address != null;

  /// 내가 인증한 가게는 받은 아이템 그림으로 핀을 바꾼다.
  final String? visitedAsset;

  /// tr('최초 방문 인증하기!', 'Verify first visit!') 말풍선을 붙일지 (가까운 미방문 가게 몇 곳만)
  final bool bubble;
  /// 지도 핀에 보여줄 상품 그림을 입힌 복사본
  Store pinned(String asset, {required PinState state, bool visited = false, bool bubble = false}) => Store(
    name: name,
    kind: kind,
    category: category,
    art: ItemArt(asset),
    position: position,
    latitude: latitude,
    longitude: longitude,
    state: state,
    address: address,
    phone: phone,
    visitedAsset: visited ? asset : null,
    bubble: bubble,
  );
}

class Quest {
  const Quest({required this.store, required this.art, required this.color, this.tickets = 2, this.done = false});
  final Store store;
  final ItemArt art;
  final Color color;
  final int tickets;
  final bool done;
}
