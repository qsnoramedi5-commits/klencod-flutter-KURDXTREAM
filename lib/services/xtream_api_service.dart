import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/servers.dart';
import '../models/xtream_models.dart';

class XtreamApiService {
  final XtreamServerConfig server;

  XtreamApiService(this.server);

  String get _cleanHost => server.host.endsWith('/')
      ? server.host.substring(0, server.host.length - 1)
      : server.host;

  Uri _buildApiUri([Map<String, String>? extraParams]) {
    final params = <String, String>{
      'username': server.username,
      'password': server.password,
      ...?extraParams,
    };
    return Uri.parse('$_cleanHost/player_api.php')
        .replace(queryParameters: params);
  }

  Future<AccountStatus> getAccountStatus() async {
    final response = await http
        .get(_buildApiUri())
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Failed to connect to server (${response.statusCode})');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid account response format');
    }
    return AccountStatus.fromJson(decoded);
  }

  Future<List<XtreamCategory>> getCategories(String action) async {
    final response = await http
        .get(_buildApiUri({'action': action}))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) return [];
    final decoded = jsonDecode(response.body);
    if (decoded is! List) return [];
    return decoded
        .whereType>()
        .map(XtreamCategory.fromJson)
        .toList();
  }

  Future<List<LiveChannel>> getLiveStreams({String? categoryId}) async {
    final params = {'action': 'get_live_streams'};
    if (categoryId != null && categoryId.isNotEmpty) {
      params['category_id'] = categoryId;
    }
    final response = await http
        .get(_buildApiUri(params))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return [];
    final decoded = jsonDecode(response.body);
    if (decoded is! List) return [];
    return decoded
        .whereType>()
        .map(LiveChannel.fromJson)
        .toList();
  }

  Future<List<VodMovie>> getVodStreams({String? categoryId}) async {
    final params = {'action': 'get_vod_streams'};
    if (categoryId != null && categoryId.isNotEmpty) {
      params['category_id'] = categoryId;
    }
    final response = await http
        .get(_buildApiUri(params))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return [];
    final decoded = jsonDecode(response.body);
    if (decoded is! List) return [];
    return decoded
        .whereType>()
        .map(VodMovie.fromJson)
        .toList();
  }

  Future<List<SeriesItem>> getSeries({String? categoryId}) async {
    final params = {'action': 'get_series'};
    if (categoryId != null && categoryId.isNotEmpty) {
      params['category_id'] = categoryId;
    }
    final response = await http
        .get(_buildApiUri(params))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return [];
    final decoded = jsonDecode(response.body);
    if (decoded is! List) return [];
    return decoded
        .whereType>()
        .map(SeriesItem.fromJson)
        .toList();
  }

  Future>> getSeriesEpisodes(int seriesId) async {
    final response = await http
        .get(_buildApiUri({
          'action': 'get_series_info',
          'series_id': seriesId.toString(),
        }))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) return {};
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return {};

    final episodesMap = decoded['episodes'];
    final Map<String, List<EpisodeItem>> result = {};
    if (episodesMap is Map<String, dynamic>) {
      episodesMap.forEach((seasonKey, epList) {
        if (epList is List) {
          result[seasonKey] = epList
              .whereType>()
              .map(EpisodeItem.fromJson)
              .toList();
        }
      });
    }
    return result;
  }

  String buildLiveUrl(int streamId) =>
      '$_cleanHost/live/${server.username}/${server.password}/$streamId.m3u8';

  String buildMovieUrl(int streamId, String ext) =>
      '$_cleanHost/movie/${server.username}/${server.password}/$streamId.$ext';

  String buildEpisodeUrl(String episodeId, String ext) =>
      '$_cleanHost/series/${server.username}/${server.password}/$episodeId.$ext';
}
