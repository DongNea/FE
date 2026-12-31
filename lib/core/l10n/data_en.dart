import 'l10n.dart';

/// 코드 안에서 값으로 쓰는 한글(키워드, 분류, 아이템 이름 등)은 그대로 두고, 보여줄 때만 바꾼다.
String trData(String ko) {
  if (!L10n.isEn) return ko;
  final room = RegExp(r'^마이 룸 (\d+)$').firstMatch(ko);
  if (room != null) return 'My Room ${room[1]}';
  return _en[ko] ?? ko;
}

const _en = {
  // 후기 키워드
  '음식/가격': 'Food / Price', '장소/분위기': 'Place / Mood',
  '가성비가 좋아요': 'Great value', '건강한 맛이에요': 'Healthy taste', '메뉴가 다양해요': 'Diverse menu',
  '특별한 메뉴가 있어요': 'Unique menu items', '1인 메뉴가 있어요': 'Solo menu options', '음료가 맛있어요': 'Tasty drinks',
  '재료가 신선해요': 'Fresh ingredients', '비싼 만큼 가치 있어요': 'Worth the price', '양이 많아요': 'Big portions',
  '디저트가 맛있어요': 'Tasty desserts', '음식이 맛있어요': 'Tasty food', '좌석이 편해요': 'Comfy seats',
  '집중하기 좋아요': 'Good for focusing', '음악이 좋아요': 'Great music', '차분한 분위기예요': 'Calm atmosphere', '뷰가 좋아요': 'Nice view',
  '특별한 날 가기 좋아요': 'For special days', '컨셉이 독특해요': 'Unique concept', '오래 머무르기 좋아요': 'Good for long stays',
  '1인 좌석이 많아요': 'Many solo seats', '아늑해요': 'Cozy', '매장이 넓어요': 'Spacious', '청결해요': 'Clean',
  // 분류
  '전체': 'All', '가구': 'Furniture', '소품': 'Decor', '러그': 'Rugs', '벽장식': 'Wall', '티켓': 'Tickets', '아이템': 'Items',
  '음식점': 'Food', '카페': 'Cafe', '문화시설': 'Culture', '가볼만한곳': 'Attractions', '소품샵': 'Gift shop', '검색 결과': 'Result',
  '우리 동네 가게': 'A local spot',
  // 가게 상세
  '리뷰': 'Reviews', '아이템 리스트': 'Item List', '사진': 'Photos', '미발견 아이템': 'Undiscovered', '아이템명': 'Item Name',
  // 마이 아이템 만들기
  '레드': 'Red', '옐로우': 'Yellow', '그린': 'Green', '블루': 'Blue', '퍼플': 'Purple', '블랙': 'Black',
  '우드': 'Wood', '라탄': 'Rattan', '벨벳': 'Velvet', '패브릭': 'Fabric', '대리석': 'Marble', '플라스틱': 'Plastic', '가죽': 'Leather',
  '금속': 'Metal', '유리': 'Glass', '세라믹': 'Ceramic', '석재': 'Stone', '자개': 'Mother-of-pearl',
  '아늑한': 'Cozy', '아기자기한': 'Charming', '청량한': 'Refreshing', '싱그러운': 'Fresh', '차분한': 'Calm', '심플한': 'Simple',
  '모던한': 'Modern', '우아한': 'Elegant', '빈티지한': 'Vintage', '앤틱한': 'Antique', '클래식한': 'Classic', '몽환적인': 'Dreamy', '키치한': 'Kitschy',
  '크리스마스': 'Christmas', '할로윈': 'Halloween', '설날': 'Lunar New Year', '생일': 'Birthday', '놀이공원': 'Amusement Park', '서커스': 'Circus',
  '우주': 'Space', 'Y2K': 'Y2K', '사이버펑크': 'Cyberpunk', '판타지': 'Fantasy', '트로피컬': 'Tropical', '디저트': 'Dessert', '동화': 'Fairy Tale',
  // 아이템 이름
  '세이지 무늬 화분': 'Sage pattern planter', '아이보리 스캘럽 러그': 'Ivory scallop rug', '분홍 튤립 원목 책장': 'Pink tulip bookshelf',
  '핑크 체크 플라워 침대': 'Pink check flower bed', '아이보리 협탁': 'Ivory nightstand', '금빛 곡선 벽등': 'Gold curved sconce',
  '포토스 벽선반': 'Pothos wall shelf', '금빛 타원 벽거울': 'Gold oval mirror', '초록 리본 곰인형': 'Green ribbon teddy',
  '파란 꽃 액자': 'Blue flower frame', '크림빛 꽃무늬 화분': 'Cream floral planter', '리본 바구니': 'Ribbon basket',
  '앤틱한 그린 우드 테이블': 'Antique green wood table', '고풍스러운 월넛 장식장': 'Vintage walnut cabinet',
  // 소식
  '아이템 획득': 'Item Earned', '마이 아이템 생성': 'My Item Created', '아이템 자랑': 'Item flex',
  '00님이 [가게]에서 000아이템을 획득하였습니다!': '00 got the 000 item at [Shop]!',
  '00님이 [가게]에서 000아이템을 획득하였습니다!!': '00 got the 000 item at [Shop]!',
  '00님이 마이아이템 000을 제작에 성공하였습니다!': '00 successfully created My Item 000!',
  '방 공유': 'Room share',
  '시그니처 아이템': 'Signature', '마이 아이템': 'My Item', '가챠 아이템': 'Gacha Items',
  // 검색 결과의 업종
  '한식': 'Korean', '중식': 'Chinese', '일식': 'Japanese', '양식': 'Western', '분식': 'Snacks', '치킨': 'Chicken',
  '커피전문점': 'Coffee shop', '제과,베이커리': 'Bakery', '술집': 'Pub', '패스트푸드': 'Fast food',
};
