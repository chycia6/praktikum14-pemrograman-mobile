import 'package:flutter/material.dart';
import 'api.dart';

/// Palet warna resmi NewsHub. Warm Editorial (Soft Sand) sesuai DESIGN.md.
abstract final class AppColors {
  static const bgPrimary = Color(0xFFFAF8F5);
  static const surfaceCard = Color(0xFFFFFFFF);
  static const brandInk = Color(0xFF16222F);
  static const textPrimary = Color(0xFF1E2630);
  static const textSecondary = Color(0xFF666D75);
  static const accentSand = Color(0xFF9E8D76);
  static const accentSandSoft = Color(0xFFEBE5DA);
  static const onAccentSandSoft = Color(0xFF3D3830);
  static const surfaceMuted = Color(0xFFEFECE6);
  static const statusError = Color(0xFFB9382C);
  static const statusSuccess = Color(0xFF2E6F40);
  static const cardShadow = Color(0x0D16222F);
}

/// Token radius sudut sesuai DESIGN.md.
abstract final class AppRadii {
  static const double sm = 12;
  static const double base = 14;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double sheet = 28;
  static const double pill = 20;
}

/// Token spasi kelipatan 4px sesuai DESIGN.md.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

/// Skala tipografi Warm Editorial (Plus Jakarta Sans untuk brand/heading, Inter untuk body/label).
abstract final class AppText {
  static const List<String> _headingFallback = ['Inter', 'Roboto', 'sans-serif'];
  static const List<String> _bodyFallback = ['Plus Jakarta Sans', 'Roboto', 'sans-serif'];

  static const brandLg = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontFamilyFallback: _headingFallback,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 30 / 24,
    letterSpacing: -0.5,
    color: AppColors.brandInk,
  );

  static const headlineLg = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontFamilyFallback: _headingFallback,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 28.6 / 22,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );

  static const headlineMd = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontFamilyFallback: _headingFallback,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 24 / 18,
    letterSpacing: -0.2,
    color: AppColors.textPrimary,
  );

  static const titleMd = TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontFamilyFallback: _headingFallback,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 22 / 16,
    letterSpacing: -0.1,
    color: AppColors.textPrimary,
  );

  static const bodyLg = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: _bodyFallback,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.65,
    color: AppColors.textPrimary,
  );

  static const bodyMd = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: _bodyFallback,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 24 / 15,
    color: AppColors.textPrimary,
  );

  static const labelLg = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: _bodyFallback,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
    color: AppColors.textPrimary,
  );

  static const labelMd = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: _bodyFallback,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 16 / 12,
    letterSpacing: 0.3,
    color: AppColors.onAccentSandSoft,
  );

  static const labelSm = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: _bodyFallback,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    color: AppColors.textSecondary,
  );
}

final List<BoxShadow> softCardShadow = [
  const BoxShadow(
    color: AppColors.cardShadow,
    blurRadius: 12,
    offset: Offset(0, 3),
  ),
];

final ThemeData newsTheme = ThemeData(
  useMaterial3: true,
  fontFamily: 'Inter',
  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.brandInk,
    onPrimary: Colors.white,
    secondary: AppColors.accentSand,
    onSecondary: Colors.white,
    surface: AppColors.surfaceCard,
    onSurface: AppColors.textPrimary,
    error: AppColors.statusError,
    onError: Colors.white,
  ),
  scaffoldBackgroundColor: AppColors.bgPrimary,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.bgPrimary,
    foregroundColor: AppColors.brandInk,
    elevation: 0,
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
  ),
  cardTheme: CardThemeData(
    color: AppColors.surfaceCard,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.lg),
    ),
  ),
  dividerTheme: const DividerThemeData(
    color: AppColors.surfaceMuted,
    thickness: 1,
    space: 1,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surfaceCard,
    hintStyle: AppText.bodyMd.copyWith(color: AppColors.textSecondary),
    labelStyle: AppText.labelLg.copyWith(color: AppColors.textSecondary),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      borderSide: const BorderSide(color: AppColors.surfaceMuted),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      borderSide: const BorderSide(color: AppColors.surfaceMuted),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      borderSide: const BorderSide(color: AppColors.brandInk, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      borderSide: const BorderSide(color: AppColors.statusError),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      borderSide: const BorderSide(color: AppColors.statusError, width: 1.5),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.brandInk,
      foregroundColor: Colors.white,
      minimumSize: const Size(0, 48),
      textStyle: AppText.labelLg,
      shape: const StadiumBorder(),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.brandInk,
      backgroundColor: AppColors.surfaceCard,
      side: const BorderSide(color: AppColors.surfaceMuted),
      minimumSize: const Size(0, 48),
      textStyle: AppText.labelLg,
      shape: const StadiumBorder(),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.brandInk,
      textStyle: AppText.labelLg,
    ),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: AppColors.surfaceCard,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.xl),
    ),
    titleTextStyle: AppText.headlineMd,
    contentTextStyle: AppText.bodyMd,
  ),
);

