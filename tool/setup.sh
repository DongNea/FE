#!/bin/bash
# 동네가득 개발환경 세팅: 폰트·피그마 에셋 내려받기 → 플랫폼 폴더 생성 → 검사
cd "$(dirname "$0")/.." || exit 1
exec > >(tee setup.log) 2>&1

FLUTTER="$(command -v flutter || echo "$HOME/flutter1/flutter/bin/flutter")"
[ -x "$FLUTTER" ] || { echo "❌ flutter를 찾지 못했어요"; exit 1; }
failed=0

fetch() { # 저장경로 URL
  [ -s "$1" ] && return
  if curl -fsSL --retry 2 -o "$1.tmp" "$2"; then mv "$1.tmp" "$1"; else rm -f "$1.tmp"; echo "❌ 실패: $1"; failed=$((failed+1)); fi
}

echo "▶ 폰트"
base="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/packages/pretendard/dist/public/static"
for w in Regular Medium SemiBold; do fetch "assets/fonts/Pretendard-$w.otf" "$base/Pretendard-$w.otf"; done

echo "▶ 피그마 에셋"
while read -r path url; do [ -n "$path" ] && fetch "$path" "$url"; done < tool/figma_assets.txt
# flutter_svg 는 CSS 변수를 못 읽어서 기본값으로 바꿔준다
for f in assets/icons/*.svg; do
  [ -f "$f" ] && sed -E -i '' 's/var\(--[^,()]+, *([^()]+)\)/\1/g' "$f"
done
echo "내려받기 실패: $failed 개"
[ "$failed" -eq 0 ] || exit 1

echo "▶ Flutter"
"$FLUTTER" --version
"$FLUTTER" create --org store.dongnea --project-name dongne_front --platforms=ios,android . || exit 1

plist=ios/Runner/Info.plist
/usr/libexec/PlistBuddy -c "Print :NSPhotoLibraryUsageDescription" "$plist" >/dev/null 2>&1 ||
  /usr/libexec/PlistBuddy -c "Add :NSPhotoLibraryUsageDescription string 프로필 사진을 고르기 위해 앨범에 접근합니다." "$plist"
manifest=android/app/src/main/AndroidManifest.xml
grep -q "android.permission.INTERNET" "$manifest" ||
  sed -i '' 's|<application|<uses-permission android:name="android.permission.INTERNET"/>\
    <application|' "$manifest"

"$FLUTTER" pub get || exit 1
echo "▶ analyze"; "$FLUTTER" analyze
echo "▶ test"; "$FLUTTER" test
echo "✅ 세팅 끝. 실행: $FLUTTER run"
