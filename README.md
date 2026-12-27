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

Android 는 ARM 기기/에뮬레이터만 지원한다. 패키지명은 임시라 바꾸면 다시 등록해야 한다.

## 실제 연동 / 목 데이터
| 기능 | 상태 |
|---|---|
| Google 로그인·토큰 재발급·로그아웃 | API 연동 (클라이언트 ID 필요, 실서버 미검증) |
| 프로필(닉네임·사진)·탈퇴 | API 없음: 기기 저장 / 안내만 |
| 가게·퀘스트·리뷰·아이템·확성기·기록 | API 없음: 예시 데이터 (좌표도 예시) |
| 지도·내 위치 | 카카오맵 SDK (키 필요, 실기기 미검증) |
| 기록 이미지·영상(무음) 저장, 공유 | 기기에서 생성 (실기기 미검증) |
| 영수증 인증·아이템 획득 | 화면 구현. 인식(OCR)·아이템 생성(AI)은 API가 없어 예시 값 |
| 방 꾸미기·컬렉션·가챠 | 디자인 전: 폴더만 |

## 구조
```
lib/core      테마, 설정, 네트워크, 에셋 경로
lib/shared    공용 위젯, 모델, 목 데이터
lib/features  auth map store quest record settings (+ 빈 폴더)
```
