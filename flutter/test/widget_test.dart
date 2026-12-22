import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:newshub/auth.dart';
import 'package:newshub/main.dart';
import 'package:newshub/reader.dart';
import 'package:newshub/slideshow.dart';
import 'package:newshub/ui.dart';

void main() {
  testWidgets('NewsHub renders 3-tab bottom navigation in Warm Editorial theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NewsHub());

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Eksplorasi'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppColors.bgPrimary);
  });

  testWidgets('Guest tab renders cleanly at mobile 390x844 and wide Web 1280x800', (
    WidgetTester tester,
  ) async {
    Future<void> verifyViewport(Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(KeyedSubtree(key: ValueKey(size), child: const NewsHub()));
      await tester.tap(find.text('Masuk').last);
      await tester.pump();

      expect(find.text('PENGUNJUNG'), findsOneWidget);
      expect(find.text('Selamat Datang di NewsHub.'), findsOneWidget);
      expect(find.text('Buat Akun Baru'), findsOneWidget);
      expect(find.text('Keuntungan Akun Member'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await verifyViewport(const Size(390, 844));
    await verifyViewport(const Size(1280, 800));
  });

  testWidgets('AuthPage validates repassword on login and switches to register', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: newsTheme, home: const AuthPage()),
    );

    expect(find.text('Selamat datang di NewsHub.'), findsOneWidget);
    expect(find.text('Konfirmasi repassword'), findsOneWidget);

    final loginFields = find.byType(TextFormField);
    await tester.enterText(loginFields.at(0), 'admin@example.com');
    await tester.enterText(loginFields.at(1), 'Admin12345');
    await tester.enterText(loginFields.at(2), 'AdminSalah');

    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Konfirmasi repassword tidak cocok'), findsOneWidget);

    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pump();

    expect(find.text('Buat akun baru'), findsOneWidget);
    expect(find.text('Nama lengkap'), findsOneWidget);
    expect(find.text('Konfirmasi repassword'), findsOneWidget);
    expect(find.text('Daftar sekarang'), findsOneWidget);
  });

  testWidgets('TopStoryCard and NewsCard render Soft Sand badges without overflow', (
    WidgetTester tester,
  ) async {
    Future<void> verifyForSize(Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final topArticle = <String, dynamic>{
        'id': 3,
        'title': 'Aktif bergerak di tengah kesibukan kuliah',
        'content': List.filled(220, 'sehat').join(' '),
        'category': 'Kesehatan',
        'author': 'Admin NewsHub',
        'image_url': '',
        'created_at': '2026-12-10 07:20:02',
      };
      final otherArticle = <String, dynamic>{
        'id': 2,
        'title': 'Ruang belajar dan budaya membaca',
        'content': List.filled(220, 'pendidikan').join(' '),
        'category': 'Pendidikan',
        'author': 'Admin NewsHub',
        'image_url': '',
        'created_at': '2026-12-10 07:20:02',
      };

      await tester.pumpWidget(
        KeyedSubtree(
          key: ValueKey(size),
          child: MaterialApp(
            theme: newsTheme,
            home: Scaffold(
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TopStoryCard(article: topArticle, onTap: () {}),
                  const SizedBox(height: 16),
                  TopStoryCard(article: otherArticle, onTap: () {}),
                  const SizedBox(height: 16),
                  NewsCard(otherArticle, () {}),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('TOP STORY'), findsOneWidget);
      expect(find.text('Kesehatan'), findsOneWidget);
      expect(find.text('Pendidikan'), findsNWidgets(2));
      expect(find.text('Admin NewsHub • 2 menit baca'), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    }

    await verifyForSize(const Size(390, 844));
    await verifyForSize(const Size(1280, 800));
  });

  testWidgets('CommentThreadList parses parent_id variants and indents replies', (
    WidgetTester tester,
  ) async {
    expect(commentParentId({'parent_id': null}), isNull);
    expect(commentParentId({'parent_id': ''}), isNull);
    expect(commentParentId({'parent_id': '0'}), isNull);
    expect(commentParentId({'parent_id': 0}), isNull);
    expect(commentParentId({'parent_id': '10'}), 10);
    expect(commentParentId({'parent_id': 10}), 10);

    final sampleComments = <Map<String, dynamic>>[
      {
        'id': 12,
        'user_id': 2,
        'article_id': 1,
        'parent_id': '10',
        'name': 'Mahasiswa Satu',
        'comment': '@Pembaca Demo: Setuju sekali',
        'created_at': '2026-12-21 10:05:00',
      },
      {
        'id': 11,
        'user_id': 3,
        'article_id': 1,
        'parent_id': 0,
        'name': 'Komentar Kosong String',
        'comment': 'Komentar utama dengan parent_id 0',
        'created_at': '2026-12-21 10:02:00',
      },
      {
        'id': 10,
        'user_id': 2,
        'article_id': 1,
        'parent_id': '',
        'name': 'Pembaca Demo',
        'comment': 'Komentar utama pertama',
        'created_at': '2026-12-21 10:00:00',
      },
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: newsTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: CommentThreadList(comments: sampleComments),
          ),
        ),
      ),
    );

    expect(find.text('Komentar utama pertama'), findsOneWidget);
    expect(find.text('Komentar utama dengan parent_id 0'), findsOneWidget);
    expect(find.textContaining('Setuju sekali'), findsOneWidget);

    final parentX = tester.getTopLeft(find.text('Komentar utama pertama')).dx;
    final replyX = tester.getTopLeft(find.textContaining('Setuju sekali')).dx;
    final parentY = tester.getTopLeft(find.text('Komentar utama pertama')).dy;
    final replyY = tester.getTopLeft(find.textContaining('Setuju sekali')).dy;

    expect(replyX, greaterThan(parentX));
    expect(replyY, greaterThan(parentY));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Share button opens Soft Sand bottom sheet with options and demo notice', (
    WidgetTester tester,
  ) async {
    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    final sampleArticle = <String, dynamic>{
      'id': 7,
      'title': 'Literasi Digital untuk Mahasiswa',
      'content':
          'Kemampuan memilah informasi secara kritis sangat penting di era digital saat ini bagi mahasiswa dan pembaca umum.',
      'category': 'Pendidikan',
      'author': 'Redaksi NewsHub',
      'created_at': '2026-12-22 08:00:00',
    };

    await tester.pumpWidget(
      MaterialApp(
        theme: newsTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              children: [
                CopyArticlePillButton(article: sampleArticle),
                ShareArticlePillButton(article: sampleArticle),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Salin'), findsOneWidget);
    expect(find.text('Bagikan'), findsOneWidget);

    await tester.tap(find.text('Bagikan'));
    await tester.pumpAndSettle();

    expect(find.text('Bagikan Berita'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Facebook'), findsOneWidget);
    expect(find.text('Salin Link'), findsOneWidget);
    expect(
      find.textContaining('lingkungan lokal (demo)'),
      findsOneWidget,
    );

    await tester.tap(find.text('Salin Link'));
    await tester.pumpAndSettle();

    expect(copiedText, contains('/#/article/7'));
    expect(find.text('Tautan berita berhasil disalin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Share sheet falls back to clipboard when WhatsApp cannot open', (
    WidgetTester tester,
  ) async {
    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    final sampleArticle = <String, dynamic>{
      'id': 9,
      'title': 'Olahraga Ringan di Pagi Hari',
      'content': 'Berjalan kaki selama 20 menit membantu menjaga kebugaran tubuh.',
    };

    await tester.pumpWidget(
      MaterialApp(
        theme: newsTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () => showArticleShareSheet(
                  context,
                  sampleArticle,
                  launcher: (_) async => false,
                ),
                child: const Text('Buka Share'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Share'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();

    expect(copiedText, contains('Olahraga Ringan di Pagi Hari'));
    expect(copiedText, contains('/#/article/9'));
    expect(
      find.text('WhatsApp tidak dapat dibuka. Pesan bagikan disalin ke clipboard.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'NewsSlideshow renders 3 slides, auto-advances every 7s, and supports tap',
    (WidgetTester tester) async {
      Future<void> verifyBanner(Size size) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        HomeBannerSlide? tappedSlide;

        await tester.pumpWidget(
          KeyedSubtree(
            key: ValueKey(size),
            child: MaterialApp(
              theme: newsTheme,
              home: Scaffold(
                body: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    NewsSlideshow(
                      onSlideTap: (slide) => tappedSlide = slide,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(
          find.text(defaultHomeBannerSlides[0].title),
          findsOneWidget,
        );
        expect(
          find.text(defaultHomeBannerSlides[0].category),
          findsOneWidget,
        );

        // Ensure slideshow does not rush after 4 seconds.
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(
          find.text(defaultHomeBannerSlides[0].title),
          findsOneWidget,
        );

        // Verify auto-advance after 7 seconds total + smooth animation.
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(
          find.text(defaultHomeBannerSlides[1].title),
          findsOneWidget,
        );
        expect(
          find.text(defaultHomeBannerSlides[1].category),
          findsOneWidget,
        );

        await tester.pump(const Duration(seconds: 7));
        await tester.pumpAndSettle();
        expect(
          find.text(defaultHomeBannerSlides[2].title),
          findsOneWidget,
        );

        await tester.tap(find.text(defaultHomeBannerSlides[2].title));
        expect(tappedSlide?.title, defaultHomeBannerSlides[2].title);
        expect(tester.takeException(), isNull);
      }

      await verifyBanner(const Size(390, 844));
      await verifyBanner(const Size(1280, 800));
    },
  );
}
