import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_config.dart';
import '../mock/mock_data.dart';
import '../models/models.dart';

/// 카카오 로컬 API로 주어진 위치 주변의 실제 가게를 가져온다. 위치가 없으면 성신여대 기준.
class PlacesService {
  PlacesService([Dio? dio]) : _dio = dio ?? Dio(BaseOptions(baseUrl: 'https://dapi.kakao.com/v2/local/search/'));
  final Dio _dio;

  Future<List<Store>> nearby({double latitude = AppConfig.homeLatitude, double longitude = AppConfig.homeLongitude}) async {
    final at = {'x': '$longitude', 'y': '$latitude'};
    final results = await Future.wait([
      _search('category.json', {'category_group_code': 'FD6', ...at}, StoreCategory.food, '음식점'),
      _search('category.json', {'category_group_code': 'CE7', ...at}, StoreCategory.cafe, '카페'),
      _search('category.json', {'category_group_code': 'CT1', ...at}, StoreCategory.culture, '문화시설'),
      _search('keyword.json', {'query': '소품샵', ...at}, StoreCategory.spot, '소품샵'),
    ]);
    final seen = <String>{};
    return [
      for (final list in results)
        for (final (id, store) in list)
          if (seen.add(id)) store,
    ];
  }

  static StoreCategory _category(Map<String, dynamic> place, StoreCategory fallback) => switch (place['category_group_code']) {
    'FD6' => StoreCategory.food,
    'CE7' => StoreCategory.cafe,
    'CT1' => StoreCategory.culture,
    _ => fallback,
  };

  static String _kind(Map<String, dynamic> place, String fallback) {
    if (fallback != '검색 결과') return fallback;
    final last = (place['category_name'] as String? ?? '').split('>').last.trim();
    return last.isEmpty ? fallback : last;
  }

  /// 주변 목록에 없는 가게를 이름으로 찾는다. (MAP-05)
  Future<List<Store>> search(String query, {double latitude = AppConfig.homeLatitude, double longitude = AppConfig.homeLongitude}) async => [
    for (final (_, store) in await _search('keyword.json', {'query': query, 'x': '$longitude', 'y': '$latitude'}, StoreCategory.spot, '검색 결과', radius: 3000))
      store,
  ];

  Future<List<(String, Store)>> _search(String path, Map<String, String> query, StoreCategory category, String kind, {int radius = 700}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {...query, 'radius': radius, 'size': 15},
      options: Options(headers: {'Authorization': 'KakaoAK ${AppConfig.kakaoRestApiKey}'}),
    );
    return [
      for (final place in (response.data!['documents'] as List).cast<Map<String, dynamic>>())
        (
          place['id'] as String,
          Store(
            name: place['place_name'] as String,
            kind: _kind(place, kind),
            category: _category(place, category),
            art: Arts.mystery,
            position: Offset.zero,
            latitude: double.parse(place['y'] as String),
            longitude: double.parse(place['x'] as String),
            state: PinState.undiscovered,
            address: (place['road_address_name'] as String?)?.isNotEmpty == true
                ? place['road_address_name'] as String
                : place['address_name'] as String? ?? '',
            phone: place['phone'] as String?,
          ),
        ),
    ];
  }
}
