import 'package:flutter/material.dart';

/// 후기 키워드 (피그마 '리뷰 아이콘' 순서 그대로)
const keywordGroups = <String, List<String>>{
  '음식/가격': [
    '가성비가 좋아요', '건강한 맛이에요', '메뉴가 다양해요', '특별한 메뉴가 있어요', '1인 메뉴가 있어요', '음료가 맛있어요',
    '재료가 신선해요', '비싼 만큼 가치 있어요', '양이 많아요', '디저트가 맛있어요', '음식이 맛있어요',
  ],
  '장소/분위기': [
    '좌석이 편해요', '집중하기 좋아요', '음악이 좋아요', '차분한 분위기예요', '뷰가 좋아요', '특별한 날 가기 좋아요',
    '컨셉이 독특해요', '오래 머무르기 좋아요', '1인 좌석이 많아요', '아늑해요', '매장이 넓어요', '청결해요',
  ],
};

class KeywordIcon extends StatelessWidget {
  const KeywordIcon(this.keyword, {super.key, this.size = 20});
  final String keyword;
  final double size;

  static final _all = [for (final group in keywordGroups.values) ...group];

  @override
  Widget build(BuildContext context) {
    final index = _all.indexOf(keyword);
    if (index < 0) return const SizedBox.shrink();
    return Image.asset('assets/icons/review/kw_${'${index + 1}'.padLeft(2, '0')}.png', width: size, height: size);
  }
}
