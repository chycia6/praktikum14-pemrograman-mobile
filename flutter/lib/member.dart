import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'api.dart';
import 'auth.dart';
import 'reader.dart';
import 'ui.dart';

class InteractiveDetail extends StatefulWidget {
  final int id;
  final Future<bool> Function() login;

  const InteractiveDetail(this.id, {super.key, required this.login});

  @override
  State<InteractiveDetail> createState() => _InteractiveDetailState();
}

class _InteractiveDetailState extends State<InteractiveDetail> {
  final comment = TextEditingController();
  late Future<List<dynamic>> future;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  void reload() {
    future = Future.wait([
      api.detail(widget.id),
      api.list('comments', id: widget.id),
    ]);
  }

  Future<void> action(
    String method,
    String endpoint, {
    int? id,
    Json? body,
    String? successMessage,
  }) async {
    if (!api.member) {
      if (api.admin) {
        notice(context, 'Interaksi hanya tersedia untuk member.');
        return;
      }
      final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: const Text('Gabung dengan NewsHub.'),
          content: const Text(
            'Masuk atau daftar sebagai pembaca untuk berinteraksi dengan berita.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Nanti'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Masuk / Daftar'),
            ),
          ],
        ),
      );
      if (ok == true && mounted) {
        await widget.login();
        if (mounted) setState(reload);
      }
      return;
    }
    if (!mounted) return;
    setState(() => busy = true);
    try {
      await api.request(method, endpoint, id: id ?? widget.id, body: body);
      if (mounted) {
        if (endpoint == 'comments' && method == 'POST') comment.clear();
        if (successMessage != null) {
          notice(context, successMessage, isSuccess: true);
        }
        setState(reload);
      }
    } catch (e) {
      if (mounted) notice(context, e, isError: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _replyComment(Json target, {bool isReply = false}) async {
    final targetName = str(target['name']);
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Balas $targetName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.bgPrimary,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Text(
                str(target['comment']),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelSm,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: ctrl,
              autofocus: true,
              maxLength: 900,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Tulis balasan untuk $targetName...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, ctrl.text.trim()),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (text == null || text.isEmpty || !mounted) return;
    final replyText = isReply ? '@$targetName: $text' : text;
    await action(
      'POST',
      'comments',
      body: {
        'comment': replyText,
        'parent_id': number(target['id']),
      },
      successMessage: 'Balasan terkirim.',
    );
  }

  VoidCallback? _likeAction(Json m) => busy
      ? null
      : () => action(
          'PUT',
          'comment_likes',
          id: number(m['id']),
          body: {'liked': m['liked'] != true},
        );

  Widget? _deleteButton(Json m) {
    if (!api.member || number(m['user_id']) != number(api.user?['id'])) {
      return null;
    }
    return IconButton(
      tooltip: 'Hapus komentar',
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      icon: const Icon(
        Icons.delete_outline_rounded,
        size: 18,
        color: AppColors.statusError,
      ),
      onPressed: busy
          ? null
          : () async {
              if (await confirm(
                    context,
                    'Hapus komentar?',
                    'Komentar Anda akan dihapus.',
                  ) &&
                  mounted) {
                await action(
                  'DELETE',
                  'comments',
                  id: number(m['id']),
                  successMessage: 'Komentar dihapus.',
                );
              }
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: FutureBuilder<List<dynamic>>(
        future: future,
        builder: (context, snapshot) {
          if (!snapshot.hasData &&
              snapshot.connectionState != ConnectionState.done) {
            return const LoadingStateView();
          }
          if (!snapshot.hasData && snapshot.hasError) {
            return LoadError(snapshot.error!, () => setState(reload));
          }

          final a = snapshot.data![0] as Json;
          final comments = snapshot.data![1] as List<Json>;
          final parentComments = comments
              .where((m) => m['parent_id'] == null)
              .toList();
          final reaction = str(a['my_reaction']);
          final saved = a['bookmarked'] == true;

          return ArticleDetailShell(
            article: a,
            extraSections: [
              const SizedBox(height: AppSpacing.sm),
              // Pill Action Bar: Like, Dislike, Simpan
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _DetailPillButton(
                    active: reaction == 'like',
                    icon: reaction == 'like'
                        ? Icons.thumb_up
                        : Icons.thumb_up_alt_outlined,
                    label: 'Like (${a['likes']})',
                    onTap: busy
                        ? null
                        : () => action(
                            'PUT',
                            'reactions',
                            body: {
                              'reaction_type': reaction == 'like'
                                  ? 'none'
                                  : 'like',
                            },
                          ),
                  ),
                  _DetailPillButton(
                    active: reaction == 'dislike',
                    icon: reaction == 'dislike'
                        ? Icons.thumb_down
                        : Icons.thumb_down_alt_outlined,
                    label: 'Dislike (${a['dislikes']})',
                    onTap: busy
                        ? null
                        : () => action(
                            'PUT',
                            'reactions',
                            body: {
                              'reaction_type': reaction == 'dislike'
                                  ? 'none'
                                  : 'dislike',
                            },
                          ),
                  ),
                  _DetailPillButton(
                    active: saved,
                    icon: saved ? Icons.bookmark : Icons.bookmark_border,
                    label: saved ? 'Tersimpan' : 'Simpan',
                    onTap: busy
                        ? null
                        : () => action(
                            saved ? 'DELETE' : 'PUT',
                            'bookmarks',
                            successMessage: saved
                                ? 'Dihapus dari daftar tersimpan.'
                                : 'Berita disimpan ke Reading List.',
                          ),
                  ),
                  _DetailPillButton(
                    active: false,
                    icon: Icons.copy_rounded,
                    label: 'Salin',
                    onTap: () async {
                      await Clipboard.setData(
                        ClipboardData(text: '${a['title']}\n\n${a['content']}'),
                      );
                      if (context.mounted) {
                        notice(
                          context,
                          'Berita berhasil disalin.',
                          isSuccess: true,
                        );
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              // Diskusi Section
              Text('Diskusi (${comments.length})', style: AppText.headlineMd),
              const SizedBox(height: AppSpacing.md),
              if (api.member)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    boxShadow: softCardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Anggota (Member)', style: AppText.labelSm),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: comment,
                        maxLength: 1000,
                        minLines: 2,
                        maxLines: 4,
                        style: AppText.bodyMd,
                        decoration: InputDecoration(
                          hintText: 'Tulis komentar Anda...',
                          filled: true,
                          fillColor: AppColors.bgPrimary,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.base),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.base),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.base),
                            borderSide: const BorderSide(
                              color: AppColors.brandInk,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xl,
                            ),
                          ),
                          onPressed: busy
                              ? null
                              : () {
                                  if (comment.text.trim().isEmpty) {
                                    notice(
                                      context,
                                      'Komentar tidak boleh kosong',
                                      isError: true,
                                    );
                                    return;
                                  }
                                  action(
                                    'POST',
                                    'comments',
                                    body: {'comment': comment.text},
                                    successMessage: 'Komentar terkirim.',
                                  );
                                },
                          child: const Text('Kirim'),
                        ),
                      ),
                    ],
                  ),
                )
              else if (!api.admin)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    boxShadow: softCardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Tamu (Guest)', style: AppText.labelSm),
                      const SizedBox(height: AppSpacing.sm),
                      FilledButton(
                        onPressed: busy
                            ? null
                            : () => action('POST', 'comments'),
                        child: const Text('Masuk untuk berkomentar'),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              if (comments.isEmpty)
                const EmptyStateView(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Belum ada komentar',
                  subtitle:
                      'Jadilah yang pertama berbagi pandangan di diskusi ini.',
                )
              else
                ...parentComments.expand((m) {
                  final replies = comments
                      .where((r) => number(r['parent_id']) == number(m['id']))
                      .toList()
                      .reversed;

                  return [
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: CommentCard(
                        comment: m,
                        onLike: _likeAction(m),
                        onReply: api.member && !busy
                            ? () => _replyComment(m)
                            : null,
                        trailing: _deleteButton(m),
                      ),
                    ),
                    if (replies.isNotEmpty)
                      Container(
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
                          children: replies
                              .map(
                                (r) => Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: CommentCard(
                                    comment: r,
                                    onLike: _likeAction(r),
                                    onReply: api.member && !busy
                                        ? () => _replyComment(r, isReply: true)
                                        : null,
                                    trailing: _deleteButton(r),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                  ];
                }),
            ],
          );
        },
      ),
    );
  }
}

