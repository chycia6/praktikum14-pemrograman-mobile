import 'package:flutter/material.dart';
import 'admin.dart';
import 'api.dart';
import 'auth.dart';
import 'member.dart';
import 'reader.dart';
import 'ui.dart';

void main() => runApp(const NewsHub());

class NewsHub extends StatelessWidget {
  const NewsHub({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NewsHub.',
      theme: newsTheme,
      home: const Hub(),
    );
  }
}

class Hub extends StatefulWidget {
  const Hub({super.key});

  @override
  State<Hub> createState() => _HubState();
}

class _HubState extends State<Hub> {
  int tab = 0;

  void changed() {
    if (mounted) setState(() => tab = 0);
  }

  Future<bool> login({bool initialRegister = false}) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AuthPage(initialRegister: initialRegister),
      ),
    );
    if (ok == true) {
      changed();
      return true;
    }
    return false;
  }

  Future<void> openArticle(BuildContext c, int id) async {
    await Navigator.push(
      c,
      MaterialPageRoute(builder: (_) => InteractiveDetail(id, login: login)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final Widget accountPage = api.admin
        ? AdminAccountPage(changed: changed)
        : api.member
        ? MemberAccountPage(openArticle: openArticle, changed: changed)
        : GuestAccountPage(onAuthenticate: login);

    final pages = <Widget>[
      ReaderPage(
        openArticle: openArticle,
        onOpenAccount: () => setState(() => tab = 2),
      ),
      ReaderPage(openArticle: openArticle, explore: true),
      accountPage,
    ];

    final selected = tab < pages.length ? tab : 0;
    final accountLabel = api.user == null ? 'Masuk' : 'Akun';

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: KeyedSubtree(
        key: ValueKey('${api.role}-$selected'),
        child: pages[selected],
      ),
      bottomNavigationBar: _EditorialBottomNav(
        selectedIndex: selected,
        accountLabel: accountLabel,
        onSelected: (i) => setState(() => tab = i),
      ),
    );
  }
}

class _EditorialBottomNav extends StatelessWidget {
  final int selectedIndex;
  final String accountLabel;
  final ValueChanged<int> onSelected;

  const _EditorialBottomNav({
    required this.selectedIndex,
    required this.accountLabel,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Beranda',
      ),
      (
        icon: Icons.explore_outlined,
        activeIcon: Icons.explore_rounded,
        label: 'Eksplorasi',
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: accountLabel,
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(top: BorderSide(color: AppColors.surfaceMuted)),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SizedBox(
              height: 64,
              child: Row(
                children: List.generate(items.length, (i) {
                  final item = items[i];
                  final active = i == selectedIndex;
                  return Expanded(
                    child: InkWell(
                      onTap: () => onSelected(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            active ? item.activeIcon : item.icon,
                            size: 22,
                            color: active
                                ? AppColors.brandInk
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            item.label,
                            style: (active ? AppText.labelMd : AppText.labelSm)
                                .copyWith(
                                  color: active
                                      ? AppColors.brandInk
                                      : AppColors.textSecondary,
                                  letterSpacing: active ? 0 : 0,
                                ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
