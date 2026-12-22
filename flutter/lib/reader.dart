import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
import 'slideshow.dart';
import 'ui.dart';

typedef OpenArticle = Future<void> Function(BuildContext context, int id);

class ReaderPage extends StatefulWidget {
  final OpenArticle openArticle;
  final VoidCallback? onOpenAccount;
  final bool explore;
  final bool saved;

  const ReaderPage({
    super.key,
    required this.openArticle,
    this.onOpenAccount,
    this.explore = false,
    this.saved = false,
  });

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  late Future<List<List<Json>>> future;
  final TextEditingController _searchController = TextEditingController();
  String search = '';
  String category = 'Semua';

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void reload() {
    future = Future.wait([
      api.list(widget.saved ? 'bookmarks' : 'articles'),
      api.list('categories'),
    ]);
  }

  Future<void> refresh() async {
    setState(reload);
    try {
      await future;
    } catch (_) {}
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      search = '';
      category = 'Semua';
    });
  }

  List<Widget> _buildHomeArticles(List<Json> rows) {
    Widget buildSlideshow() => NewsSlideshow(
      onSlideTap: rows.isEmpty
          ? null
          : (slide) {
              final matchIndex = rows.indexWhere(
                (a) =>
                    str(a['category']).toLowerCase() ==
                    slide.category.toLowerCase(),
              );
              open(matchIndex == -1 ? rows.first : rows[matchIndex]);
            },
    );

    final topIndex = rows.indexWhere(isTopStoryArticle);
    if (topIndex == -1) {
      return [
        buildSlideshow(),
        const SizedBox(height: AppSpacing.xl),
        ...rows.map(
          (a) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: NewsCard(a, () => open(a)),
          ),
        ),
      ];
    }

    final topStory = rows[topIndex];
    final others = [
      for (var i = 0; i < rows.length; i++)
        if (i != topIndex) rows[i],
    ];

    return [
      buildSlideshow(),
      const SizedBox(height: AppSpacing.xl),
      TopStoryCard(article: topStory, onTap: () => open(topStory)),
      if (others.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xl),
        const Text('Berita Terbaru', style: AppText.headlineMd),
        const SizedBox(height: AppSpacing.lg),
        ...others.map(
          (a) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: NewsCard(a, () => open(a)),
          ),
        ),
      ],
    ];
  }

  Future<void> open(Json article) async {
    await widget.openArticle(context, number(article['id']));
    if (mounted) await refresh();
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = ResponsiveContainer.horizontalMargin(context);

    return SafeArea(
      bottom: false,
      child: FutureBuilder<List<List<Json>>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingStateView();
          }
          if (snapshot.hasError) {
            return LoadError(snapshot.error!, () => setState(reload));
          }

          final all = snapshot.data![0];
          final cats = snapshot.data![1];
          final names = ['Semua', ...cats.map((e) => str(e['name']))];
          final chosen = names.contains(category) ? category : 'Semua';
          final query = search.trim().toLowerCase();

          final rows = all.where((a) {
            final matchCategory = chosen == 'Semua' || a['category'] == chosen;
            final matchQuery =
                query.isEmpty ||
                '${a['title']} ${a['content']}'.toLowerCase().contains(query);
            return matchCategory && matchQuery;
          }).toList();

          final hasActiveFilter = chosen != 'Semua' || query.isNotEmpty;
          final isHome = !widget.explore && !widget.saved;

          return RefreshIndicator(
            color: AppColors.brandInk,
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
              children: [
                ResponsiveContainer(
                  maxWidth: 840,
                  padding: EdgeInsets.fromLTRB(
                    horizontal,
                    AppSpacing.lg,
                    horizontal,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isHome) ...[
                        _HomeHeader(onOpenAccount: widget.onOpenAccount),
                        const SizedBox(height: AppSpacing.lg),
                        Text(formatTodayFull(), style: AppText.labelSm),
                        const SizedBox(height: AppSpacing.xs),
                        const Text(
                          'Wawasan hari ini',
                          style: AppText.headlineLg,
                        ),
                      ] else ...[
                        Padding(
                          padding: const EdgeInsets.only(
                            top: AppSpacing.xs,
                            bottom: AppSpacing.md,
                          ),
                          child: Text(
                            widget.saved ? 'Koleksi Anda' : 'Eksplorasi Berita',
                            style: AppText.headlineLg,
                          ),
                        ),
                        EditorialSearchBar(
                          controller: _searchController,
                          query: search,
                          onChanged: (v) => setState(() => search = v),
                          onClear: () {
                            _searchController.clear();
                            setState(() => search = '');
                          },
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xl),
                      CategoryChipBar(
                        categories: names,
                        selected: chosen,
                        onSelected: (n) => setState(() => category = n),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      if (rows.isEmpty)
                        EmptyStateView(
                          icon: Icons.article_outlined,
                          title: query.isNotEmpty
                              ? 'Berita tidak ditemukan'
                              : 'Belum ada berita pada kategori ini',
                          subtitle: query.isNotEmpty
                              ? 'Coba kata kunci lain atau hapus filter aktif.'
                              : 'Pilih kategori lain atau muat ulang halaman.',
                          actionLabel: hasActiveFilter ? 'Reset Filter' : null,
                          onAction: hasActiveFilter ? _resetFilters : null,
                        )
                      else if (isHome)
                        ..._buildHomeArticles(rows)
                      else ...[
                        ...rows.map(
                          (a) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: NewsCard(a, () => open(a)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final VoidCallback? onOpenAccount;
  const _HomeHeader({this.onOpenAccount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: NewsHubLogo(),
          ),
        ),
        if (onOpenAccount != null)
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              shape: BoxShape.circle,
              boxShadow: softCardShadow,
            ),
            child: IconButton(
              tooltip: api.user == null ? 'Masuk' : 'Akun Saya',
              onPressed: onOpenAccount,
              padding: EdgeInsets.zero,
              icon: Icon(
                api.user == null ? Icons.person_outline : Icons.person,
                size: 20,
                color: AppColors.brandInk,
              ),
            ),
          ),
      ],
    );
  }
}

class BasicDetail extends StatefulWidget {
  final int id;
  const BasicDetail(this.id, {super.key});

  @override
  State<BasicDetail> createState() => _BasicDetailState();
}

class _BasicDetailState extends State<BasicDetail> {
  late Future<List<dynamic>> future;

  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    future = Future.wait([
      api.detail(widget.id),
      api.list('comments', id: widget.id),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: FutureBuilder<List<dynamic>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingStateView();
          }
          if (snapshot.hasError) {
            return LoadError(snapshot.error!, () => setState(reload));
          }
          final a = snapshot.data![0] as Json;
          final comments = snapshot.data![1] as List<Json>;
          return ArticleDetailShell(
            article: a,
            extraSections: [
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  CopyArticlePillButton(article: a),
                  ShareArticlePillButton(article: a),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Diskusi (${comments.length})',
                style: AppText.headlineMd,
              ),
              const SizedBox(height: AppSpacing.md),
              if (comments.isEmpty)
                const EmptyStateView(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Belum ada komentar',
                  subtitle: 'Diskusi untuk artikel ini masih kosong.',
                )
              else
                CommentThreadList(comments: comments),
            ],
          );
        },
      ),
    );
  }
}