/// Menghitung perkiraan menit baca di sisi Flutter tanpa membebani database.
int estimateReadMinutes(String content) {
  final words = content
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .length;
  final mins = (words / 180).ceil();
  return mins < 1 ? 1 : mins;
}

const _indonesianDays = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const _indonesianShortDays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

const _indonesianMonths = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const _indonesianShortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String formatTodayFull() {
  final now = DateTime.now();
  return '${_indonesianDays[now.weekday - 1]}, ${now.day} ${_indonesianMonths[now.month - 1]} ${now.year}';
}

String formatTodayCompact() {
  final now = DateTime.now();
  return '${_indonesianShortDays[now.weekday - 1]}, ${now.day} ${_indonesianShortMonths[now.month - 1]} ${now.year}';
}

String formatArticleDate(String raw) {
  final parsed = DateTime.tryParse(raw.trim().replaceFirst(' ', 'T'));
  if (parsed == null) {
    return raw.split(' ').first;
  }
  return '${parsed.day} ${_indonesianShortMonths[parsed.month - 1]} ${parsed.year}';
}

String initialsOf(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'NH';
  if (parts.length == 1) {
    return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
}

void notice(
  BuildContext context,
  Object message, {
  bool isError = false,
  bool isSuccess = false,
}) {
  final clean = '$message'.replaceFirst('Exception: ', '');
  final bg = isError
      ? AppColors.statusError
      : isSuccess
      ? AppColors.statusSuccess
      : AppColors.brandInk;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(clean, style: AppText.labelLg.copyWith(color: Colors.white)),
      backgroundColor: bg,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
    ),
  );
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String text, {
  String confirmLabel = 'Hapus',
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(d, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: AppColors.statusError)
              : null,
          onPressed: () => Navigator.pop(d, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Pembungkus responsif untuk menjaga lebar konten nyaman di Android dan Web (840px / 720px).
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 840,
    this.padding,
  });

  static double horizontalMargin(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 768 ? AppSpacing.xxl : AppSpacing.lg;

  @override
  Widget build(BuildContext context) {
    final effectivePadding =
        padding ??
        EdgeInsets.symmetric(horizontal: horizontalMargin(context));
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: effectivePadding, child: child),
      ),
    );
  }
}

/// Logo teks NewsHub. dengan ikon koran sesuai Stitch header.
class NewsHubLogo extends StatelessWidget {
  const NewsHubLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.newspaper_outlined,
          size: 22,
          color: AppColors.brandInk,
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            'NewsHub.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.brandLg,
          ),
        ),
      ],
    );
  }
}

/// Badge kategori lembut (accentSandSoft #EBE5DA, teks #3D3830).
class CategoryBadge extends StatelessWidget {
  final String label;
  final bool invertedOnImage;

  const CategoryBadge(
    this.label, {
    super.key,
    this.invertedOnImage = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: invertedOnImage
            ? AppColors.surfaceCard
            : AppColors.accentSandSoft,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        label,
        style: AppText.labelMd.copyWith(
          color: invertedOnImage
              ? AppColors.textPrimary
              : AppColors.onAccentSandSoft,
        ),
      ),
    );
  }
}

/// Badge sorotan atau peran pengguna (accentSand #9E8D76, teks putih sesuai DESIGN.md).
class AccentSandBadge extends StatelessWidget {
  final String label;
  final bool uppercase;
  final double radius;

  const AccentSandBadge(
    this.label, {
    super.key,
    this.uppercase = false,
    this.radius = AppRadii.pill,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.accentSand,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(
        uppercase ? label.toUpperCase() : label,
        style: AppText.labelMd.copyWith(color: Colors.white),
      ),
    );
  }
}

/// Avatar inisial bulat dengan warna brandInk.
class InitialsAvatar extends StatelessWidget {
  final String name;
  final double size;
  final TextStyle? textStyle;

  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 36,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.brandInk,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initialsOf(name),
        style: (textStyle ?? AppText.labelMd).copyWith(color: Colors.white),
      ),
    );
  }
}

/// Gambar berita dengan placeholder hangat (surfaceMuted) dan sudut membulat.
class NewsImage extends StatelessWidget {
  final String url;
  final double height;
  final double? width;
  final double radius;

  const NewsImage(
    this.url, {
    super.key,
    this.height = 180,
    this.width = double.infinity,
    this.radius = AppRadii.md,
  });

