import 'package:flutter/material.dart';
import 'api.dart';
import 'ui.dart';

/// Dialog ubah nama pengguna yang memakai endpoint PUT profile.
Future<bool> editProfileName(BuildContext context) async {
  final ctrl = TextEditingController(text: str(api.user?['name']));
  final value = await showDialog<String>(
    context: context,
    builder: (d) => AlertDialog(
      title: const Text('Edit nama'),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        maxLength: 100,
        decoration: const InputDecoration(hintText: 'Masukkan nama lengkap'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(d),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(d, ctrl.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  ctrl.dispose();
  if (value == null || value.isEmpty || !context.mounted) return false;
  try {
    final r = await api.request('PUT', 'profile', body: {'name': value});
    api.user = Map<String, dynamic>.from(r['data'] as Map);
    if (context.mounted) {
      notice(context, 'Profil diperbarui.', isSuccess: true);
    }
    return true;
  } catch (e) {
    if (context.mounted) notice(context, e, isError: true);
    return false;
  }
}

/// Halaman Masuk / Daftar sesuai masuk_newshub/code.html dan daftar_newshub/code.html.
class AuthPage extends StatefulWidget {
  final bool initialRegister;

  const AuthPage({super.key, this.initialRegister = false});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  final repass = TextEditingController();
  late bool register;
  bool busy = false;
  bool hidden = true;
  bool hiddenRepass = true;

  @override
  void initState() {
    super.initState();
    register = widget.initialRegister;
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    pass.dispose();
    repass.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      if (register) {
        await api.register(name.text.trim(), email.text.trim(), pass.text);
        if (!mounted) return;
        setState(() {
          register = false;
          pass.clear();
          repass.clear();
        });
        notice(
          context,
          'Akun berhasil dibuat. Silakan masuk.',
          isSuccess: true,
        );
      } else {
        await api.login(email.text.trim(), pass.text);
        if (!mounted) return;
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) notice(context, e, isError: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  InputDecoration _softFieldDecoration({
    required String hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.surfaceCard,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md + 2,
      ),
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
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            horizontal,
            AppSpacing.lg,
            horizontal,
            AppSpacing.xxl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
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
                        const Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: NewsHubLogo(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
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
                          Text(
                            register
                                ? 'Buat akun baru'
                                : 'Selamat datang di NewsHub.',
                            style: AppText.headlineLg.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            register
                                ? 'Daftar sebagai pembaca untuk berkomentar dan menyimpan berita.'
                                : 'Masuk untuk berinteraksi, berdiskusi, dan menyimpan berita favorit Anda.',
                            style: AppText.bodyMd.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (register) ...[
                      const Text('Nama lengkap', style: AppText.labelLg),
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          boxShadow: softCardShadow,
                        ),
                        child: TextFormField(
                          controller: name,
                          textInputAction: TextInputAction.next,
                          style: AppText.bodyMd,
                          decoration: _softFieldDecoration(
                            hint: 'Masukkan nama lengkap',
                          ),
                          validator: (s) => (s ?? '').trim().length < 2
                              ? 'Masukkan nama lengkap (min. 2 karakter)'
                              : null,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    const Text('Email', style: AppText.labelLg),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        boxShadow: softCardShadow,
                      ),
                      child: TextFormField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: AppText.bodyMd,
                        decoration: _softFieldDecoration(
                          hint: 'nama@email.com',
                        ),
                        validator: (s) => !(s ?? '').contains('@')
                            ? 'Masukkan email valid'
                            : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Text('Password', style: AppText.labelLg),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        boxShadow: softCardShadow,
                      ),
                      child: TextFormField(
                        controller: pass,
                        obscureText: hidden,
                        textInputAction: TextInputAction.next,
                        style: AppText.bodyMd,
                        decoration: _softFieldDecoration(
                          hint: register
                              ? 'Buat password (min. 8 karakter)'
                              : 'Masukkan password',
                          suffixIcon: IconButton(
                            tooltip: hidden
                                ? 'Tampilkan password'
                                : 'Sembunyikan password',
                            onPressed: () => setState(() => hidden = !hidden),
                            icon: Icon(
                              hidden
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        validator: (s) =>
                            (s ?? '').length < 8 ? 'Minimal 8 karakter' : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Text('Konfirmasi repassword', style: AppText.labelLg),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        boxShadow: softCardShadow,
                      ),
                      child: TextFormField(
                        controller: repass,
                        obscureText: hiddenRepass,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) {
                          if (!busy) submit();
                        },
                        style: AppText.bodyMd,
                        decoration: _softFieldDecoration(
                          hint: 'Ulangi password',
                          suffixIcon: IconButton(
                            tooltip: hiddenRepass
                                ? 'Tampilkan konfirmasi repassword'
                                : 'Sembunyikan konfirmasi repassword',
                            onPressed: () =>
                                setState(() => hiddenRepass = !hiddenRepass),
                            icon: Icon(
                              hiddenRepass
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        validator: (s) {
                          if ((s ?? '').isEmpty) {
                            return 'Ulangi password Anda';
                          }
                          if (s != pass.text) {
                            return 'Konfirmasi repassword tidak cocok';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton(
                      onPressed: busy ? null : submit,
                      child: busy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(register ? 'Daftar sekarang' : 'Masuk'),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          register
                              ? 'Sudah punya akun?'
                              : 'Belum punya akun?',
                          style: AppText.bodyMd.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        TextButton(
                          onPressed: busy
                              ? null
                              : () => setState(() {
                                  register = !register;
                                  repass.clear();
                                  form.currentState?.reset();
                                }),
                          child: Text(
                            register ? 'Masuk' : 'Daftar',
                            style: AppText.labelLg.copyWith(
                              color: AppColors.brandInk,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Halaman tab Masuk untuk Guest sesuai masuk_akun_newshub/code.html dan PRD.md 4.2.
class GuestAccountPage extends StatelessWidget {
  final Future<bool> Function({bool initialRegister}) onAuthenticate;

  const GuestAccountPage({super.key, required this.onAuthenticate});

  @override
  Widget build(BuildContext context) {
    final horizontal = ResponsiveContainer.horizontalMargin(context);

    return SafeArea(
      bottom: false,
      child: ListView(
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
                    const NewsHubLogo(),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        formatTodayCompact(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: AppText.labelSm,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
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
                        'PENGUNJUNG',
                        uppercase: true,
                        radius: AppRadii.sm,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Selamat Datang di NewsHub.',
                        style: AppText.headlineLg.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Anda sedang membaca sebagai pengunjung (Guest). Masuk untuk menyimpan berita favorit dan ikut berdiskusi.',
                        style: AppText.bodyMd.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: () => onAuthenticate(initialRegister: false),
                  child: const Text('Masuk'),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  onPressed: () => onAuthenticate(initialRegister: true),
                  child: const Text('Buat Akun Baru'),
                ),
                const SizedBox(height: AppSpacing.xl),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(color: AppColors.surfaceMuted),
                    boxShadow: softCardShadow,
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Keuntungan Akun Member', style: AppText.headlineMd),
                      SizedBox(height: AppSpacing.md),
                      _BenefitItem(
                        icon: Icons.bookmark_rounded,
                        title: 'Simpan Berita (Reading List)',
                        subtitle:
                            'Kumpulkan artikel pilihan untuk dibaca kembali kapan saja.',
                      ),
                      Divider(height: AppSpacing.xl),
                      _BenefitItem(
                        icon: Icons.thumb_up_rounded,
                        title: 'Beri Reaksi Suka & Tidak Suka',
                        subtitle:
                            'Sampaikan apresiasi atau masukan langsung pada setiap artikel.',
                      ),
                      Divider(height: AppSpacing.xl),
                      _BenefitItem(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'Ikut Berdiskusi',
                        subtitle:
                            'Tulis komentar dan bertukar pandangan dengan pembaca lainnya.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _BenefitItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: AppColors.brandInk),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.labelLg),
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle,
                style: AppText.bodyMd.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProfilePage extends StatefulWidget {
  final VoidCallback changed;
  const ProfilePage({super.key, required this.changed});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool busy = false;

  Future<void> logout() async {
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

  @override
  Widget build(BuildContext context) {
    final name = str(api.user?['name']);
    return ResponsiveContainer(
      maxWidth: 720,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xxl),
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
                Text(name, style: AppText.headlineLg),
                const SizedBox(height: AppSpacing.xs),
                Text(str(api.user?['email']), style: AppText.labelSm),
                const SizedBox(height: AppSpacing.md),
                AccentSandBadge(api.role.toUpperCase()),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: busy
                ? null
                : () async {
                    final ok = await editProfileName(context);
                    if (ok && mounted) setState(() {});
                  },
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit nama'),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: busy ? null : logout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
