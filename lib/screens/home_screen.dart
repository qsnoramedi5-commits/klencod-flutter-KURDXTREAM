import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../config/servers.dart';
import '../models/xtream_models.dart';
import '../services/xtream_api_service.dart';
import '../widgets/kurd_tv_logo.dart';
import 'player_screen.dart';
import 'series_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedServerIndex = 0;
  int _currentTab = 0; // 0: Live TV, 1: Movies, 2: Series/Dramas
  String _searchQuery = '';
  String? _selectedCategoryId;

  late XtreamApiService _api;
  AccountStatus? _accountStatus;
  bool _isLoading = true;
  String? _errorMessage;

  List<XtreamCategory> _categories = [];
  List<LiveChannel> _liveChannels = [];
  List<VodMovie> _movies = [];
  List<SeriesItem> _series = [];

  @override
  void initState() {
    super.initState();
    _initServer(0);
  }

  Future<void> _initServer(int index) async {
    setState(() {
      _selectedServerIndex = index;
      _isLoading = true;
      _errorMessage = null;
      _selectedCategoryId = null;
      _api = XtreamApiService(kConfiguredServers[index]);
    });

    try {
      final status = await _api.getAccountStatus();
      if (!mounted) return;
      setState(() => _accountStatus = status);
      await _loadTabData();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not connect to ${kConfiguredServers[index].name}.\nCheck server availability or credentials.';
      });
    }
  }

  Future<void> _loadTabData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (_currentTab == 0) {
        final cats = await _api.getCategories('get_live_categories');
        final streams =
            await _api.getLiveStreams(categoryId: _selectedCategoryId);
        if (!mounted) return;
        setState(() {
          _categories = cats;
          _liveChannels = streams;
          _isLoading = false;
        });
      } else if (_currentTab == 1) {
        final cats = await _api.getCategories('get_vod_categories');
        final vod = await _api.getVodStreams(categoryId: _selectedCategoryId);
        if (!mounted) return;
        setState(() {
          _categories = cats;
          _movies = vod;
          _isLoading = false;
        });
      } else {
        final cats = await _api.getCategories('get_series_categories');
        final ser = await _api.getSeries(categoryId: _selectedCategoryId);
        if (!mounted) return;
        setState(() {
          _categories = cats;
          _series = ser;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error loading content from server.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        elevation: 0,
        title: const KurdTvLogo(size: 34),
        actions: [
          // Server Selector Dropdown (No Login Screen Needed)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.4)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _selectedServerIndex,
                dropdownColor: const Color(0xFF1E293B),
                icon: const Icon(Icons.dns_rounded,
                    color: Color(0xFF00E5FF), size: 18),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                items: List.generate(
                  kConfiguredServers.length,
                  (i) => DropdownMenuItem(
                    value: i,
                    child: Text(kConfiguredServers[i].name),
                  ),
                ),
                onChanged: (val) {
                  if (val != null) _initServer(val);
                },
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Expiration Date & Account Status Card
          _buildExpirationBanner(),

          // Search Input
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: _currentTab == 0
                    ? 'Search live channels...'
                    : _currentTab == 1
                        ? 'Search movies...'
                        : 'Search series & dramas...',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF00E5FF)),
                filled: true,
                fillColor: const Color(0xFF161E31),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
            ),
          ),

          // Category Horizontal Strip
          if (_categories.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                itemCount: _categories.length + 1,
                itemBuilder: (context, index) {
                  final isAll = index == 0;
                  final catId = isAll ? null : _categories[index - 1].categoryId;
                  final label =
                      isAll ? 'All' : _categories[index - 1].categoryName;
                  final isSelected = _selectedCategoryId == catId;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(label),
                      selected: isSelected,
                      backgroundColor: const Color(0xFF161E31),
                      selectedColor: const Color(0xFF00E5FF),
                      checkmarkColor: Colors.black,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.black : Colors.white70,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedCategoryId = catId);
                        _loadTabData();
                      },
                    ),
                  );
                },
              ),
            ),

          // Content Body
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00E5FF)),
                  )
                : _errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.wifi_off_rounded,
                                  color: Colors.redAccent, size: 48),
                              const SizedBox(height: 12),
                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () =>
                                    _initServer(_selectedServerIndex),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry Connection'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _buildActiveSection(),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF111827),
        indicatorColor: const Color(0xFF00E5FF).withOpacity(0.2),
        selectedIndex: _currentTab,
        onDestinationSelected: (idx) {
          setState(() {
            _currentTab = idx;
            _selectedCategoryId = null;
            _searchQuery = '';
          });
          _loadTabData();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.live_tv_outlined, color: Colors.white60),
            selectedIcon: Icon(Icons.live_tv, color: Color(0xFF00E5FF)),
            label: 'Live TV',
          ),
          NavigationDestination(
            icon: Icon(Icons.movie_outlined, color: Colors.white60),
            selectedIcon: Icon(Icons.movie, color: Color(0xFF00E5FF)),
            label: 'Movies',
          ),
          NavigationDestination(
            icon: Icon(Icons.video_library_outlined, color: Colors.white60),
            selectedIcon: Icon(Icons.video_library, color: Color(0xFF00E5FF)),
            label: 'Series & Dramas',
          ),
        ],
      ),
    );
  }

  Widget _buildExpirationBanner() {
    final status = _accountStatus;
    final expired = status?.isExpired ?? false;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: expired
              ? [const Color(0xFF451A1A), const Color(0xFF2B1111)]
              : [const Color(0xFF132A3E), const Color(0xFF161E31)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: expired
              ? Colors.redAccent.withOpacity(0.5)
              : const Color(0xFF00E5FF).withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            expired ? Icons.error_outline : Icons.verified_user_rounded,
            color: expired ? Colors.redAccent : const Color(0xFF00E5FF),
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status == null
                      ? 'Checking subscription expiry...'
                      : 'Expires: ${status.formattedExpiration}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (status != null)
                  Text(
                    'Status: ${status.status} • Connections: ${status.activeConnections}/${status.maxConnections}',
                    style: const TextStyle(color: Colors.white60, fontSize: 11),
                  ),
              ],
            ),
          ),
          if (status != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: expired
                    ? Colors.redAccent.withOpacity(0.2)
                    : const Color(0xFF00E5FF).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                status.remainingTimeText,
                style: TextStyle(
                  color: expired ? Colors.redAccent : const Color(0xFF00E5FF),
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActiveSection() {
    if (_currentTab == 0) {
      final filtered = _liveChannels
          .where((c) =>
              c.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
      return ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final ch = filtered[index];
          return ListTile(
            tileColor: const Color(0xFF161E31),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: ch.streamIcon,
                width: 46,
                height: 46,
                fit: BoxFit.contain,
                errorWidget: (_, __, ___) => const Icon(
                  Icons.live_tv,
                  color: Color(0xFF00E5FF),
                  size: 30,
                ),
              ),
            ),
            title: Text(
              ch.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: const Icon(Icons.play_arrow_rounded,
                color: Color(0xFF00E5FF), size: 30),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PlayerScreen(
                    title: ch.name,
                    streamUrl: _api.buildLiveUrl(ch.streamId),
                    isLive: true,
                  ),
                ),
              );
            },
          );
        },
      );
    }

    if (_currentTab == 1) {
      final filtered = _movies
          .where((m) =>
              m.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
      return GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.62,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final movie = filtered[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PlayerScreen(
                    title: movie.name,
                    streamUrl: _api.buildMovieUrl(
                        movie.streamId, movie.containerExtension),
                  ),
                ),
              );
            },
            child: _PosterCard(
              title: movie.name,
              imageUrl: movie.streamIcon,
              rating: movie.rating,
            ),
          );
        },
      );
    }

    // Tab 2: Series & Dramas
    final filtered = _series
        .where(
            (s) => s.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.62,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final item = filtered[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SeriesDetailScreen(series: item, api: _api),
              ),
            );
          },
          child: _PosterCard(
            title: item.name,
            imageUrl: item.cover,
            rating: item.rating,
          ),
        );
      },
    );
  }
}

class _PosterCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final String rating;

  const _PosterCard({
    required this.title,
    required this.imageUrl,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161E31),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    color: const Color(0xFF1E293B),
                    child: const Icon(Icons.movie_filter,
                        color: Colors.white30, size: 36),
                  ),
                ),
                if (rating.isNotEmpty && rating != '0')
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 11),
                          const SizedBox(width: 2),
                          Text(
                            rating,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
