import 'l10n.dart';

/// 카카오가 주는 한글 가게명을 영어 버전에서 보여줄 이름으로 바꾼다.
/// 브랜드·지점·자주 쓰는 외래어는 목록으로, 나머지는 로마자 표기로. 서버 없이 앱 안에서 처리한다.
String storeLabel(String name) => L10n.isEn ? englishStoreName(name) : name;

/// 영어 화면에서 간판을 찾을 수 있게 같이 보여줄 한글 원래 이름. 필요 없으면 null.
String? koreanStoreName(String name) => L10n.isEn && englishStoreName(name) != name ? name : null;

const _brands = {
  '스타벅스': 'Starbucks', '투썸플레이스': 'A Twosome Place', '이디야커피': 'Ediya Coffee', '이디야': 'Ediya',
  '메가MGC커피': 'Mega MGC Coffee', '메가커피': 'Mega Coffee', '컴포즈커피': 'Compose Coffee', '빽다방': "Paik's Coffee",
  '할리스': 'Hollys', '폴바셋': 'Paul Bassett', '커피빈': 'The Coffee Bean', '공차': 'Gong cha', '설빙': 'Sulbing',
  '파리바게뜨': 'Paris Baguette', '뚜레쥬르': 'Tous Les Jours', '던킨': 'Dunkin', '배스킨라빈스': 'Baskin Robbins',
  '맥도날드': "McDonald's", '버거킹': 'Burger King', '롯데리아': 'Lotteria', '맘스터치': "Mom's Touch", 'KFC': 'KFC',
  '써브웨이': 'Subway', '교촌치킨': 'Kyochon Chicken', 'BBQ': 'BBQ', '도미노피자': "Domino's Pizza", '피자헛': 'Pizza Hut',
  '올리브영': 'Olive Young', '다이소': 'Daiso', '아트박스': 'Artbox', 'GS25': 'GS25', 'CU': 'CU', '세븐일레븐': '7-Eleven',
  '프린샌드위치': 'Prin Sandwich', '프린': 'Prin', '가게명': 'Shop',
};

const _words = {
  '카페': 'Cafe', '커피': 'Coffee', '베이커리': 'Bakery', '디저트': 'Dessert', '하우스': 'House', '키친': 'Kitchen',
  '샌드위치': 'Sandwich', '피자': 'Pizza', '버거': 'Burger', '치킨': 'Chicken', '파스타': 'Pasta', '스튜디오': 'Studio',
  '갤러리': 'Gallery', '극장': 'Theater', '아트홀': 'Art Hall', '미술관': 'Art Museum', '박물관': 'Museum', '소품샵': 'Gift Shop',
  '본점': 'Main Branch',
};

// 이름 끝에 붙는 말은 띄어 쓴다. ('서점'은 지점 '점'보다 먼저 본다)
const _suffixes = {'식당': 'Sikdang', '분식': 'Bunsik', '다방': 'Dabang', '서점': 'Bookstore', '공방': 'Craft Studio', '빵집': 'Bakery'};

const _places = {
  '성신여대입구역': "Sungshin Women's Univ. Stn.", '성신여대입구': "Sungshin Women's Univ.", '성신여대역': "Sungshin Women's Univ. Stn.",
  '성신여대': "Sungshin Women's Univ.", '성신': 'Sungshin', '한성대입구': 'Hansung Univ.', '한성대': 'Hansung Univ.',
  '고려대': 'Korea Univ.', '안암': 'Anam', '돈암': 'Donam', '동선': 'Dongseon', '성북': 'Seongbuk', '혜화': 'Hyehwa',
  '대학로': 'Daehangno', '보문': 'Bomun', '길음': 'Gireum', '미아': 'Mia', '종암': 'Jongam', '봉담': 'Bongdam',
};

String englishStoreName(String name) {
  if (!RegExp('[가-힣]').hasMatch(name)) return name;
  return name.trim().split(RegExp(r'\s+')).map(_word).join(' ');
}

String _word(String word) {
  final known = _brands[word] ?? _words[word] ?? _places[word];
  if (known != null) return known;
  for (final entry in _suffixes.entries) {
    if (word.length > entry.key.length && word.endsWith(entry.key)) {
      return '${_word(word.substring(0, word.length - entry.key.length))} ${entry.value}';
    }
  }
  // '성신여대점' 처럼 지점을 뜻하는 말
  if (word.length > 2 && word.endsWith('점')) {
    final area = word.substring(0, word.length - 1);
    return '${_word(area)} Branch';
  }
  // '스타벅스성신여대' 처럼 붙여 쓴 이름은 아는 앞부분부터 떼어 낸다.
  for (final table in [_brands, _words, _places]) {
    for (final entry in table.entries) {
      if (word.startsWith(entry.key) && entry.key.length >= 2) return '${entry.value} ${_word(word.substring(entry.key.length))}';
    }
  }
  return _romanize(word);
}

const _initials = ['g', 'kk', 'n', 'd', 'tt', 'r', 'm', 'b', 'pp', 's', 'ss', '', 'j', 'jj', 'ch', 'k', 't', 'p', 'h'];
const _vowels = ['a', 'ae', 'ya', 'yae', 'eo', 'e', 'yeo', 'ye', 'o', 'wa', 'wae', 'oe', 'yo', 'u', 'wo', 'we', 'wi', 'yu', 'eu', 'ui', 'i'];
const _finals = ['', 'k', 'k', 'k', 'n', 'n', 'n', 't', 'l', 'k', 'm', 'l', 'l', 'l', 'p', 'l', 'm', 'p', 'p', 't', 't', 'ng', 't', 't', 'k', 't', 'p', 't'];
// 뒤 글자가 'ㅇ'으로 시작하면 받침이 넘어간다.
const _linked = {1: 'g', 4: 'n', 7: 'd', 8: 'r', 16: 'm', 17: 'b', 19: 's', 22: 'j', 23: 'ch', 24: 'k', 25: 't', 26: 'p'};

String _romanize(String word) {
  final codes = word.runes.toList();
  bool hangul(int c) => c >= 0xAC00 && c <= 0xD7A3;
  final out = StringBuffer();
  for (var i = 0; i < codes.length; i++) {
    if (!hangul(codes[i])) {
      out.writeCharCode(codes[i]);
      continue;
    }
    final s = codes[i] - 0xAC00;
    final tail = s % 28;
    final linked = i + 1 < codes.length && hangul(codes[i + 1]) && (codes[i + 1] - 0xAC00) ~/ 588 == 11 ? _linked[tail] : null;
    out
      ..write(_initials[s ~/ 588])
      ..write(_vowels[(s % 588) ~/ 28])
      ..write(linked ?? _finals[tail]);
  }
  final result = out.toString();
  return result.isEmpty ? result : result[0].toUpperCase() + result.substring(1);
}
