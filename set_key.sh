#!/bin/bash
# 카카오 REST API 키를 env.json 에 넣는다. 실행: bash set_key.sh
cd "$(dirname "$0")"
read -r -p "REST API 키를 붙여넣고 엔터: " key
python3 - "$key" <<'PY'
import json, re, sys
key = sys.argv[1].strip()
if not re.fullmatch(r'[0-9a-f]{32}', key):
    sys.exit('키 모양이 달라요. 영문 소문자와 숫자 32자리인지 확인해 주세요. (바뀐 것 없음)')
data = json.load(open('env.json'))
data['KAKAO_REST_API_KEY'] = key
json.dump(data, open('env.json', 'w'), indent=2)
print('저장 완료! 앱을 q 로 끄고 다시 실행해 주세요.')
PY
