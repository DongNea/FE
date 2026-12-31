import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kakao_map_sdk/kakao_map_sdk.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/map/marker_images.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/store_pin.dart';

/// 가게 핀이 올라간 지도. 카카오 네이티브 앱 키가 없으면 시안 지도 이미지를 보여준다.
class StoreMap extends StatefulWidget {
  const StoreMap({super.key, required this.stores, required this.onStoreTap});
  final List<Store> stores;
  final ValueChanged<Store> onStoreTap;

  @override
  State<StoreMap> createState() => StoreMapState();
}

class StoreMapState extends State<StoreMap> {
  KakaoMapController? _map;
  final _pins = <Poi>[];
  Poi? _me;
  LatLng? _pendingMe;
  Future<void> _queue = Future.value();
  bool _failed = false;

  // 언어가 바뀌면 핀의 이름과 말풍선을 다시 그린다.
  @override
  void initState() {
    super.initState();
    L10n.locale.addListener(_redraw);
  }

  @override
  void dispose() {
    L10n.locale.removeListener(_redraw);
    super.dispose();
  }

  @override
  void didUpdateWidget(StoreMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 화면이 다시 그려질 때마다 핀을 새로 올리지 않게 내용으로 비교한다.
    List<String> keys(List<Store> stores) => [for (final s in stores) '${s.latitude},${s.longitude},${s.art.asset},${s.state.name},${s.visitedAsset}'];
    if (!listEquals(keys(oldWidget.stores), keys(widget.stores))) _redraw();
  }

  /// 검색 결과 등 특정 위치로 지도를 옮긴다.
  void focus(double latitude, double longitude) => _enqueue(() async {
    await _map?.moveCamera(
      CameraUpdate.newCenterPosition(LatLng(latitude, longitude), zoomLevel: AppConfig.mapZoom),
      animation: const CameraAnimation(300),
    );
  });

  /// 겹쳐 실행되면 핀이 중복되므로 순서대로 처리한다.
  void _enqueue(Future<void> Function() task) {
    _queue = _queue.then((_) async {
      if (!mounted) return;
      await task();
    }).catchError((Object e) {
      debugPrint('지도 갱신 실패: $e');
    });
  }

  void _redraw() => _enqueue(() async {
    final map = _map;
    if (map == null) return;
    for (final pin in _pins) {
      await pin.remove();
    }
    _pins.clear();
    for (final store in widget.stores) {
      final style = await _pinStyle(store);
      _pins.add(
        await map.labelLayer.addPoi(
          LatLng(store.latitude, store.longitude),
          style: style,
          onClick: () => widget.onStoreTap(store),
        ),
      );
    }
  });

  /// 확대 레벨에 따라 핀 크기와 정보량이 바뀌는 스타일
  Future<PoiStyle> _pinStyle(Store store) async {
    final style = PoiStyle(icon: await storePinImage(store, PinDetail.dot), anchor: const KPoint(0.5, 0.5));
    for (final detail in PinDetail.values.skip(1)) {
      style.addStyle(zoomLevel: detail.zoomLevel, icon: await storePinImage(store, detail), anchor: const KPoint(0.5, 1.0));
    }
    return style;
  }

  /// 내 위치 점을 갱신하고, [move] 가 true 면 지도를 그곳으로 옮긴다.
  void showMyLocation(double latitude, double longitude, {bool move = true}) {
    final position = LatLng(latitude, longitude);
    _pendingMe = position;
    _enqueue(() async {
      final map = _map;
      if (map == null) return;
      await _me?.remove();
      final icon = await myLocationImage();
      _me = await map.labelLayer.addPoi(position, style: PoiStyle(icon: icon, anchor: const KPoint(0.5, 0.5)));
      if (move) {
        await map.moveCamera(
          CameraUpdate.newCenterPosition(position, zoomLevel: AppConfig.mapZoom),
          animation: const CameraAnimation(400),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.hasKakaoMap) return _FallbackMap(stores: widget.stores, onStoreTap: widget.onStoreTap);

    return Stack(
      children: [
        Positioned.fill(
          child: KakaoMap(
            option: const KakaoMapOption(
              position: LatLng(AppConfig.homeLatitude, AppConfig.homeLongitude),
              zoomLevel: AppConfig.mapZoom,
            ),
            onMapReady: (controller) {
              _map = controller;
              _pins.clear();
              _me = null;
              // 카카오 로고는 가려지면 안 돼서 헤더 아래 왼쪽에 둔다.
              controller.logo.changePosition(const MapGravity(HorizontalAlign.left, VerticalAlign.top), 16, 170);
              _redraw();
              final me = _pendingMe;
              if (me != null) showMyLocation(me.latitude, me.longitude, move: false);
            },
            onMapError: (error) {
              debugPrint('카카오맵 오류: $error');
              if (mounted) setState(() => _failed = true);
            },
          ),
        ),
        if (_failed)
          Center(
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: Text(
                tr('지도를 불러오지 못했어요.\n앱 키와 플랫폼 등록을 확인해주세요.', "Couldn't load the map.\nCheck the app key and platform setup."),
                textAlign: TextAlign.center,
                style: ts(14),
              ),
            ),
          ),
      ],
    );
  }
}

class _FallbackMap extends StatelessWidget {
  const _FallbackMap({required this.stores, required this.onStoreTap});
  final List<Store> stores;
  final ValueChanged<Store> onStoreTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = box.maxWidth / 390;
      return Stack(
        children: [
          Positioned.fill(child: Image.asset(AppImages.map, fit: BoxFit.cover)),
          for (final store in stores)
            Positioned(
              left: store.position.dx * scale,
              top: store.position.dy * scale,
              child: StorePin(store, onTap: () => onStoreTap(store)),
            ),
        ],
      );
    },
  );
}
