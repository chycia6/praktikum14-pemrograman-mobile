import 'package:flutter/material.dart';
import 'api.dart';
import 'auth.dart';
import 'reader.dart';
import 'ui.dart';

/// Halaman Panel Admin sesuai akun_admin_newshub/code.html dengan tab Kelola Berita & Kelola Kategori.
class AdminAccountPage extends StatefulWidget {
  final VoidCallback changed;

  const AdminAccountPage({super.key, required this.changed});

  @override
  State<AdminAccountPage> createState() => _AdminAccountPageState();
}

class _AdminAccountPageState extends State<AdminAccountPage> {
  int _tabIndex = 0; // 0: Kelola Berita, 1: Kelola Kategori
  Future<Json>? _statsFuture;
  late Future<List<Json>> _articlesFuture;
  late Future<List<Json>> _categoriesFuture;
  final TextEditingController _newCategoryCtrl = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reloadAll();
  }

  @override
  void dispose() {
    _newCategoryCtrl.dispose();
    super.dispose();
  }

  void _reloadAll() {
    _statsFuture = api.request('GET', 'stats');
    _articlesFuture = api.list('articles');
    _categoriesFuture = api.list('categories');
  }

  void _reloadStats() {
    _statsFuture = api.request('GET', 'stats');
  }

  Future<Json> _ensureStatsFuture() =>
      _statsFuture ??= api.request('GET', 'stats');

  Future<void> _refresh() async {
    setState(_reloadAll);
    try {
      await Future.wait([
        _ensureStatsFuture(),
        _articlesFuture,
        _categoriesFuture,
      ]);
    } catch (_) {}
  }

  Future<void> _logout() async {
    setState(() => _busy = true);
    try {
      await api.logout();
    } catch (e) {
      if (mounted) notice(context, e, isError: true);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        widget.changed();
      }
    }
  }

  Future<void> _openArticleEditor([Json? row]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ArticleEditor(row: row)),
    );
    if (saved == true && mounted) {
      notice(
        context,
        row == null ? 'Berita berhasil diterbitkan.' : 'Berita diperbarui.',
        isSuccess: true,
      );
      setState(() {
        _reloadStats();
        _articlesFuture = api.list('articles');
      });
    }
  }

  Future<void> _deleteArticle(Json row) async {
    if (!await confirm(
          context,
          'Hapus berita?',
          'Berita beserta komentar dan reaksinya akan dihapus permanen.',
        ) ||
        !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      await api.request('DELETE', 'articles', id: number(row['id']));
      if (mounted) {
        notice(context, 'Berita dihapus.', isSuccess: true);
        setState(() {
          _reloadStats();
          _articlesFuture = api.list('articles');
        });
      }
    } catch (e) {
      if (mounted) notice(context, e, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addCategoryInline() async {
    final name = _newCategoryCtrl.text.trim();
    if (name.length < 2 || name.length > 60) {
      notice(context, 'Nama kategori 2–60 karakter.', isError: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await api.request('POST', 'categories', body: {'name': name});
      _newCategoryCtrl.clear();
      if (mounted) {
        notice(context, 'Kategori ditambahkan.', isSuccess: true);
        setState(() {
          _reloadStats();
          _categoriesFuture = api.list('categories');
        });
      }
    } catch (e) {
      if (mounted) notice(context, e, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editCategory(Json row) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => NameDialog(
        initial: str(row['name']),
        title: 'Edit kategori',
      ),
    );
    if (value == null || value.trim().isEmpty || !mounted) return;
    setState(() => _busy = true);
    try {
      await api.request(
        'PUT',
        'categories',
        id: number(row['id']),
        body: {'name': value.trim()},
      );
      if (mounted) {
        notice(context, 'Kategori diperbarui.', isSuccess: true);
        setState(() {
          _reloadStats();
          _categoriesFuture = api.list('categories');
          _articlesFuture = api.list('articles');
        });
      }
    } catch (e) {
      if (mounted) notice(context, e, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteCategory(Json row) async {
    if (!await confirm(
          context,
          'Hapus kategori?',
          'Kategori "${str(row['name'])}" akan dihapus jika tidak dipakai berita.',
        ) ||
        !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      await api.request('DELETE', 'categories', id: number(row['id']));
      if (mounted) {
        notice(context, 'Kategori dihapus.', isSuccess: true);
        setState(() {
          _reloadStats();
          _categoriesFuture = api.list('categories');
        });
      }
    } catch (e) {
      if (mounted) notice(context, e, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pushAdminTool(String title, Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: AppColors.bgPrimary,
          appBar: AppBar(title: Text(title, style: AppText.headlineMd)),
          body: page,
        ),
      ),
    );
    if (mounted) setState(_reloadStats);
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = ResponsiveContainer.horizontalMargin(context);
    final name = str(api.user?['name']);
    final email = str(api.user?['email']);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.brandInk,
        onRefresh: _refresh,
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Panel Admin', style: AppText.headlineLg),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _AdminLogoutPill(busy: _busy, onTap: _logout),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // Compact Admin Profile Card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      boxShadow: softCardShadow,
                    ),
                    child: Row(
                      children: [
                        InitialsAvatar(
                          name: name,
                          size: 48,
                          textStyle: AppText.titleMd,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: AppSpacing.sm,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(name, style: AppText.titleMd),
                                  const AccentSandBadge('Admin'),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(email, style: AppText.labelSm),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit nama',
                          onPressed: _busy
                              ? null
                              : () async {
                                  final ok = await editProfileName(context);
                                  if (ok && mounted) setState(() {});
                                },
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildStatsSection(),
                  const SizedBox(height: AppSpacing.md),
                  // Akses cepat moderasi komentar & kelola member
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _QuickToolChip(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: 'Moderasi Komentar',
                          onTap: () => _pushAdminTool(
                            'Moderasi Komentar',
                            const ManagePage('moderation'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _QuickToolChip(
                          icon: Icons.people_outline_rounded,
                          label: 'Kelola Member',
                          onTap: () => _pushAdminTool(
                            'Kelola Member',
                            const ManagePage('members'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // Segmented Tabs: Kelola Berita | Kelola Kategori
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SegmentButton(
                            label: 'Kelola Berita',
                            selected: _tabIndex == 0,
                            onTap: () => setState(() => _tabIndex = 0),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _SegmentButton(
                            label: 'Kelola Kategori',
                            selected: _tabIndex == 1,
                            onTap: () => setState(() => _tabIndex = 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (_tabIndex == 0)
                    _buildArticlesPanel()
                  else
                    _buildCategoriesPanel(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Statistik Portal', style: AppText.titleMd),
            ),
            IconButton(
              tooltip: 'Muat ulang statistik',
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(_reloadStats),
              icon: const Icon(
                Icons.refresh_rounded,
                size: 18,
                color: AppColors.brandInk,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        FutureBuilder<Json>(
          future: _ensureStatsFuture(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Container(
                height: 92,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  boxShadow: softCardShadow,
                ),
                child: const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.brandInk,
                  ),
                ),
              );
            }
            if (snapshot.hasError) {
              return Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  boxShadow: softCardShadow,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: AppColors.statusError,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Gagal memuat statistik.',
                        style: AppText.labelSm.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(_reloadStats),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              );
            }
            final data = (snapshot.data?['data'] as Map?) ?? const {};
            return _PortalStatsGrid(
              data: data,
              onTapMetric: (key) {
                if (key == 'articles') {
                  setState(() => _tabIndex = 0);
                } else if (key == 'categories') {
                  setState(() => _tabIndex = 1);
                } else if (key == 'comments') {
                  _pushAdminTool(
                    'Moderasi Komentar',
                    const ManagePage('moderation'),
                  );
                } else if (key == 'members') {
                  _pushAdminTool(
                    'Kelola Member',
                    const ManagePage('members'),
                  );
                }
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildArticlesPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: _busy ? null : () => _openArticleEditor(),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Tambah Berita'),
        ),
        const SizedBox(height: AppSpacing.md),
        FutureBuilder<List<Json>>(
          future: _articlesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const LoadingStateView();
            }
            if (snapshot.hasError) {
              return LoadError(
                snapshot.error!,
                () => setState(() => _articlesFuture = api.list('articles')),
              );
            }
            final rows = snapshot.data!;
            if (rows.isEmpty) {
              return const EmptyStateView(
                icon: Icons.newspaper_outlined,
                title: 'Belum ada berita',
                subtitle: 'Tekan tombol Tambah Berita untuk menerbitkan artikel pertama.',
              );
            }
            return Column(
              children: rows.map((row) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      boxShadow: softCardShadow,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BasicDetail(number(row['id'])),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: CategoryBadge(str(row['category'])),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  formatArticleDate(str(row['created_at'])),
                                  style: AppText.labelSm,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              str(row['title']),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.titleMd,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                _MiniActionPill(
                                  label: 'Edit',
                                  bg: AppColors.surfaceMuted,
                                  fg: AppColors.textPrimary,
                                  onTap: _busy
                                      ? null
                                      : () => _openArticleEditor(row),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                _MiniActionPill(
                                  label: 'Hapus',
                                  bg: AppColors.surfaceCard,
                                  fg: AppColors.statusError,
                                  border: AppColors.surfaceMuted,
                                  onTap: _busy
                                      ? null
                                      : () => _deleteArticle(row),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCategoriesPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: softCardShadow,
                ),
                child: TextField(
                  controller: _newCategoryCtrl,
                  maxLength: 60,
                  style: AppText.bodyMd,
                  onSubmitted: (_) {
                    if (!_busy) _addCategoryInline();
                  },
                  decoration: InputDecoration(
                    hintText: 'Nama kategori baru...',
                    counterText: '',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm + 2,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: const BorderSide(color: AppColors.brandInk),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              ),
              onPressed: _busy ? null : _addCategoryInline,
              child: const Text('Tambah'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        FutureBuilder<List<Json>>(
          future: _categoriesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const LoadingStateView();
            }
            if (snapshot.hasError) {
              return LoadError(
                snapshot.error!,
                () => setState(() => _categoriesFuture = api.list('categories')),
              );
            }
            final rows = snapshot.data!;
            if (rows.isEmpty) {
              return const EmptyStateView(
                icon: Icons.category_outlined,
                title: 'Belum ada kategori',
                subtitle: 'Tambahkan kategori berita baru melalui kolom di atas.',
              );
            }
            return Column(
              children: rows.map((row) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      boxShadow: softCardShadow,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            str(row['name']),
                            style: AppText.titleMd,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit kategori',
                          visualDensity: VisualDensity.compact,
                          onPressed: _busy ? null : () => _editCategory(row),
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _MiniActionPill(
                          label: 'Hapus',
                          bg: AppColors.surfaceMuted,
                          fg: AppColors.statusError,
                          onTap: _busy ? null : () => _deleteCategory(row),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _AdminLogoutPill extends StatelessWidget {
  final bool busy;
  final VoidCallback onTap;

  const _AdminLogoutPill({required this.busy, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(999),
        boxShadow: softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: busy ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              busy ? 'Keluar...' : 'Keluar',
              style: AppText.labelLg.copyWith(color: AppColors.brandInk),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickToolChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickToolChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accentSandSoft,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.onAccentSandSoft),
              const SizedBox(width: AppSpacing.xs + 2),
              Text(
                label,
                style: AppText.labelMd.copyWith(
                  color: AppColors.onAccentSandSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.brandInk : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            label,
            style: AppText.labelLg.copyWith(
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniActionPill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final Color? border;
  final VoidCallback? onTap;

  const _MiniActionPill({
    required this.label,
    required this.bg,
    required this.fg,
    this.border,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: border != null ? Border.all(color: border!) : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            alignment: Alignment.center,
            child: Text(label, style: AppText.labelLg.copyWith(color: fg)),
          ),
        ),
      ),
    );
  }
}

typedef _PortalStatSpec = ({String key, String label, IconData icon});

const List<_PortalStatSpec> _portalStatSpecs = [
  (key: 'articles', label: 'Berita', icon: Icons.newspaper_rounded),
  (key: 'categories', label: 'Kategori', icon: Icons.category_outlined),
  (key: 'members', label: 'Member', icon: Icons.people_outline_rounded),
  (key: 'comments', label: 'Komentar', icon: Icons.chat_bubble_outline_rounded),
  (key: 'reactions', label: 'Reaksi', icon: Icons.thumb_up_alt_outlined),
];

class _PortalStatsGrid extends StatelessWidget {
  final Map data;
  final ValueChanged<String>? onTapMetric;

  const _PortalStatsGrid({required this.data, this.onTapMetric});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 640
            ? 5
            : constraints.maxWidth >= 420
            ? 3
            : 2;
        const gap = AppSpacing.sm;
        final itemWidth = (constraints.maxWidth - gap * (cols - 1)) / cols;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: _portalStatSpecs.map((spec) {
            final onTap = onTapMetric == null
                ? null
                : () => onTapMetric!(spec.key);
            return SizedBox(
              width: itemWidth,
              child: Container(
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
                    onTap: spec.key == 'reactions' ? null : onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(spec.icon, size: 20, color: AppColors.accentSand),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            '${number(data[spec.key])}',
                            style: AppText.brandLg.copyWith(fontSize: 24),
                          ),
                          const SizedBox(height: 2),
                          Text(spec.label, style: AppText.labelSm),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

/// Ringkasan Portal Admin (endpoint GET stats).
class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  late Future<Json> future;

  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    future = api.request('GET', 'stats');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Json>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingStateView();
        }
        if (snapshot.hasError) {
          return LoadError(snapshot.error!, () => setState(reload));
        }
        final data = (snapshot.data?['data'] as Map?) ?? const {};

        return ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            ResponsiveContainer(
              maxWidth: 840,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: AppColors.brandInk,
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      boxShadow: softCardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AccentSandBadge(
                          'REDAKSI / CONTROL CENTER',
                          uppercase: true,
                          radius: AppRadii.sm,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Halo, ${api.user?['name']}',
                          style: AppText.headlineLg.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Kelola konten dan komunitas NewsHub.',
                          style: AppText.bodyMd.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Ringkasan portal',
                          style: AppText.headlineMd,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Muat ulang',
                        onPressed: () => setState(reload),
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.brandInk,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _PortalStatsGrid(data: data),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Halaman kelola (artikel, kategori, moderasi komentar, member) dalam gaya Warm Editorial.
class ManagePage extends StatefulWidget {
  final String type;
  const ManagePage(this.type, {super.key});

  @override
  State<ManagePage> createState() => _ManagePageState();
}

class _ManagePageState extends State<ManagePage> {
  late Future<List<Json>> future;
  bool busy = false;

  bool get news => widget.type == 'articles';
  bool get cats => widget.type == 'categories';
  bool get moderation => widget.type == 'moderation';

  String get label => news
      ? 'Berita'
      : cats
      ? 'Kategori'
      : moderation
      ? 'Komentar'
      : 'Member';

  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    future = api.list(widget.type);
  }

  Future<void> edit([Json? row]) async {
    if (news) {
      final changed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => ArticleEditor(row: row)),
      );
      if (changed == true && mounted) setState(reload);
      return;
    }
    if (!cats) return;
    final value = await showDialog<String>(
      context: context,
      builder: (_) => NameDialog(
        initial: str(row?['name']),
        title: row == null ? 'Kategori baru' : 'Edit kategori',
      ),
    );
    if (value == null || !mounted) return;
    setState(() => busy = true);
    try {
      await api.request(
        row == null ? 'POST' : 'PUT',
        'categories',
        id: row == null ? null : number(row['id']),
        body: {'name': value},
      );
      if (mounted) {
        notice(context, 'Kategori disimpan', isSuccess: true);
        setState(reload);
      }
    } catch (e) {
      if (mounted) notice(context, e, isError: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> remove(Json row) async {
    if (!await confirm(
          context,
          'Hapus $label?',
          'Data terkait dapat ikut terhapus. Lanjutkan?',
        ) ||
        !mounted) {
      return;
    }
    setState(() => busy = true);
    try {
      await api.request(
        'DELETE',
        moderation ? 'comments' : widget.type,
        id: number(row['id']),
      );
      if (mounted) {
        notice(context, 'Data dihapus', isSuccess: true);
        setState(reload);
      }
    } catch (e) {
      if (mounted) notice(context, e, isError: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveContainer(
      maxWidth: 840,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Text('Kelola $label', style: AppText.headlineLg),
                ),
                if (news || cats)
                  FilledButton.icon(
                    onPressed: busy ? null : () => edit(),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Tambah'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Json>>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LoadingStateView();
                }
                if (snapshot.hasError) {
                  return LoadError(snapshot.error!, () => setState(reload));
                }
                final items = snapshot.data!;
                if (items.isEmpty) {
                  return Center(
                    child: EmptyStateView(
                      icon: moderation
                          ? Icons.chat_bubble_outline_rounded
                          : Icons.people_outline_rounded,
                      title: 'Belum ada $label',
                      subtitle: 'Daftar $label saat ini masih kosong.',
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, i) {
                    final row = items[i];
                    return Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        boxShadow: softCardShadow,
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.xs,
                        ),
                        onTap: news
                            ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      BasicDetail(number(row['id'])),
                                ),
                              )
                            : null,
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AppColors.accentSandSoft,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            news
                                ? Icons.article_outlined
                                : cats
                                ? Icons.category_outlined
                                : moderation
                                ? Icons.chat_outlined
                                : Icons.person_outline,
                            color: AppColors.onAccentSandSoft,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          str(news ? row['title'] : row['name']),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.titleMd,
                        ),
                        subtitle: Text(
                          str(
                            news
                                ? row['category']
                                : moderation
                                ? '${row['title']}\n${row['comment']}'
                                : row['email'],
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.labelSm,
                        ),
                        trailing: IconButton(
                          tooltip: 'Hapus',
                          onPressed: busy ? null : () => remove(row),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.statusError,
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
    );
  }
}

class NameDialog extends StatefulWidget {
  final String initial;
  final String title;
  const NameDialog({super.key, required this.initial, required this.title});

  @override
  State<NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<NameDialog> {
  late final ctrl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: ctrl,
        maxLength: 60,
        decoration: const InputDecoration(labelText: 'Nama kategori'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, ctrl.text),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

/// Form Tambah / Edit Berita sesuai tambah_edit_berita_newshub/code.html.
class ArticleEditor extends StatefulWidget {
  final Json? row;
  const ArticleEditor({super.key, this.row});

  @override
  State<ArticleEditor> createState() => _ArticleEditorState();
}

class _ArticleEditorState extends State<ArticleEditor> {
  final form = GlobalKey<FormState>();
  late final title = TextEditingController(text: str(widget.row?['title']));
  late final content = TextEditingController(
    text: str(widget.row?['content']),
  );
  late final image = TextEditingController(
    text: str(widget.row?['image_url']),
  );
  late Future<List<Json>> cats;
  int? category;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    category = widget.row == null ? null : number(widget.row!['category_id']);
    cats = api.list('categories');
  }

  @override
  void dispose() {
    title.dispose();
    content.dispose();
    image.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      await api.request(
        widget.row == null ? 'POST' : 'PUT',
        'articles',
        id: widget.row == null ? null : number(widget.row!['id']),
        body: {
          'title': title.text,
          'content': content.text,
          'image_url': image.text,
          'category_id': category,
        },
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) notice(context, e, isError: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  InputDecoration _editorFieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.surfaceCard,
      contentPadding: const EdgeInsets.all(AppSpacing.lg),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        borderSide: const BorderSide(color: AppColors.brandInk),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        borderSide: const BorderSide(color: AppColors.statusError),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        borderSide: const BorderSide(color: AppColors.statusError),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = ResponsiveContainer.horizontalMargin(context);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: FutureBuilder<List<Json>>(
          future: cats,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const LoadingStateView();
            }
            if (snapshot.hasError) {
              return LoadError(
                snapshot.error!,
                () => setState(() => cats = api.list('categories')),
              );
            }
            final rows = snapshot.data!;
            final selected = rows.any((r) => number(r['id']) == category)
                ? category
                : null;

            return Form(
              key: form,
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  horizontal,
                  AppSpacing.lg,
                  horizontal,
                  AppSpacing.xxl,
                ),
                children: [
                  ResponsiveContainer(
                    maxWidth: 720,
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceCard,
                                shape: BoxShape.circle,
                                boxShadow: softCardShadow,
                              ),
                              child: IconButton(
                                tooltip: 'Kembali',
                                onPressed: busy
                                    ? null
                                    : () => Navigator.pop(context, false),
                                padding: EdgeInsets.zero,
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  size: 20,
                                  color: AppColors.brandInk,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Text(
                              widget.row == null
                                  ? 'Tambah Berita'
                                  : 'Edit Berita',
                              style: AppText.headlineMd.copyWith(
                                color: AppColors.brandInk,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        const Text('Judul Berita', style: AppText.labelLg),
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                            boxShadow: softCardShadow,
                          ),
                          child: TextFormField(
                            controller: title,
                            maxLength: 180,
                            style: AppText.bodyMd,
                            decoration: _editorFieldDecoration(
                              'Masukkan judul berita...',
                            ),
                            validator: (v) => (v ?? '').trim().length < 5
                                ? 'Minimal 5 karakter'
                                : null,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const Text('Pilih Kategori', style: AppText.labelLg),
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                            boxShadow: softCardShadow,
                          ),
                          child: DropdownButtonFormField<int>(
                            initialValue: selected,
                            style: AppText.bodyMd,
                            decoration: _editorFieldDecoration(
                              'Pilih kategori berita',
                            ),
                            items: rows
                                .map(
                                  (r) => DropdownMenuItem(
                                    value: number(r['id']),
                                    child: Text(str(r['name'])),
                                  ),
                                )
                                .toList(),
                            onChanged: busy
                                ? null
                                : (v) => setState(() => category = v),
                            validator: (v) =>
                                v == null ? 'Pilih kategori' : null,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const Text(
                          'URL Gambar (opsional)',
                          style: AppText.labelLg,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                            boxShadow: softCardShadow,
                          ),
                          child: TextFormField(
                            controller: image,
                            keyboardType: TextInputType.url,
                            style: AppText.bodyMd,
                            decoration: _editorFieldDecoration(
                              'https://contoh.com/gambar-berita.jpg',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        if (image.text.trim().isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          NewsImage(
                            image.text,
                            height: 150,
                            radius: AppRadii.lg,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        const Text('Isi Berita', style: AppText.labelLg),
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                            boxShadow: softCardShadow,
                          ),
                          child: TextFormField(
                            controller: content,
                            minLines: 6,
                            maxLines: 15,
                            maxLength: 20000,
                            style: AppText.bodyMd,
                            decoration: _editorFieldDecoration(
                              'Tulis isi artikel berita secara lengkap...',
                            ),
                            validator: (v) => (v ?? '').trim().length < 20
                                ? 'Minimal 20 karakter'
                                : null,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        FilledButton(
                          onPressed: busy ? null : save,
                          child: Text(
                            busy ? 'Menyimpan...' : 'Simpan Berita',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
