import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'ui.dart';

/// Model data slide untuk banner slideshow pada halaman Home.
class HomeBannerSlide {
  final String title;
  final String category;
  final String imageUrl;

  const HomeBannerSlide({
    required this.title,
    required this.category,
    required this.imageUrl,
  });
}

/// 3 slide berita default dengan gambar online berbeda dan relevan.
const List<HomeBannerSlide> defaultHomeBannerSlides = [
  HomeBannerSlide(
    title: 'Transformasi AI dalam Ekosistem Pembelajaran Kampus',
    category: 'Teknologi',
    imageUrl: 'https://images.unsplash.com/photo-1555066931-4365d14bab8c?w=900',
  ),
  HomeBannerSlide(
    title: 'Menghidupkan Ruang Literasi dan Budaya Membaca',
    category: 'Pendidikan',
    imageUrl: 'https://images.unsplash.com/photo-1524995997946-a1c2e315a42f?w=900',
  ),
  HomeBannerSlide(
    title: 'Menjaga Kebugaran Mahasiswa di Tengah Jadwal Padat',
    category: 'Kesehatan',
    imageUrl: 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=900',
  ),
];

/// Slideshow banner berita halaman Home yang berpindah otomatis setiap 7 detik.
class NewsSlideshow extends StatefulWidget {
  final List<HomeBannerSlide> slides;
  final ValueChanged<HomeBannerSlide>? onSlideTap;
  final Duration autoSlideInterval;

  const NewsSlideshow({
    super.key,
    this.slides = defaultHomeBannerSlides,
    this.onSlideTap,
    this.autoSlideInterval = const Duration(seconds: 7),
  });

  @override
  State<NewsSlideshow> createState() => _NewsSlideshowState();
}

class _NewsSlideshowState extends State<NewsSlideshow> {
  late final PageController _pageController = PageController();
  Timer? _autoSlideTimer;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  @override
  void didUpdateWidget(covariant NewsSlideshow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.slides.isEmpty) {
      _activeIndex = 0;
      _autoSlideTimer?.cancel();
      return;
    }
    if (_activeIndex >= widget.slides.length) {
      _activeIndex = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
    if (oldWidget.slides.length != widget.slides.length ||
        oldWidget.autoSlideInterval != widget.autoSlideInterval) {
      _startAutoSlide();
    }
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    if (widget.slides.length <= 1) return;
    _autoSlideTimer = Timer.periodic(widget.autoSlideInterval, (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_activeIndex + 1) % widget.slides.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _animateToSlide(int index) {
    if (index < 0 || index >= widget.slides.length) return;
    if (!_pageController.hasClients) return;
    _startAutoSlide();
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final slides = widget.slides;
    if (slides.isEmpty) return const SizedBox.shrink();

    final isWide = MediaQuery.sizeOf(context).width >= 600;
    final bannerHeight = isWide ? 200.0 : 175.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: bannerHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            boxShadow: softCardShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            child: ScrollConfiguration(
              behavior: const MaterialScrollBehavior().copyWith(
                dragDevices: const {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.mouse,
                  PointerDeviceKind.trackpad,
                  PointerDeviceKind.stylus,
                },
              ),
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (index) {
                  setState(() => _activeIndex = index);
                  _startAutoSlide();
                },
                itemBuilder: (context, index) {
                  final slide = slides[index];
                  return Material(
                    color: AppColors.brandInk,
                    child: InkWell(
                      onTap: widget.onSlideTap == null
                          ? null
                          : () => widget.onSlideTap!(slide),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          NewsImage(
                            slide.imageUrl,
                            height: bannerHeight,
                            radius: 0,
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      AppColors.brandInk.withValues(alpha: 0.9),
                                      AppColors.brandInk.withValues(
                                        alpha: 0.45,
                                      ),
                                      Colors.black.withValues(alpha: 0.14),
                                    ],
                                    stops: const [0.0, 0.56, 1.0],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: AppSpacing.lg,
                            left: AppSpacing.lg,
                            right: AppSpacing.lg,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: CategoryBadge(
                                slide.category,
                                invertedOnImage: true,
                              ),
                            ),
                          ),
                          Positioned(
                            left: AppSpacing.xl,
                            right: AppSpacing.xl,
                            bottom: AppSpacing.xl,
                            child: Text(
                              slide.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.headlineMd.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        if (slides.length > 1) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(slides.length, (index) {
              final active = index == _activeIndex;
              return GestureDetector(
                onTap: () => _animateToSlide(index),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xs,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    width: active ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.brandInk
                          : AppColors.accentSand.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}
