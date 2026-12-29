# 동네가득 (Flutter)

## 처음 한 번
```bash
bash tool/setup.sh
```
피그마 에셋 주소는 2026-12-28 기준 7일 뒤 만료된다. 받은 파일은 `assets/` 에 남으니 커밋해서 팀과 공유한다.

## 실행 (모바일 전용: iOS · Android)
`env.json` 에 키를 넣고 실행한다. `env.json` 은 커밋하지 않는다.
```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```
- 카카오 키가 비어 있으면 지도 대신 시안 이미지가 나온다.
- Google 클라이언트 ID가 비어 있으면 목 로그인. 실제 로그인에는 `ios/Runner/Info.plist` 의 URL scheme(reversed client ID) 설정도 필요하다.

## 카카오맵 설정 (카카오 디벨로퍼스)
1. 앱을 만들고 네이티브 앱 키를 `env.json` 의 `KAKAO_NATIVE_APP_KEY` 에 넣는다.
2. 네이티브 앱 키에 플랫폼을 등록한다.
   - iOS 번들 ID: `store.dongnea.dongneFront`
   - Android 패키지명: `store.dongnea.dongne_front` + 키 해시 (Android 로 실행하면 콘솔에 `카카오 키 해시:` 로 출력된다)
3. 카카오맵 사용 설정을 ON 한다.

### Android 실행 (Windows 가능)
1. Flutter 3.41.6, Android Studio 설치 후 `flutter doctor --android-licenses`
2. 공유받은 `debug.keystore` 를 `android/app/` 에, `env.json` 을 프로젝트 최상위에 둔다. 둘 다 커밋하지 않는다.
3. 휴대폰에서 개발자 옵션 → USB 디버깅을 켜고 연결
4. `flutter pub get` → `flutter run --dart-define-from-file=env.json`

Android 는 ARM 기기/에뮬레이터만 지원한다. 패키지명은 임시라 바꾸면 다시 등록해야 한다.

## 실제 연동 / 목 데이터
| 기능 | 상태 |
|---|---|
| Google 로그인·토큰 재발급·로그아웃 | API 연동 (클라이언트 ID 필요, 실서버 미검증) |
| 개인정보 동의·프로필·탈퇴 | 앱에서 동작, 기기 저장 (약관 문구는 초안, 서버 탈퇴 API 없음) |
| 지도·내 위치·가게 검색 | 카카오맵 SDK·로컬 API |
| 영수증 촬영/앨범 인식 | 기기 내 OCR(iOS Apple Vision, Android ML Kit, 키 불필요). Android 는 실기기 미검증 |
| 영수증 검사 | 오늘 결제분·가게 이름 일치·중복 사용 차단 |
| 퀘스트·티켓·지도 핀·후기·확성기·탐험 기록 | 영수증 인증 결과와 연결, 기기 저장 (내 데이터만) |
| 아이템 생성(AI) | 연출만 있고 정해진 아이템 지급. 백엔드 API 필요 |
| 마이룸·컬렉션·가챠 | 기기에 저장 (일부 예시 데이터) |
| 영업시간·사진·다른 사람 후기·방 공유 링크·지역 설정 | 백엔드 필요 |

지난 영수증으로 테스트하려면 `env.json` 에 `"ALLOW_OLD_RECEIPTS": "true"` 를 추가한다.