class _DetailPillButton extends StatelessWidget {
  final bool active;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _DetailPillButton({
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

/// Halaman Akun Member sesuai akun_member_newshub/code.html (Profil + Berita Tersimpan + Keluar).
class MemberAccountPage extends StatefulWidget {
  final OpenArticle openArticle;
  final VoidCallback changed;

  const MemberAccountPage({
    super.key,
    required this.openArticle,
    required this.changed,
  });

  @override
  State<MemberAccountPage> createState() => _MemberAccountPageState();
}

class _MemberAccountPageState extends State<MemberAccountPage> {
  late Future<List<Json>> bookmarksFuture;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    bookmarksFuture = api.list('bookmarks');
  }

  Future<void> refresh() async {
    setState(reload);
    try {
      await bookmarksFuture;
    } catch (_) {}
  }

  Future<void> _logout() async {
    setState(() => busy = true);
    try {
      await api.logout();
    } catch (e) {
      if (mounted) notice(context, e, isError: true);
    } finally {
      if (mounted) {
        setState(() => busy = false);
        widget.changed();
      }
    }
  }

  Future<void> _removeBookmark(Json article) async {
    setState(() => busy = true);
    try {
      await api.request('DELETE', 'bookmarks', id: number(article['id']));
      if (mounted) {
        notice(context, 'Dihapus dari berita tersimpan.');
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
    final horizontal = ResponsiveContainer.horizontalMargin(context);
    final name = str(api.user?['name']);
    final email = str(api.user?['email']);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Akun Saya', style: AppText.headlineLg),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _LogoutPillButton(busy: busy, onTap: _logout),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      boxShadow: softCardShadow,
                    ),
                    child: Column(
                      children: [
                        InitialsAvatar(
                          name: name,
                          size: 64,
                          textStyle: AppText.headlineMd,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                style: AppText.headlineMd,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            IconButton(
                              tooltip: 'Edit nama',
                              visualDensity: VisualDensity.compact,
                              onPressed: busy
                                  ? null
                                  : () async {
                                      final updated = await editProfileName(
                                        context,
                                      );
                                      if (updated && mounted) setState(() {});
                                    },
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        Text(email, style: AppText.labelSm),
                        const SizedBox(height: AppSpacing.md),
                        const AccentSandBadge('Member'),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FutureBuilder<List<Json>>(
                    future: bookmarksFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const LoadingStateView();
                      }
                      if (snapshot.hasError) {
                        return LoadError(
                          snapshot.error!,
                          () => setState(reload),
                        );
                      }
                      final savedItems = snapshot.data!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Berita Tersimpan',
                                  style: AppText.headlineMd,
                                ),
                              ),
                              Text(
                                '${savedItems.length} artikel',
                                style: AppText.labelSm,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          if (savedItems.isEmpty)
                            const EmptyStateView(
                              icon: Icons.bookmark_border_rounded,
                              title: 'Belum ada berita tersimpan',
                              subtitle:
                                  'Simpan artikel pilihan Anda dari halaman detail berita untuk dibaca kembali nanti.',
                            )
                          else
                            ...savedItems.map(
                              (a) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: NewsCard(
                                  a,
                                  () async {
                                    await widget.openArticle(
                                      context,
                                      number(a['id']),
                                    );
                                    if (mounted) setState(reload);
                                  },
                                  badgeTrailing: IconButton(
                                    tooltip: 'Hapus dari daftar tersimpan',
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                    onPressed: busy
                                        ? null
                                        : () => _removeBookmark(a),
                                    icon: const Icon(
                                      Icons.bookmark_rounded,
                                      size: 20,
                                      color: AppColors.brandInk,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoutPillButton extends StatelessWidget {
  final bool busy;
  final VoidCallback onTap;

  const _LogoutPillButton({required this.busy, required this.onTap});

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
