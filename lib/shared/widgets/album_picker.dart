import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import 'common.dart';

/// 시안의 tr('최근항목', 'Recents') 앨범 선택 시트. 고른 사진을 앱 폴더에 저장하고 경로를 돌려준다.
Future<String?> pickFromAlbum(
  BuildContext context, {
  String prefix = 'profile',
  ThumbnailSize size = const ThumbnailSize.square(1024),
}) async {
  final permission = await PhotoManager.requestPermissionExtend();
  if (!context.mounted) return null;
  if (!permission.hasAccess) {
    showNotReady(context, tr('사진 접근 권한이 필요해요. 설정에서 허용해주세요', 'Photo access is required. Allow it in your phone settings'));
    await PhotoManager.openSetting();
    return null;
  }
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => FractionallySizedBox(heightFactor: 0.87, child: _AlbumSheet(prefix: prefix, size: size)),
  );
}

class _AlbumSheet extends StatefulWidget {
  const _AlbumSheet({required this.prefix, required this.size});
  final String prefix;
  final ThumbnailSize size;

  @override
  State<_AlbumSheet> createState() => _AlbumSheetState();
}

class _AlbumSheetState extends State<_AlbumSheet> {
  static const _pageSize = 60;
  final _assets = <AssetEntity>[];
  final _thumbs = <String, Future<Uint8List?>>{};
  AssetPathEntity? _album;
  AssetEntity? _selected;
  int _page = 0;
  bool _loading = true;
  bool _hasMore = true;
  bool _saving = false;
  bool _fetching = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_album == null) {
      final albums = await PhotoManager.getAssetPathList(onlyAll: true, type: RequestType.image);
      if (albums.isEmpty) {
        if (mounted) setState(() => _loading = _hasMore = false);
        return;
      }
      _album = albums.first;
    }
    final next = await _album!.getAssetListPaged(page: _page, size: _pageSize);
    if (!mounted) return;
    setState(() {
      _assets.addAll(next);
      _page++;
      _hasMore = next.length == _pageSize;
      _loading = false;
    });
  }

  Future<void> _done() async {
    setState(() => _saving = true);
    // JPEG 로 다시 만들어 저장해서 HEIC 원본도 문제없이 보인다.
    final bytes = await _selected!.thumbnailDataWithSize(widget.size);
    if (bytes == null) {
      if (mounted) {
        setState(() => _saving = false);
        showNotReady(context, tr('사진을 불러오지 못했어요', "Couldn't load photos"));
      }
      return;
    }
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/${widget.prefix}_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await file.writeAsBytes(bytes);
    if (mounted) Navigator.pop(context, file.path);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const SheetHandle(),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 16, 12),
        child: Row(
          children: [
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            Expanded(
              child: Text(tr('최근항목', 'Recents'), textAlign: TextAlign.center, style: ts(18, weight: semiBold)),
            ),
            FilledButton(
              onPressed: _selected == null || _saving ? null : _done,
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12)),
              child: Text(tr('선택완료', 'Done'), style: ts(14, weight: semiBold, color: Colors.white)),
            ),
          ],
        ),
      ),
      Expanded(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _assets.isEmpty
            ? Center(child: Text(tr('사진이 없어요', 'No photos'), style: ts(14, color: AppColors.gray500)))
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemCount: _assets.length,
                itemBuilder: (context, i) {
                  if (_hasMore && i == _assets.length - 1) {
                    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMore());
                  }
                  return _tile(_assets[i]);
                },
              ),
      ),
    ],
  );

  Future<void> _loadMore() async {
    if (_fetching || !_hasMore) return;
    _fetching = true;
    await _load();
    _fetching = false;
  }

  Widget _tile(AssetEntity asset) {
    final selected = _selected?.id == asset.id;
    return GestureDetector(
      onTap: () => setState(() => _selected = selected ? null : asset),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FutureBuilder<Uint8List?>(
            future: _thumbs[asset.id] ??= asset.thumbnailDataWithSize(const ThumbnailSize.square(300)),
            builder: (_, snapshot) => snapshot.data == null
                ? const ColoredBox(color: AppColors.gray300)
                : Image.memory(snapshot.data!, fit: BoxFit.cover, gaplessPlayback: true),
          ),
          if (selected)
            DecoratedBox(
              decoration: BoxDecoration(border: Border.all(color: AppColors.primary, width: 2)),
            ),
          Positioned(
            top: 8,
            right: 8,
            child: CircleAvatar(
              radius: 12,
              backgroundColor: selected ? AppColors.primary : Colors.white,
              child: selected ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
            ),
          ),
        ],
      ),
    );
  }
}
