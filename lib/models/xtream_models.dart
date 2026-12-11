import 'package:intl/intl.dart';

class AccountStatus {
  final String status;
  final DateTime? expirationDate;
  final String activeConnections;
  final String maxConnections;

  AccountStatus({
    required this.status,
    required this.expirationDate,
    required this.activeConnections,
    required this.maxConnections,
  });

  factory AccountStatus.fromJson(Map<String, dynamic> json) {
    final rawUserInfo = json['user_info'];
    final userInfo = rawUserInfo is Map<String, dynamic>
        ? rawUserInfo
        : <String, dynamic>{};

    final expRaw = userInfo['exp_date']?.toString();
    DateTime? expDate;

    if (expRaw != null &&
        expRaw.isNotEmpty &&
        expRaw.toLowerCase() != 'null') {
      final seconds = int.tryParse(expRaw);
      if (seconds != null && seconds > 0) {
        expDate = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
      }
    }

    return AccountStatus(
      status: userInfo['status']?.toString() ?? 'Unknown',
      expirationDate: expDate,
      activeConnections: userInfo['active_cons']?.toString() ?? '0',
      maxConnections: userInfo['max_connections']?.toString() ?? '1',
    );
  }

  bool get isExpired {
    if (status.toLowerCase() == 'expired') return true;
    if (expirationDate != null && expirationDate!.isBefore(DateTime.now())) {
      return true;
    }
    return false;
  }

  String get formattedExpiration {
    if (expirationDate == null) return 'Unlimited / No Expiry';
    return DateFormat('MMM dd, yyyy • hh:mm a').format(expirationDate!);
  }

  String get remainingTimeText {
    if (expirationDate == null) return 'Lifetime';
    final diff = expirationDate!.difference(DateTime.now());
    if (diff.isNegative) return 'Expired';
    if (diff.inDays > 0) return '${diff.inDays} days left';
    if (diff.inHours > 0) return '${diff.inHours} hours left';
    return 'Expiring soon';
  }
}

class XtreamCategory {
  final String categoryId;
  final String categoryName;

  XtreamCategory({required this.categoryId, required this.categoryName});

  factory XtreamCategory.fromJson(Map<String, dynamic> json) {
    return XtreamCategory(
      categoryId: json['category_id']?.toString() ?? '',
      categoryName: json['category_name']?.toString() ?? 'Uncategorized',
    );
  }
}

class LiveChannel {
  final int streamId;
  final String name;
  final String streamIcon;
  final String categoryId;

  LiveChannel({
    required this.streamId,
    required this.name,
    required this.streamIcon,
    required this.categoryId,
  });

  factory LiveChannel.fromJson(Map<String, dynamic> json) {
    return LiveChannel(
      streamId: int.tryParse(json['stream_id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Unknown Channel',
      streamIcon: json['stream_icon']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
    );
  }
}

class VodMovie {
  final int streamId;
  final String name;
  final String streamIcon;
  final String categoryId;
  final String containerExtension;
  final String rating;

  VodMovie({
    required this.streamId,
    required this.name,
    required this.streamIcon,
    required this.categoryId,
    required this.containerExtension,
    required this.rating,
  });

  factory VodMovie.fromJson(Map<String, dynamic> json) {
    final rawExt = json['container_extension']?.toString().trim() ?? '';
    return VodMovie(
      streamId: int.tryParse(json['stream_id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Untitled Movie',
      streamIcon: json['stream_icon']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      containerExtension: rawExt.isEmpty ? 'mp4' : rawExt,
      rating: json['rating']?.toString() ?? '',
    );
  }
}

class SeriesItem {
  final int seriesId;
  final String name;
  final String cover;
  final String categoryId;
  final String plot;
  final String rating;

  SeriesItem({
    required this.seriesId,
    required this.name,
    required this.cover,
    required this.categoryId,
    required this.plot,
    required this.rating,
  });

  factory SeriesItem.fromJson(Map<String, dynamic> json) {
    return SeriesItem(
      seriesId: int.tryParse(json['series_id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? 'Untitled Series',
      cover: json['cover']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      plot: json['plot']?.toString() ?? '',
      rating: json['rating']?.toString() ?? '',
    );
  }
}

class EpisodeItem {
  final String id;
  final int episodeNum;
  final String title;
  final String containerExtension;

  EpisodeItem({
    required this.id,
    required this.episodeNum,
    required this.title,
    required this.containerExtension,
  });

  factory EpisodeItem.fromJson(Map<String, dynamic> json) {
    final rawExt = json['container_extension']?.toString().trim() ?? '';
    return EpisodeItem(
      id: json['id']?.toString() ?? '',
      episodeNum: int.tryParse(json['episode_num']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? 'Episode',
      containerExtension: rawExt.isEmpty ? 'mp4' : rawExt,
    );
  }
}