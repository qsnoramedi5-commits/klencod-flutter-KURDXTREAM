import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

void main() {
  runApp(const KurdXtreamApp());
}

class ServerProfile {
  final String name;
  final String host;
  final String username;
  final String password;

  const ServerProfile({
    required this.name,
    required this.host,
    required this.username,
    required this.password,
  });

  String get cleanHost =>
      host.endsWith('/') ? host.substring(0, host.length - 1) : host;

  String get baseApiUrl =>
      '$cleanHost/player_api.php?username=$username&password=$password';
}

// زانیاری سێرڤەرەکانی خۆت لێرە دابنێ
const List<ServerProfile> _configuredServers = [
  ServerProfile(
    name: 'Server 1',
    host: 'http://example-server-1.local:8080',
    username: 'YOUR_USERNAME_1',
    password: 'YOUR_PASSWORD_1',
  ),
  ServerProfile(
    name: 'Server 2',
    host: 'http://example-server-2.local:80',
    username: 'YOUR_USERNAME_2',
    password: 'YOUR_PASSWORD_2',
  ),
];

class AccountInfo {
  final String status;
  final String expirationDateFormatted;
  final String activeConnections;
  final String maxConnections;

  AccountInfo({
    required this.status,
    required this.expirationDateFormatted,
    required this.activeConnections,
    required this.maxConnections,
  });

  factory AccountInfo.fromJson(Map<String, dynamic> json) {
    final userInfo = (json['user_info'] as Map<String, dynamic>?) ?? {};
    final rawExp = userInfo['exp_date']?.toString();
    String formattedDate = 'Unlimited';

    if (rawExp != null && rawExp.isNotEmpty && rawExp != 'null') {
      final timestamp = int.tryParse(rawExp);
      if (timestamp != null && timestamp > 0) {
        final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
        formattedDate = DateFormat('yyyy/MM/dd - HH:mm').format(date);
      }
    }

    return AccountInfo(
      status: userInfo['status']?.toString() ?? 'Unknown',
      expirationDateFormatted: formattedDate,
      activeConnections: userInfo['active_cons']?.toString() ?? '0',
      maxConnections: userInfo['max_connections']?.toString() ?? '1',
    );
  }
}

class XtreamService {
  final ServerProfile profile;

  XtreamService(this.profile);

  Future<AccountInfo> fetchAccountInfo() async {
    final response = await http.get(Uri.parse(profile.baseApiUrl));
    if (response.statusCode == 200) {
      return AccountInfo.fromJson(jsonDecode(response.body));
    }
    throw Exception('هەڵە لە پەیوەندیکردن بە سێرڤەر (${response.statusCode})');
  }

  Future<List<dynamic>> fetchLiveStreams() async {
    final response = await http
        .get(Uri.parse('${profile.baseApiUrl}&action=get_live_streams'));
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return decoded is List ? decoded : [];
    }
    throw Exception('هەڵە لە هێنانی کەناڵە ڕاستەوخۆکان');
  }

  Future<List<dynamic>> fetchVodMovies() async {
    final response =
        await http.get(Uri.parse('${profile.baseApiUrl}&action=get_vod_streams'));
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return decoded is List ? decoded : [];
    }
    throw Exception('هەڵە لە هێنانی فیلمەکان');
  }

  Future<List<dynamic>> fetchSeries() async {
    final response =
        await http.get(Uri.parse('${profile.baseApiUrl}&action=get_series'));
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return decoded is List ? decoded : [];
    }
    throw Exception('هەڵە لە هێنانی زنجیرە و درامەکان');
  }

  Future> fetchSeriesInfo(dynamic seriesId) async {
    final response = await http.get(
      Uri.parse(
          '${profile.baseApiUrl}&action=get_series_info&series_id=$seriesId'),
    );
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic> ? decoded : {};
    }
    throw Exception('هەڵە لە هێنانی ئەڵقەکانی زنجیرە');
  }

  String buildLiveStreamUrl(dynamic streamId) {
    return '${profile.cleanHost}/live/${profile.username}/${profile.password}/$streamId.m3u8';
  }

  String buildMovieStreamUrl(dynamic streamId, String extension) {
    return '${profile.cleanHost}/movie/${profile.username}/${profile.password}/$streamId.$extension';
  }

  String buildSeriesEpisodeUrl(dynamic episodeId, String extension) {
    return '${profile.cleanHost}/series/${profile.username}/${profile.password}/$episodeId.$extension';
  }
}

class KurdXtreamLogo extends StatelessWidget {
  final double iconSize;
  final double fontSize;