  @override
  Widget build(BuildContext context) {
    Widget placeholder() => Container(
      height: height,
      width: width,
      color: AppColors.surfaceMuted,
      child: const Center(
        child: Icon(
          Icons.newspaper_rounded,
          color: AppColors.accentSand,
          size: 36,
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url.trim().isEmpty
          ? placeholder()
          : Image.network(
              url,
              height: height,
              width: width,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder(),
            ),
    );
  }
}

/// Deretan chip kategori horizontal yang dapat digeser tanpa terpotong di ujung kanan.
class CategoryChipBar extends StatelessWidget {
  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  const CategoryChipBar({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(right: AppSpacing.xl),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final label = categories[index];
          final active = label == selected;
          return Material(
            color: active ? AppColors.brandInk : AppColors.accentSandSoft,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              onTap: () => onSelected(label),
              child: Container(
                constraints: const BoxConstraints(minHeight: 36),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xs,
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: AppText.labelLg.copyWith(
                    color: active
                        ? Colors.white
                        : AppColors.onAccentSandSoft,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Search bar pill minimalis dengan tombol hapus pencarian saat terisi.
class EditorialSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final String hintText;

  const EditorialSearchBar({
    super.key,
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
    this.hintText = 'Cari berita...',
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
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: AppText.bodyMd,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: AppText.bodyMd.copyWith(
                  color: AppColors.textSecondary,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                isDense: true,
              ),
            ),
          ),
          if (query.isNotEmpty)
            IconButton(
              tooltip: 'Hapus pencarian',
              onPressed: onClear,
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(
                minimumSize: const Size(32, 32),
                padding: EdgeInsets.zero,
              ),
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

/// Judul berita utama yang berhak menampilkan badge TOP STORY.
const String topStoryTitle = 'Aktif bergerak di tengah kesibukan kuliah';

/// Mengembalikan true hanya untuk berita utama yang ditetapkan sebagai TOP STORY.
bool isTopStoryArticle(Json article) =>
    str(article['title']).trim().toLowerCase() == topStoryTitle.toLowerCase();

/// Kartu sorotan utama (TOP STORY) sesuai beranda_newshub/code.html.
class TopStoryCard extends StatelessWidget {
  final Json article;
  final VoidCallback onTap;

  const TopStoryCard({
    super.key,
    required this.article,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final readTime = estimateReadMinutes(str(article['content']));
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    final cardHeight = isWide ? 310.0 : 258.0;
    final showTopStoryBadge = isTopStoryArticle(article);

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        boxShadow: softCardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        child: Material(
          color: AppColors.brandInk,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                NewsImage(
                  str(article['image_url']),
                  height: cardHeight,
                  radius: 0,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        AppColors.brandInk,
                        AppColors.brandInk.withValues(alpha: 0.45),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.52, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  top: AppSpacing.lg,
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      if (showTopStoryBadge)
                        const AccentSandBadge('TOP STORY', uppercase: true),
                      CategoryBadge(
                        str(article['category']),
                        invertedOnImage: true,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: AppSpacing.xl,
                  right: AppSpacing.xl,
                  bottom: AppSpacing.xl,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        str(article['title']),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.headlineMd.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${str(article['author'])} • $readTime menit baca',
                        style: AppText.labelSm.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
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
  }
}

/// Kartu daftar berita (airy card: teks kiri, thumbnail 88x88 kanan) sesuai DESIGN.md & Stitch.
class NewsCard extends StatelessWidget {
  final Json article;
  final VoidCallback onTap;
  final Widget? badgeTrailing;

  const NewsCard(
    this.article,
    this.onTap, {
    super.key,
    this.badgeTrailing,
  });

  @override
  Widget build(BuildContext context) {
    final readTime = estimateReadMinutes(str(article['content']));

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
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: CategoryBadge(str(article['category'])),
                            ),
                          ),
                          if (badgeTrailing != null) ...[
                            const SizedBox(width: AppSpacing.xs),
                            badgeTrailing!,
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        str(article['title']),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.titleMd,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${str(article['author'])} • $readTime menit baca',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.labelSm,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                SizedBox(
                  width: 88,
                  height: 88,
                  child: NewsImage(
                    str(article['image_url']),
                    height: 88,
                    width: 88,
                    radius: AppRadii.md,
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

/// State loading terpusat.
class LoadingStateView extends StatelessWidget {
  final String? message;
  const LoadingStateView({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.brandInk),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(message!, style: AppText.labelSm),
            ],
          ],
        ),
      ),
    );
  }
}

/// Empty state informatif sesuai DESIGN.md dengan aksi pendukung opsional (mis. Reset Filter).
class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: softCardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.accentSand, size: 26),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: AppText.titleMd, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: AppText.bodyMd.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// Error state ramah pengguna beserta tombol Coba Lagi.
class LoadError extends StatelessWidget {
  final Object error;
  final VoidCallback retry;

  const LoadError(this.error, this.retry, {super.key});

  @override
  Widget build(BuildContext context) {
    final message = '$error'.replaceFirst('Exception: ', '');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppRadii.xl),
              boxShadow: softCardShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.statusError.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.cloud_off_rounded,
                    size: 26,
                    color: AppColors.statusError,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Gagal memuat data',
                  style: AppText.headlineMd,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message,
                  style: AppText.bodyMd.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: retry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
