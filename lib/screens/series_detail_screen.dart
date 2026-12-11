import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/xtream_models.dart';
import '../services/xtream_api_service.dart';
import 'player_screen.dart';

class SeriesDetailScreen extends StatefulWidget {
  final SeriesItem series;
  final XtreamApiService api;

  const SeriesDetailScreen({
    super.key,
    required this.series,
    required this.api,
  });

  @override
  State<SeriesDetailScreen> createState() => _SeriesDetailScreenState();
}

class _SeriesDetailScreenState extends State<SeriesDetailScreen> {
  Map<String, List<EpisodeItem>> _seasons = {};
  String? _selectedSeason;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEpisodes();
  }

  Future<void> _loadEpisodes() async {
    try {
      final data = await widget.api.getSeriesEpisodes(widget.series.seriesId);
      if (!mounted) return;
      setState(() {
        _seasons = data;
        if (data.isNotEmpty) {
          _selectedSeason = data.keys.first;
        }
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final episodes =
        _selectedSeason != null ? (_seasons[_selectedSeason] ?? []) : [];

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        title: Text(widget.series.name),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00E5FF)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Info
                Container(
                  padding: const EdgeInsets.all(16),
                  color: const Color(0xFF111827),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: CachedNetworkImage(
                          imageUrl: widget.series.cover,
                          width: 95,
                          height: 135,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Container(
                            width: 95,
                            height: 135,
                            color: Colors.white10,
                            child: const Icon(Icons.tv, color: Colors.white38),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.series.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (widget.series.rating.isNotEmpty)
                              Row(
                                children: [
                                  const Icon(Icons.star,
                                      color: Colors.amber, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    widget.series.rating,
                                    style:
                                        const TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            const SizedBox(height: 8),
                            Text(
                              widget.series.plot.isEmpty
                                  ? 'Select a season and episode below to start watching.'
                                  : widget.series.plot,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Season Selector Chips
                if (_seasons.isNotEmpty)
                  SizedBox(
                    height: 54,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      children: _seasons.keys.map((season) {
                        final selected = season == _selectedSeason;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('Season $season'),
                            selected: selected,
                            selectedColor: const Color(0xFF00E5FF),
                            labelStyle: TextStyle(
                              color: selected ? Colors.black : Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedSeason = season),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                // Episodes List
                Expanded(
                  child: episodes.isEmpty
                      ? const Center(
                          child: Text(
                            'No episodes found for this series.',
                            style: TextStyle(color: Colors.white54),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: episodes.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final ep = episodes[index];
                            return ListTile(
                              tileColor: const Color(0xFF161E31),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              leading: CircleAvatar(
                                backgroundColor:
                                    const Color(0xFF00E5FF).withOpacity(0.15),
                                child: Text(
                                  '${ep.episodeNum}',
                                  style: const TextStyle(
                                    color: Color(0xFF00E5FF),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                ep.title,
                                style: const TextStyle(color: Colors.white),
                              ),
                              trailing: const Icon(
                                Icons.play_circle_fill,
                                color: Color(0xFF00E5FF),
                                size: 30,
                              ),
                              onTap: () {
                                final url = widget.api.buildEpisodeUrl(
                                    ep.id, ep.containerExtension);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PlayerScreen(
                                      title:
                                          '${widget.series.name} - E${ep.episodeNum}',
                                      streamUrl: url,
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
    );
  }
}
