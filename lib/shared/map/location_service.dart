import 'package:geolocator/geolocator.dart';

import '../../core/l10n/l10n.dart';

/// 현재 위치. 실패하면 사용자에게 보여줄 이유를 담아 던진다.
class LocationFailure implements Exception {
  const LocationFailure(this.message, {this.openSettings});
  final String message;

  /// 설정 화면에서 풀 수 있는 문제면 여는 방법
  final Future<bool> Function()? openSettings;
}

/// [ask] 가 false 면 이미 허용된 경우에만 위치를 읽는다.
Future<Position?> currentPosition({bool ask = true}) async {
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied && ask) permission = await Geolocator.requestPermission();
  if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
    if (!ask) return null;
    throw LocationFailure(tr('위치 권한이 꺼져 있어요. 설정에서 허용해주세요', 'Location is off. Allow it in Settings'), openSettings: Geolocator.openAppSettings);
  }
  if (!await Geolocator.isLocationServiceEnabled()) {
    if (!ask) return null;
    throw LocationFailure(tr('기기의 위치 서비스를 켜주세요', 'Turn on location services'), openSettings: Geolocator.openLocationSettings);
  }
  try {
    return await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(timeLimit: Duration(seconds: 10)));
  } catch (_) {
    if (!ask) return null;
    throw LocationFailure(tr('현재 위치를 찾지 못했어요', "Couldn't find where you are"));
  }
}
