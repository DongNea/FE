import 'package:flutter/material.dart' hide Route;
import 'package:kakao_map_sdk/kakao_map_sdk.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/constants/assets.dart';
import '../../../shared/map/marker_images.dart';
import '../../../shared/state/explore.dart';
import '../data/record_style.dart';
import 'record_painters.dart';

/// 탐험 기록 지도. 영수증으로 인증한 가게만 표시한다.
class RecordMap extends StatefulWidget {
  const RecordMap({super.key, required this.visits, required this.style, required this.onVisitTap});
  final List<Visit> visits;
  final RecordStyle style;
  final ValueChanged<Visit> onVisitTap;

  @override
  State<RecordMap> createState() => _RecordMapState();
}

class _RecordMapState extends State<RecordMap> {
  KakaoMapController? _map;
  final _pins = <Poi>[];
  Route? _route;
  Future<void> _queue = Future.value();

  /// 지도에 그릴 가게별 방문 기록 (오래된 순)
  List<List<Visit>> get _stores {
    final ordered = [...widget.visits.reversed.where((v) => v.latitude != null)]..sort((a, b) => a.paidDate.compareTo(b.paidDate));
    final byStore = <String, List<Visit>>{};
    for (final v in ordered) {
      (byStore[v.storeId] ??= []).add(v);
    }
    return byStore.values.toList();
  }

  @override
  void didUpdateWidget(RecordMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    String keys(List<Visit> v) => v.map((e) => e.key).join('|');
    if (oldWidget.style != widget.style || keys(oldWidget.visits) != keys(widget.visits)) _redraw();
  }

  void _redraw() {
    _queue = _queue.then((_) => _draw()).catchError((Object e) {
      debugPrint('기록 지도 갱신 실패: $e');
    });
  }

  Future<void> _draw() async {
    final map = _map;
    if (map == null || !mounted) return;
    final style = widget.style;
    for (final pin in _pins) {
      await pin.remove();
    }
    _pins.clear();
    await _route?.remove();
    _route = null;

    final stores = _stores;
    LatLng at(Visit v) => LatLng(v.latitude!, v.longitude!);
    if (style.line && stores.length > 1) {
      _route = await map.routeLayer.addRoute([for (final list in stores) at(list.first)], RouteStyle(style.color, 4));
    }
    for (final (index, list) in stores.indexed) {
      final icon = await visitImage(
        shape: style.shape,
        color: style.color,
        radius: (10 + list.length * 6).clamp(16, 46).toDouble(),
        label: style.dates ? list.last.paidDate.substring(5) : '',
        seed: index,
      );
      _pins.add(
        await map.labelLayer.addPoi(
          at(list.first),
          style: PoiStyle(icon: icon, anchor: const KPoint(0.5, 0.5)),
          onClick: () => widget.onVisitTap(list.last),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.hasKakaoMap) {
      return Stack(
        children: [
          Positioned.fill(child: Image.asset(AppImages.recordMap, fit: BoxFit.cover)),
          Positioned(
            left: 0,
            right: 0,
            top: 100,
            child: GestureDetector(
              onTap: widget.visits.isEmpty ? null : () => widget.onVisitTap(widget.visits.first),
              child: AspectRatio(
                aspectRatio: 390 / 420,
                child: CustomPaint(
                  painter: BlobPainter(
                    spots: spotsFrom(widget.visits),
                    shape: widget.style.shape,
                    color: widget.style.color,
                    showDates: widget.style.dates,
                    showLine: widget.style.line,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return KakaoMap(
      // 아래 시트에 가려지지 않게 중심을 남쪽으로 내려 지점들이 위쪽에 보이게 한다.
      option: const KakaoMapOption(
        position: LatLng(AppConfig.homeLatitude - 0.0029, AppConfig.homeLongitude),
        zoomLevel: AppConfig.mapZoom,
      ),
      onMapReady: (controller) {
        _map = controller;
        _pins.clear();
        _route = null;
        controller.logo.changePosition(const MapGravity(HorizontalAlign.left, VerticalAlign.top), 16, 170);
        _redraw();
      },
      onMapError: (error) => debugPrint('카카오맵 오류: $error'),
    );
  }
}