/// Shell halaman detail berita sesuai detail_berita_newshub/code.html (hero image + rounded-t-sheet 28px).
class ArticleDetailShell extends StatefulWidget {
  final Json article;
  final List<Widget> extraSections;

  const ArticleDetailShell({
    super.key,
    required this.article,
    required this.extraSections,
  });

  @override
  State<ArticleDetailShell> createState() => _ArticleDetailShellState();
}

class _ArticleDetailShellState extends State<ArticleDetailShell> {
  static const double _minFontSize = 14;
  static const double _maxFontSize = 24;
  static const double _fontStep = 2;

  final ScrollController _scrollController = ScrollController();
  double _progress = 0;
  double _fontSize = 16;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollProgress);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateScrollProgress);
    _scrollController.dispose();
    super.dispose();
  }

  void _updateScrollProgress() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final max = pos.maxScrollExtent;
    final next = max <= 0 ? 0.0 : (pos.pixels / max).clamp(0.0, 1.0);
    if ((next - _progress).abs() >= 0.005 || (next == 0 && _progress != 0)) {
      setState(() => _progress = next);
    }
  }

  void _changeFontSize(double delta) {
    final next = (_fontSize + delta).clamp(_minFontSize, _maxFontSize);
    if (next == _fontSize) return;
    setState(() => _fontSize = next);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollProgress());
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 768;
    final heroHeight = isWide ? 340.0 : 270.0;
    final horizontal = ResponsiveContainer.horizontalMargin(context);

    return Stack(
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (_) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _updateScrollProgress(),
            );
            return false;
          },
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    NewsImage(
                      str(widget.article['image_url']),
                      height: heroHeight,
                      radius: 0,
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.28),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: EdgeInsets.all(horizontal),
                        child: Material(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(999),
                          elevation: 2,
                          shadowColor: AppColors.cardShadow,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => Navigator.pop(context),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg,
                                vertical: AppSpacing.sm,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.arrow_back_rounded,
                                    size: 18,
                                    color: AppColors.brandInk,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    'Kembali',
                                    style: AppText.labelLg.copyWith(
                                      color: AppColors.brandInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -24),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.bgPrimary,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(AppRadii.sheet),
                      ),
                    ),
                    child: ResponsiveContainer(
                      maxWidth: 720,
                      padding: EdgeInsets.fromLTRB(
                        horizontal,
                        AppSpacing.xxl,
                        horizontal,
                        AppSpacing.xxl,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ArticleBody(
                            widget.article,
                            fontSize: _fontSize,
                            canDecreaseFont: _fontSize > _minFontSize,
                            canIncreaseFont: _fontSize < _maxFontSize,
                            onDecreaseFont: () => _changeFontSize(-_fontStep),
                            onIncreaseFont: () => _changeFontSize(_fontStep),
                          ),
                          ...widget.extraSections,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Reading Progress Bar di paling atas layar
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                LinearProgressIndicator(
                  value: _progress,
                  minHeight: 4,
                  backgroundColor: AppColors.surfaceMuted.withValues(
                    alpha: 0.75,
                  ),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.accentSand,
                  ),
                ),
                AnimatedOpacity(
                  opacity: _progress > 0.02 ? 1 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: AppSpacing.sm,
                        right: horizontal,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm + 2,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandInk.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: softCardShadow,
                        ),
                        child: Text(
                          '${(_progress * 100).round()}%',
                          style: AppText.labelSm.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ArticleBody extends StatelessWidget {
  final Json a;
  final double fontSize;
  final VoidCallback? onDecreaseFont;
  final VoidCallback? onIncreaseFont;
  final bool canDecreaseFont;
  final bool canIncreaseFont;

  const ArticleBody(
    this.a, {
    super.key,
    this.fontSize = 16,
    this.onDecreaseFont,
    this.onIncreaseFont,
    this.canDecreaseFont = true,
    this.canIncreaseFont = true,
  });

  @override
  Widget build(BuildContext context) {
    final author = str(a['author']);
    final dateText = formatArticleDate(str(a['created_at']));
    final readTime = estimateReadMinutes(str(a['content']));
    final bodyStyle = AppText.bodyLg.copyWith(fontSize: fontSize);
    final paragraphs = str(a['content'])
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CategoryBadge(str(a['category'])),
        const SizedBox(height: AppSpacing.md),
        Text(str(a['title']), style: AppText.headlineLg),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            InitialsAvatar(name: author, size: 36),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(author, style: AppText.labelLg),
                  Text(
                    '$dateText • $readTime menit baca',
                    style: AppText.labelSm,
                  ),
                ],
              ),
            ),
            if (onDecreaseFont != null || onIncreaseFont != null) ...[
              const SizedBox(width: AppSpacing.sm),
              _FontSizeControl(
                fontSize: fontSize,
                canDecrease: canDecreaseFont,
                canIncrease: canIncreaseFont,
                onDecrease: onDecreaseFont,
                onIncrease: onIncreaseFont,
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        if (paragraphs.isEmpty)
          Text(str(a['content']), style: bodyStyle)
        else
          ...paragraphs.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Text(p, style: bodyStyle),
            ),
          ),
      ],
    );
  }
}

