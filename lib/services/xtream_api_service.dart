import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/servers.dart';
import '../models/xtream_models.dart';

typedef JsonMap = Map<String, dynamic>;
typedef EpisodeList = List<EpisodeItem>;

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
      throw Exception('Failed to connect (${response.statusCode})');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! JsonMap) {
      throw Exception('Invalid response');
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
    final List<XtreamCategory> items = [];
    for (final item in decoded) {
      if (item is JsonMap) items.add(XtreamCategory.fromJson(item));
    }
    return items;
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
    final List<LiveChannel> items = [];
    for (final item in decoded) {
      if (item is JsonMap) items.add(LiveChannel.fromJson(item));
    }
    return items;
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
    final List<VodMovie> items = [];
    for (final item in decoded) {
      if (item is JsonMap) items.add(VodMovie.fromJson(item));
    }
    return items;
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
    final List<SeriesItem> items = [];
    for (final item in decoded) {
      if (item is JsonMap) items.add(SeriesItem.fromJson(item));
    }
    return items;
  }

  Future> getSeriesEpisodes(int seriesId) async {
    final response = await http
        .get(_buildApiUri({
          'action': 'get_series_info',
          'series_id': seriesId.toString(),
        }))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) return {};
    final decoded = jsonDecode(response.body);
    if (decoded is! JsonMap) return {};

    final episodesMap = decoded['episodes'];
    final Map<String, EpisodeList> result = {};
    if (episodesMap is JsonMap) {
      episodesMap.forEach((seasonKey, epList) {
        if (epList is List) {
          final EpisodeList parsed = [];
          for (final ep in epList) {
            if (ep is JsonMap) parsed.add(EpisodeItem.fromJson(ep));
          }
          result[seasonKey] = parsed;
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
