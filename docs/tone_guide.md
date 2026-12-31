# 동네가득 영문 말투

화면 문구는 코드에서 `tr('한국어', 'English')` 로 나란히 적는다.

- **피그마 `동네가득 · 영문` 섹션에 있는 문구가 우선.** 거기 없는 문구만 아래 기준으로 쓴다.
- 친구가 말하듯 가볍게. 직역하지 않는다.
- 짧게. 버튼은 2~4단어.
- 축약형을 쓴다. (You're, Can't, Let's)
- 사과문·공지 말투(Please be informed, We regret)는 쓰지 않는다.
- 오류는 무슨 일인지 + 다음에 할 일. (Couldn't take the photo. Try again?)

| 한국어 | English |
| --- | --- |
| 최초 방문 인증하기! | Verify first visit! |
| 확성기로 동네에 자랑하기 | Show It Off by Megaphone |
| 남긴 후기 키워드가 없어요 | No review tags yet |
| 가성비가 좋아요 | Great value |

## 값과 이름

- 키워드·분류·아이템 이름은 코드에서는 한글 그대로 두고 `trData()` 로 보여줄 때만 바꾼다. 새 항목은 `lib/core/l10n/data_en.dart` 에 추가한다.
- 가게명은 `storeLabel()` (브랜드 목록 → 로마자 표기). 로마자 표기는 공식 영문명이 아니다.
- 유저가 쓴 글과 유저가 지은 이름은 번역하지 않는다.