class _FontSizeControl extends StatelessWidget {
  final double fontSize;
  final bool canDecrease;
  final bool canIncrease;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  const _FontSizeControl({
    required this.fontSize,
    required this.canDecrease,
    required this.canIncrease,
    this.onDecrease,
    this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.surfaceMuted),
        boxShadow: softCardShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FontStepButton(
            label: 'A-',
            tooltip: 'Perkecil teks',
            enabled: canDecrease,
            onTap: canDecrease ? onDecrease : null,
          ),
          Container(width: 1, height: 18, color: AppColors.surfaceMuted),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(
              '${fontSize.round()}',
              style: AppText.labelSm.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(width: 1, height: 18, color: AppColors.surfaceMuted),
          _FontStepButton(
            label: 'A+',
            tooltip: 'Perbesar teks',
            enabled: canIncrease,
            onTap: canIncrease ? onIncrease : null,
          ),
        ],
      ),
    );
  }
}

class _FontStepButton extends StatelessWidget {
  final String label;
  final String tooltip;
  final bool enabled;
  final VoidCallback? onTap;

  const _FontStepButton({
    required this.label,
    required this.tooltip,
    required this.enabled,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 34, minHeight: 32),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              label,
              style: AppText.labelMd.copyWith(
                color: enabled ? AppColors.brandInk : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Mengembalikan ID komentar induk yang valid (> 0), atau null untuk komentar utama.
int? commentParentId(Json comment) {
  final raw = comment['parent_id'];
  if (raw == null) return null;
  final parsed = raw is int ? raw : int.tryParse(raw.toString().trim());
  if (parsed == null || parsed <= 0) return null;
  return parsed;
}

/// Daftar komentar berulir (threaded) yang mengelompokkan balasan menjorok di bawah induknya.
class CommentThreadList extends StatelessWidget {
  final List<Json> comments;
  final VoidCallback? Function(Json comment)? onLike;
  final VoidCallback? Function(Json comment, bool isReply)? onReply;
  final Widget? Function(Json comment)? trailingBuilder;

  const CommentThreadList({
    super.key,
    required this.comments,
    this.onLike,
    this.onReply,
    this.trailingBuilder,
  });

  int? _resolveRootId(Json comment, Map<int, Json> byId) {
    var pid = commentParentId(comment);
    if (pid == null) return null;
    final seen = <int>{number(comment['id'])};
    while (pid != null && byId.containsKey(pid) && !seen.contains(pid)) {
      seen.add(pid);
      final grandParent = commentParentId(byId[pid]!);
      if (grandParent == null) return pid;
      pid = grandParent;
    }
    return pid != null && byId.containsKey(pid) ? pid : null;
  }

  @override
  Widget build(BuildContext context) {
    final byId = <int, Json>{
      for (final c in comments)
        if (number(c['id']) > 0) number(c['id']): c,
    };
    final rootComments = <Json>[];
    final repliesByParent = <int, List<Json>>{};

    for (final c in comments) {
      final rootId = _resolveRootId(c, byId);
      if (rootId == null) {
        rootComments.add(c);
      } else {
        repliesByParent.putIfAbsent(rootId, () => <Json>[]).add(c);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final m in rootComments) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: CommentCard(
              comment: m,
              onLike: onLike?.call(m),
              onReply: onReply?.call(m, false),
              trailing: trailingBuilder?.call(m),
            ),
          ),
          if (repliesByParent[number(m['id'])] case final rawReplies?
              when rawReplies.isNotEmpty)
            Builder(
              builder: (_) {
                final replies = List<Json>.from(rawReplies)
                  ..sort((a, b) => number(a['id']).compareTo(number(b['id'])));
                return Container(
                  margin: const EdgeInsets.only(
                    left: AppSpacing.md,
                    bottom: AppSpacing.sm,
                  ),
                  padding: const EdgeInsets.only(left: AppSpacing.md),
                  decoration: const BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: AppColors.accentSandSoft,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: replies
                        .map(
                          (r) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: CommentCard(
                              comment: r,
                              onLike: onLike?.call(r),
                              onReply: onReply?.call(r, true),
                              trailing: trailingBuilder?.call(r),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                );
              },
            ),
        ],
      ],
    );
  }
}

/// Tombol aksi berbentuk pill dengan gaya Soft Sand untuk halaman detail artikel.
class DetailPillButton extends StatelessWidget {
  final bool active;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const DetailPillButton({
    super.key,
    required this.active,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: active ? AppColors.brandInk : AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(999),
        boxShadow: softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md + 2,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: active ? Colors.white : AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.xs + 2),
                Text(
                  label,
                  style: AppText.labelLg.copyWith(
                    color: active ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol bersama untuk menyalin isi teks berita ke clipboard.
class CopyArticlePillButton extends StatelessWidget {
  final Json article;

  const CopyArticlePillButton({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return DetailPillButton(
      active: false,
      icon: Icons.copy_rounded,
      label: 'Salin',
      onTap: () async {
        await Clipboard.setData(
          ClipboardData(text: '${article['title']}\n\n${article['content']}'),
        );
        if (context.mounted) {
          notice(
            context,
            'Berita berhasil disalin.',
            isSuccess: true,
          );
        }
      },
    );
  }
}

/// Tombol bersama untuk membuka modal bottom sheet Bagikan (Share).
class ShareArticlePillButton extends StatelessWidget {
  final Json article;

  const ShareArticlePillButton({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return DetailPillButton(
      active: false,
      icon: Icons.share_outlined,
      label: 'Bagikan',
      onTap: () => showArticleShareSheet(context, article),
    );
  }
}

/// Membentuk URL artikel dinamis (origin Web saat ini atau fallback dari Api.base).
String buildArticleShareUrl(int articleId) {
  if (kIsWeb &&
      (Uri.base.scheme == 'http' || Uri.base.scheme == 'https') &&
      Uri.base.host.isNotEmpty) {
    return '${Uri.base.origin}/#/article/$articleId';
  }
  final apiUri = Uri.tryParse(Api.base);
  if (apiUri != null &&
      (apiUri.scheme == 'http' || apiUri.scheme == 'https') &&
      apiUri.authority.isNotEmpty) {
    return '${apiUri.scheme}://${apiUri.authority}/#/article/$articleId';
  }
  return 'http://localhost/#/article/$articleId';
}

/// Mengambil ringkasan singkat isi artikel untuk pesan bagikan.
String buildArticleExcerpt(String content, {int maxLength = 140}) {
  final normalized = content.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (normalized.length <= maxLength) return normalized;
  return '${normalized.substring(0, maxLength).trimRight()}...';
}

/// Menampilkan modal bottom sheet Bagikan bernuansa Soft Sand (WhatsApp, Facebook, Salin Link).
Future<void> showArticleShareSheet(
  BuildContext context,
  Json article, {
  Future<bool> Function(Uri uri)? launcher,
}) {
  final articleId = number(article['id']);
  final title = str(article['title']).trim();
  final excerpt = buildArticleExcerpt(str(article['content']));
  final articleUrl = buildArticleShareUrl(articleId);
  final whatsappText = excerpt.isEmpty
      ? '$title\n\nBaca selengkapnya: $articleUrl'
      : '$title\n\n$excerpt\n\nBaca selengkapnya: $articleUrl';
  final whatsappUri = Uri.https('wa.me', '/', {'text': whatsappText});
  final facebookUri = Uri.https('www.facebook.com', '/sharer/sharer.php', {
    'u': articleUrl,
  });

  Future<bool> openExternal(Uri uri) async {
    try {
      if (launcher != null) return await launcher(uri);
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.bgPrimary,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
    ),
    builder: (sheetContext) {
      final horizontal = ResponsiveContainer.horizontalMargin(sheetContext);

      Future<void> handleExternalShare({
        required Uri uri,
        required String fallbackText,
        required String fallbackMessage,
      }) async {
        final launched = await openExternal(uri);
        if (launched) {
          if (sheetContext.mounted) Navigator.pop(sheetContext);
          return;
        }
        await Clipboard.setData(ClipboardData(text: fallbackText));
        if (sheetContext.mounted) Navigator.pop(sheetContext);
        if (context.mounted) {
          notice(context, fallbackMessage);
        }
      }

      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontal,
            AppSpacing.md,
            horizontal,
            AppSpacing.xl,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.accentSand.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Bagikan Berita', style: AppText.headlineMd),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (title.isNotEmpty) ...[
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyMd.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  _ShareOptionTile(
                    icon: Icons.chat_rounded,
                    iconBg: AppColors.statusSuccess.withValues(alpha: 0.12),
                    iconColor: AppColors.statusSuccess,
                    title: 'WhatsApp',
                    subtitle: 'Bagikan judul, ringkasan & tautan berita',
                    onTap: () => handleExternalShare(
                      uri: whatsappUri,
                      fallbackText: whatsappText,
                      fallbackMessage:
                          'WhatsApp tidak dapat dibuka. Pesan bagikan disalin ke clipboard.',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _ShareOptionTile(
                    icon: Icons.public_rounded,
                    iconBg: AppColors.brandInk.withValues(alpha: 0.08),
                    iconColor: AppColors.brandInk,
                    title: 'Facebook',
                    subtitle: 'Bagikan tautan artikel ke Facebook',
                    onTap: () => handleExternalShare(
                      uri: facebookUri,
                      fallbackText: articleUrl,
                      fallbackMessage:
                          'Facebook tidak dapat dibuka. Tautan berita disalin ke clipboard.',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _ShareOptionTile(
                    icon: Icons.link_rounded,
                    iconBg: AppColors.accentSandSoft,
                    iconColor: AppColors.onAccentSandSoft,
                    title: 'Salin Link',
                    subtitle: articleUrl,
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: articleUrl));
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                      if (context.mounted) {
                        notice(
                          context,
                          'Tautan berita berhasil disalin',
                          isSuccess: true,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Catatan: Saat ini aplikasi berjalan di lingkungan lokal (demo). Pratinjau tautan eksternal seperti Facebook akan optimal setelah aplikasi di-deploy ke domain publik.',
                            style: AppText.labelSm.copyWith(height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _ShareOptionTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ShareOptionTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.labelLg),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.labelSm,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu komentar pembaca sesuai detail_berita_newshub/code.html.
class CommentCard extends StatelessWidget {
  final Json comment;
  final Widget? trailing;
  final VoidCallback? onLike;
  final VoidCallback? onReply;

  const CommentCard({
    super.key,
    required this.comment,
    this.trailing,
    this.onLike,
    this.onReply,
  });

  Widget _buildCommentText(String raw) {
    if (raw.startsWith('@')) {
      final sep = raw.indexOf(': ');
      if (sep > 1 && sep <= 60) {
        final mention = raw.substring(0, sep);
        final message = raw.substring(sep + 2);
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$mention ',
                style: AppText.labelLg.copyWith(color: AppColors.brandInk),
              ),
              TextSpan(text: message, style: AppText.bodyMd),
            ],
          ),
        );
      }
    }
    return Text(raw, style: AppText.bodyMd);
  }

  @override
  Widget build(BuildContext context) {
    final likes = number(comment['likes']);
    final liked = comment['liked'] == true;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  str(comment['name']),
                  style: AppText.labelLg,
                ),
              ),
              Text(
                formatArticleDate(str(comment['created_at'])),
                style: AppText.labelSm,
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.xs),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          _buildCommentText(str(comment['comment'])),
          if (onLike != null || likes > 0 || onReply != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                if (onLike != null || likes > 0)
                  Material(
                    color: liked ? AppColors.brandInk : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: onLike,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs + 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              liked
                                  ? Icons.thumb_up
                                  : Icons.thumb_up_alt_outlined,
                              size: 14,
                              color: liked
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                            const SizedBox(width: AppSpacing.xs + 2),
                            Text(
                              'Like ($likes)',
                              style: AppText.labelSm.copyWith(
                                color: liked
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (onReply != null)
                  Material(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: onReply,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs + 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.reply_rounded,
                              size: 14,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: AppSpacing.xs + 2),
                            Text(
                              'Balas',
                              style: AppText.labelSm.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
