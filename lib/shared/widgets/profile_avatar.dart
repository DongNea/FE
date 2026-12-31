import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/assets.dart';
import 'common.dart';

/// 프로필 사진 (없으면 기본 아바타). [onTap] 이 있으면 카메라 배지를 붙인다.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.path, this.onTap});
  final String? path;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: SizedBox.square(
      dimension: 118,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: Colors.white, width: 5),
              boxShadow: const [BoxShadow(color: Color(0x33997365), offset: Offset(0, 4))],
            ),
            child: ClipOval(
            child: path != null && File(path!).existsSync()
                ? Image.file(File(path!), width: 118, height: 118, fit: BoxFit.cover)
                : OverflowBox(
                    maxWidth: 160,
                    maxHeight: 160,
                    child: SvgPicture.asset(AppIcons.avatar, width: 160, height: 160),
                  ),
            ),
          ),
          if (onTap != null)
            Positioned(
              right: 2,
              bottom: 0,
              child: Container(
                width: 33,
                height: 33,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF997365),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF856255), width: 1.5),
                ),
                child: const AppIcon(AppIcons.camera, size: 19),
              ),
            ),
        ],
      ),
    ),
  );
}