  const KurdXtreamLogo({
    super.key,
    this.iconSize = 26,
    this.fontSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF00E5FF), Color(0xFF2979FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2979FF).withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            Icons.tv_rounded,
            color: Colors.white,
            size: iconSize,
          ),
        ),
        const SizedBox(width: 10),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
            children: const [
              TextSpan(text: 'kurd', style: TextStyle(color: Colors.white)),
              TextSpan(
                text: 'xtream',
                style: TextStyle(color: Color(0xFF00E5FF)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class KurdXtreamApp extends StatelessWidget {
  const KurdXtreamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'kurdxtream',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0F17),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF131A26),
          elevation: 0,
        ),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF),
          secondary: Color(0xFF2979FF),
          surface: Color(0xFF131A26),
        ),
      ),
      home: const HomeDashboard(),
    );
  }
}

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  int _selectedServerIndex = 0;
  int _selectedTabIndex = 0;
  String _searchQuery = '';

  late XtreamService _service;
  Future<AccountInfo>? _accountFuture;
  Future<List<dynamic>>? _contentFuture;

  @override
  void initState() {
    super.initState();
    _loadServerData();
  }

  void _loadServerData() {
    _service = XtreamService(_configuredServers[_selectedServerIndex]);
    setState(() {
      _searchQuery = '';
      _accountFuture = _service.fetchAccountInfo();
      _loadTabContent();
    });
  }

  void _loadTabContent() {
    setState(() {
      if (_selectedTabIndex == 0) {
        _contentFuture = _service.fetchLiveStreams();
      } else if (_selectedTabIndex == 1) {
        _contentFuture = _service.fetchVodMovies();
      } else {
        _contentFuture = _service.fetchSeries();
      }
    });
  }

  void _openPlayer(String title, String streamUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StreamPlayerScreen(title: title, streamUrl: streamUrl),
      ),
    );
  }

  void _openSeriesDetails(dynamic seriesItem) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SeriesDetailScreen(
          service: _service,
          seriesItem: seriesItem,
          onPlayEpisode: _openPlayer,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const KurdXtreamLogo(),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1C2536),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _selectedServerIndex,
                dropdownColor: const Color(0xFF1C2536),
                icon: const Icon(
                  Icons.dns_rounded,
                  color: Color(0xFF00E5FF),
                  size: 18,
                ),
                items: List.generate(
                  _configuredServers.length,
                  (index) => DropdownMenuItem(
                    value: index,
                    child: Text(
                      _configuredServers[index].name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                onChanged: (val) {
                  if (val != null) {
                    _selectedServerIndex = val;
                    _loadServerData();
                  }
                },
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          FutureBuilder<AccountInfo>(
            future: _accountFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LinearProgressIndicator(minHeight: 2);
              }
              if (snapshot.hasError) {
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.redAccent.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    'نەتوانرا پەیوەندی بە ${_configuredServers[_selectedServerIndex].name} بکرێت.',
                    style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                  ),
                );
              }

              final info = snapshot.data!;
              final isActive = info.status.toLowerCase() == 'active';

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF131A26),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white10),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isActive
                              ? Icons.check_circle_rounded
                              : Icons.error_rounded,
                          size: 18,
                          color: isActive ? Colors.greenAccent : Colors.redAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'دۆخ: ${info.status}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          'هێڵ: ${info.activeConnections}/${info.maxConnections}',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.event_available_rounded,
                          size: 17,
                          color: Color(0xFF00E5FF),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'بەسەردەچێت: ${info.expirationDateFormatted}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              onChanged: (value) =>
                  setState(() => _searchQuery = value.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'گەڕان بەدوای کەناڵ، فیلم یان زنجیرە...',
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 13.5),
                prefixIcon:
                    const Icon(Icons.search_rounded, color: Colors.white54),
                filled: true,
                fillColor: const Color(0xFF131A26),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white10),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white10),
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _contentFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white54),
                      ),
                    ),
                  );
                }

                final allItems = snapshot.data ?? [];
                final filteredItems = _searchQuery.isEmpty
                    ? allItems
                    : allItems.where((item) {
                        final name =
                            (item['name'] ?? '').toString().toLowerCase();
                        return name.contains(_searchQuery);
                      }).toList();

                if (filteredItems.isEmpty) {
                  return const Center(
                    child: Text(
                      'هیچ بابەتێک نەدۆزرایەوە.',
                      style: TextStyle(color: Colors.white54),
                    ),
                  );
                }

                if (_selectedTabIndex == 0) {
                  return ListView.separated(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    itemCount: filteredItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final channel = filteredItems[index];
                      final name = channel['name']?.toString() ?? 'کەناڵ';
                      final streamId = channel['stream_id'];
                      final iconUrl = channel['stream_icon']?.toString() ?? '';

                      return ListTile(
                        tileColor: const Color(0xFF131A26),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF1C2536),
                          backgroundImage:
                              iconUrl.isNotEmpty ? NetworkImage(iconUrl) : null,
                          child: iconUrl.isEmpty
                              ? const Icon(
                                  Icons.tv_rounded,
                                  color: Color(0xFF00E5FF),
                                )
                              : null,
                        ),
                        title: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: const Icon(
                          Icons.play_circle_fill_rounded,
                          color: Color(0xFF00E5FF),
                          size: 28,
                        ),
                        onTap: () => _openPlayer(
                          name,
                          _service.buildLiveStreamUrl(streamId),
                        ),
                      );
                    },
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.66,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    final title = item['name']?.toString() ?? 'بێ ناونیشان';
                    final poster =
                        (item['stream_icon'] ?? item['cover'] ?? '').toString();

                    return GestureDetector(
                      onTap: () {
                        if (_selectedTabIndex == 1) {
                          final ext =
                              (item['container_extension'] ?? 'mp4').toString();
                          _openPlayer(
                            title,
                            _service.buildMovieStreamUrl(
                              item['stream_id'],
                              ext,
                            ),
                          );
                        } else {
                          _openSeriesDetails(item);
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF131A26),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white10),
                          image: poster.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(poster),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(12),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.92),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF131A26),
        indicatorColor: const Color(0xFF00E5FF).withValues(alpha: 0.2),
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: (index) {
          _selectedTabIndex = index;
          _loadTabContent();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.live_tv_rounded),
            label: 'Live TV',
          ),
          NavigationDestination(
            icon: Icon(Icons.movie_rounded),
            label: 'Movies',
          ),
          NavigationDestination(
            icon: Icon(Icons.theater_comedy_rounded),
            label: 'Series/Drama',
          ),
        ],
      ),
    );
  }
}

