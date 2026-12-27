import 'package:flutter/material.dart' hide Route;
import 'package:kakao_map_sdk/kakao_map_sdk.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/constants/assets.dart';
import '../../../shared/map/marker_images.dart';
import '../data/record_style.dart';
import 'record_painters.dart';

/// 탐험 기록 지도. 방문 지점은 백엔드 API가 생기기 전까지 예시 좌표를 쓴다.
class RecordMap extends StatefulWidget {
  const RecordMap({super.key, required this.style, required this.onVisitTap});
  final RecordStyle style;
  final VoidCallback onVisitTap;

  @override
  State<RecordMap> createState() => _RecordMapState();
}

class _RecordMapState extends State<RecordMap> {
  KakaoMapController? _map;
  final _pins = <Poi>[];
  Route? _route;
  Future<void> _queue = Future.value();

  static LatLng _toLatLng(Offset point) => LatLng(
    AppConfig.homeLatitude + (220 - point.dy) * 0.000012,
    AppConfig.homeLongitude + (point.dx - 195) * 0.000015,
  );

  @override
  void didUpdateWidget(RecordMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.style != widget.style) _redraw();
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

    if (style.line) {
      _route = await map.routeLayer.addRoute([for (final (point, _, _) in visits) _toLatLng(point)], RouteStyle(style.color, 4));
    }
    for (final (index, (point, radius, date)) in visits.indexed) {
      final icon = await visitImage(
        shape: style.shape,
        color: style.color,
        radius: radius,
        label: style.dates ? date : '',
        seed: index,
      );
      _pins.add(
        await map.labelLayer.addPoi(
          _toLatLng(point),
          style: PoiStyle(icon: icon, anchor: const KPoint(0.5, 0.5)),
          onClick: widget.onVisitTap,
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
              onTap: widget.onVisitTap,
              child: AspectRatio(
                aspectRatio: 390 / 420,
                child: CustomPaint(
                  painter: BlobPainter(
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
