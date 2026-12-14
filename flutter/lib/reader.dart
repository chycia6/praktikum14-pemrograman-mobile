import 'package:flutter/material.dart';
import 'api.dart';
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
    final topIndex = rows.indexWhere(isTopStoryArticle);
    if (topIndex == -1) {
      return rows
          .map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: NewsCard(a, () => open(a)),
            ),
          )
          .toList();
    }

    final topStory = rows[topIndex];
    final others = [
      for (var i = 0; i < rows.length; i++)
        if (i != topIndex) rows[i],
    ];

    return [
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
              const SizedBox(height: AppSpacing.lg),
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
                ...comments.map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: CommentCard(comment: m),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Shell halaman detail berita sesuai detail_berita_newshub/code.html (hero image + rounded-t-sheet 28px).
class ArticleDetailShell extends StatelessWidget {
  final Json article;
  final List<Widget> extraSections;

  const ArticleDetailShell({
    super.key,
    required this.article,
    required this.extraSections,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 768;
    final heroHeight = isWide ? 340.0 : 270.0;
    final horizontal = ResponsiveContainer.horizontalMargin(context);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              NewsImage(
                str(article['image_url']),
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
                    ArticleBody(article),
                    ...extraSections,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ArticleBody extends StatelessWidget {
  final Json a;
  const ArticleBody(this.a, {super.key});

  @override
  Widget build(BuildContext context) {
    final author = str(a['author']);
    final dateText = formatArticleDate(str(a['created_at']));
    final readTime = estimateReadMinutes(str(a['content']));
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
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        if (paragraphs.isEmpty)
          Text(str(a['content']), style: AppText.bodyLg)
        else
          ...paragraphs.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Text(p, style: AppText.bodyLg),
            ),
          ),
      ],
    );
  }
}

/// Kartu komentar pembaca sesuai detail_berita_newshub/code.html.
class CommentCard extends StatelessWidget {
  final Json comment;
  final Widget? trailing;

  const CommentCard({
    super.key,
    required this.comment,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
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
          Text(str(comment['comment']), style: AppText.bodyMd),
        ],
      ),
    );
  }
}