class SeriesDetailScreen extends StatefulWidget {
  final XtreamService service;
  final dynamic seriesItem;
  final void Function(String title, String streamUrl) onPlayEpisode;

  const SeriesDetailScreen({
    super.key,
    required this.service,
    required this.seriesItem,
    required this.onPlayEpisode,
  });

  @override
  State<SeriesDetailScreen> createState() => _SeriesDetailScreenState();
}

class _SeriesDetailScreenState extends State<SeriesDetailScreen> {
  late Future> _detailsFuture;
  String? _selectedSeason;

  @override
  void initState() {
    super.initState();
    final seriesId = widget.seriesItem['series_id'];
    _detailsFuture = widget.service.fetchSeriesInfo(seriesId);
  }

  @override
  Widget build(BuildContext context) {
    final seriesName = widget.seriesItem['name']?.toString() ?? 'زنجیرە';

    return Scaffold(
      appBar: AppBar(title: Text(seriesName)),
      body: FutureBuilder>(
        future: _detailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }

          final data = snapshot.data ?? {};
          final episodesMap =
              (data['episodes'] as Map<String, dynamic>?) ?? {};
          final seasons = episodesMap.keys.toList();

          if (seasons.isEmpty) {
            return const Center(child: Text('هیچ ئەڵقەیەک بەردەست نییە.'));
          }

          _selectedSeason ??= seasons.first;
          final episodes =
              (episodesMap[_selectedSeason] as List<dynamic>?) ?? [];

          return Column(
            children: [
              SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: seasons.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final seasonKey = seasons[index];
                    final isSelected = seasonKey == _selectedSeason;
                    return ChoiceChip(
                      label: Text('وەرز $seasonKey'),
                      selected: isSelected,
                      onSelected: (_) =>
                          setState(() => _selectedSeason = seasonKey),
                    );
                  },
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: episodes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final ep = episodes[index] as Map<String, dynamic>;
                    final epId = ep['id'];
                    final ext = (ep['container_extension'] ?? 'mp4').toString();
                    final epTitle =
                        ep['title']?.toString() ?? 'ئەڵقەی ${index + 1}';

                    return ListTile(
                      tileColor: const Color(0xFF131A26),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      leading: const Icon(
                        Icons.play_arrow_rounded,
                        color: Color(0xFF00E5FF),
                      ),
                      title: Text(epTitle),
                      onTap: () {
                        if (epId != null) {
                          widget.onPlayEpisode(
                            '$seriesName - $epTitle',
                            widget.service.buildSeriesEpisodeUrl(epId, ext),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class StreamPlayerScreen extends StatefulWidget {
  final String title;
  final String streamUrl;

  const StreamPlayerScreen({
    super.key,
    required this.title,
    required this.streamUrl,
  });

  @override
  State<StreamPlayerScreen> createState() => _StreamPlayerScreenState();
}

class _StreamPlayerScreenState extends State<StreamPlayerScreen> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _videoController =
          VideoPlayerController.networkUrl(Uri.parse(widget.streamUrl));
      await _videoController.initialize();
      if (!mounted) return;
      setState(() {
        _chewieController = ChewieController(
          videoPlayerController: _videoController,
          autoPlay: true,
          looping: false,
          allowFullScreen: true,
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'نەتوانرا ڤیدیۆکە لێبدرێت:\n$e';
      });
    }
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.black,
      ),
      body: Center(
        child: _errorMessage != null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              )
            : _chewieController != null && _videoController.value.isInitialized
                ? Chewie(controller: _chewieController!)
                : const CircularProgressIndicator(),
      ),
    );
  }
}
