/// 인증 기록의 주소에서 '구'(없으면 시·군) 단위 지역을 뽑는다.
class Region {
  const Region(this.name, this.city);
  final String name, city;

  /// '중구'처럼 여러 도시에 있는 이름이 있어 도시까지 붙여 구분한다.
  String get key => '$city $name';

  static const _metro = {
    '서울': '서울특별시', '부산': '부산광역시', '대구': '대구광역시', '인천': '인천광역시',
    '광주': '광주광역시', '대전': '대전광역시', '울산': '울산광역시', '세종': '세종특별자치시',
  };
  static const _provinces = {
    '경기': '경기', '강원': '강원', '충청북': '충북', '충북': '충북', '충청남': '충남', '충남': '충남',
    '전라북': '전북', '전북': '전북', '전라남': '전남', '전남': '전남', '경상북': '경북', '경북': '경북',
    '경상남': '경남', '경남': '경남', '제주': '제주',
  };

  static Region? fromAddress(String address) {
    final words = address.trim().split(RegExp(r'\s+'));
    if (words.length < 2) return null;
    String? match(Map<String, String> table) {
      for (final e in table.entries) {
        if (words.first.startsWith(e.key)) return e.value;
      }
      return null;
    }

    final metro = match(_metro);
    final province = metro ?? match(_provinces);
    if (province == null) return null;

    String? city, gu;
    for (final word in words.skip(1).take(3)) {
      if (city == null && gu == null && metro == null && (word.endsWith('시') || word.endsWith('군'))) {
        city = word;
      } else if (gu == null && word.endsWith('구')) {
        gu = word;
      }
    }
    if (gu != null) return Region(gu, metro ?? (city == null ? province : '$province $city'));
    if (metro != null) return Region(words.first.startsWith('세종') ? '세종시' : metro, metro);
    return city == null ? null : Region(city, province);
  }
}
