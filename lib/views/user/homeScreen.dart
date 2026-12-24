import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/homeController.dart';
import '../../controllers/favouritesController.dart';
import '../../models/channelModel.dart';
import '../../core/constants/appColors.dart';
import '../../core/constants/platformData.dart';
import '../../core/enums/platformType.dart';
import '../../widgets/common/appLogo.dart';
import '../../widgets/common/platformIcon.dart';
import 'channelScreen.dart';
import 'platformCard.dart';
import 'profileScreen.dart';
import 'exploreScreen.dart';
import 'addCreatorSheet.dart';
import '../../controllers/authController.dart';
import '../auth/adminScreen.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'favouritesScreen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  bool _searching = false;

  void _closeSearch() => setState(() {
        _searching = false;
        _query = '';
      });

  void _soon() => ScaffoldMessenger.of(context)
      .showSnackBar(const SnackBar(content: Text('Coming soon')));

  void _explore([PlatformType? platform]) =>
      Navigator.push(context, exploreRoute(platform));

void _open(PlatformInfo p) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ChannelScreen(platform: p)));

void _about() => showAboutDialog(
    context: context,
    applicationName: 'Social Check',
    applicationIcon: const AppLogo(size: 48),
    children: const [Text('All your social media in one place.')]);

Widget _iconBadge(IconData icon) => Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: AppColors.primary),
    );

PopupMenuItem<String> _menuItem(String value, IconData icon, String label) =>
    PopupMenuItem(
      value: value,
      child: Row(children: [
        _iconBadge(icon),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ]),
    );

Widget _drawerTile(
        IconData icon, String title, String subtitle, VoidCallback onTap) =>
    Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: ListTile(
        tileColor: AppColors.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: _iconBadge(icon),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle,
            style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right_rounded,
            color: AppColors.textHint),
        onTap: () {
          Navigator.pop(context); // close the menu first
          onTap();
        },
      ),
    );

Widget _businessCard(String name, IconData icon, String logo) => Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => BusinessScreen(name: name))),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Shrinks on phones, stops at 130 px on wide screens.
              Flexible(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: 130, maxHeight: 130),
                  child: Image.asset(
                    'assets/images/business/$logo',
                    width: 130,
                    height: 130,
                    fit: BoxFit.contain,
                    // Shows the old icon if the logo file is missing.
                    errorBuilder: (_, __, ___) =>
                        Icon(icon, size: 40, color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
            ],
          ),
        ),
      ),
    );

  @override
  Widget build(BuildContext context) {
    final c = context.watch<HomeController>();
    final isAdmin = context.watch<AuthController>().isAdmin;
    final platforms = c.platforms
        .where((p) => p.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeSearch();
      },
      child: Scaffold(
      drawer: Drawer(
        backgroundColor: AppColors.background,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerBanner(),
            _drawerTile(Icons.home_rounded, 'Home', 'Back to the start', () {}),
            _drawerTile(Icons.explore_rounded, 'Explore', 'Find creators',
                () => _explore()),
            _drawerTile(Icons.star_rounded, 'Favourites', 'Your saved creators',
                () => Navigator.push(context, favouritesRoute())),
            _drawerTile(Icons.person_rounded, 'Profile', 'Your details',
                () => Navigator.push(context, profileRoute())),
            const Divider(indent: 24, endIndent: 24),
            _drawerTile(Icons.info_rounded, 'About', 'About this app', _about),
            if (isAdmin)
              _drawerTile(Icons.logout_rounded, 'Admin log out',
                  'Leave admin mode',
                  () => context.read<AuthController>().signOut()),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.onPrimary,
        toolbarHeight: 76,
        titleSpacing: 0,
        centerTitle: false,
        title: _searching
            ? TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                textInputAction: TextInputAction.search,
                cursorColor: AppColors.onPrimary,
                style: const TextStyle(color: AppColors.onPrimary, fontSize: 18),
                decoration: const InputDecoration(
                  hintText: 'Search channels...',
                  hintStyle: TextStyle(color: Colors.white70),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              )
            : GestureDetector(
                onDoubleTap: () {
                  if (isAdmin) return;
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AdminScreen()));
                },
                child: const Text('Social Check',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.onPrimary)),
              ),
        actions: [
          IconButton(
              tooltip: _searching ? 'Close search' : 'Search',
              onPressed: _searching
                  ? _closeSearch
                  : () => setState(() => _searching = true),
              icon: Icon(_searching ? Icons.close : Icons.search)),
          const SizedBox(width: 4),
          IconButton(
              tooltip: 'Notifications',
              onPressed: _soon,
              icon: const Icon(Icons.notifications_none)),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            position: PopupMenuPosition.under,
            onSelected: (v) {
              if (v == 'refresh') {
                c.retry();
              } else if (v == 'logout') {
                context.read<AuthController>().signOut();
              } else {
                _about();
              }
            },
            itemBuilder: (_) => [
              _menuItem('refresh', Icons.refresh_rounded, 'Refresh'),
              _menuItem('about', Icons.info_outline_rounded, 'About'),
              if (isAdmin) ...[
                const PopupMenuDivider(),
                _menuItem('logout', Icons.logout_rounded, 'Admin log out'),
              ],
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          children: [
            // Hidden while searching so the matches show at the top.
            if (!_searching) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primaryLight]),
              ),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Stay Connected\nAcross Platforms ✨',
                          style: TextStyle(
                              color: AppColors.onPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: AppColors.surface,
                            foregroundColor: AppColors.primaryDark),
                        onPressed: () => _explore(),
                        child: const Text('Explore Now  →'),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.campaign_rounded,
                    size: 80, color: AppColors.accent),
              ]),
            ),
            const SizedBox(height: 20),
            const Text('Our Top Businesses',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.95,
              children: [
                _businessCard('ATech Developers', Icons.code_rounded,
                    'atechDevelopers.png'),
                _businessCard('Future Interior', Icons.chair_rounded,
                    'futureInterior.png'),
                _businessCard('Atech IT', Icons.computer_rounded, 'atechIt.png'),
              ],
            ),
            const SizedBox(height: 20),
            ],
            Row(children: [
              const Expanded(
                child: Text('Our Channels',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              TextButton(onPressed: () => _explore(), child: const Text('See All →')),
            ]),
            if (c.error != null)
              TextButton(
                  onPressed: c.retry,
                  child: const Text('Could not load channels. Tap to retry.')),
            if (platforms.isEmpty) const Text('No platform matches that name.'),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.85,
              children: [
                for (final p in platforms)
                  PlatformCard(
                    platform: p,
                    action: switch (p.type) {
                      PlatformType.youtube => 'Subscribe',
                      PlatformType.telegram => 'Join',
                      _ => 'Follow',
                    },
                    onTap: () => _open(p),
                  ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}

const _exploreName = 'explore';
const _favouritesName = 'favourites';
const _profileName = 'profile';

Route<void> exploreRoute([PlatformType? platform]) => MaterialPageRoute(
    settings: const RouteSettings(name: _exploreName),
    builder: (_) => ExploreScreen(initial: platform));

Route<void> favouritesRoute() => MaterialPageRoute(
    settings: const RouteSettings(name: _favouritesName),
    builder: (_) => const FavouritesScreen());

Route<void> profileRoute() => MaterialPageRoute(
    settings: const RouteSettings(name: _profileName),
    builder: (_) => const ProfileScreen());

/// Keeps the bottom bar on screen. All pages open in the inner Navigator.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _navigator = GlobalKey<NavigatorState>();
  late final _observer = _TabObserver(_onTabName);
  String? _tabName;
  int _taps = 0;
  bool _adding = false;

  void _onTabName(String? name) {
    // The Navigator can report routes during a build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _tabName = name);
    });
  }

  void _show(Route<void>? route) {
    final nav = _navigator.currentState!;
    nav.popUntil((r) => r.isFirst);
    if (route != null) nav.push(route);
  }

  Future<void> _addCreator() async {
    if (_adding) return;
    setState(() => _adding = true);
    final added = await showAddCreatorSheet(
        _navigator.currentContext!, context.read<HomeController>());
    if (mounted) setState(() => _adding = false);
    if (added == null || !mounted) return;

    final name = PlatformData.all.firstWhere((p) => p.type == added).name;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Creator added to $name')));
    _show(exploreRoute(added));
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthController>().isAdmin;
    final ids = [
      null, // Home
      _exploreName,
      if (isAdmin) 'add',
      _favouritesName,
      _profileName,
    ];
    // Highlight "Add" for as long as the Add creator screen is open.
    final found = ids.indexOf(_adding ? 'add' : _tabName);
    final selected = found < 0 ? 0 : found;

    return Scaffold(
      body: NavigatorPopHandler(
        onPop: () => _navigator.currentState?.maybePop(),
        child: Navigator(
          key: _navigator,
          observers: [_observer],
          onGenerateRoute: (_) =>
              MaterialPageRoute(builder: (_) => const HomeScreen()),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: GNav(
            key: ValueKey('$selected-$isAdmin-$_taps'),
            selectedIndex: selected,
            gap: 6,
            color: AppColors.primaryDark,
            activeColor: AppColors.onPrimary,
            tabBackgroundColor: AppColors.primary,
            padding: const EdgeInsets.all(12),
            onTabChange: (i) {
              setState(() => _taps++);
              switch (ids[i]) {
                case 'add':
                  _addCreator();
                case _exploreName:
                  _show(exploreRoute());
                case _favouritesName:
                  _show(favouritesRoute());
                case _profileName:
                  _show(profileRoute());
                default:
                  _show(null);
              }
            },
            tabs: [
              const GButton(icon: Icons.home_rounded, text: 'Home'),
              const GButton(icon: Icons.search, text: 'Explore'),
              if (isAdmin)
                const GButton(
                    icon: Icons.add_circle, text: 'Add', iconSize: 38),
              const GButton(icon: Icons.star_border, text: 'Favourites'),
              const GButton(icon: Icons.person_outline, text: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reports which tab the visible page belongs to.
class _TabObserver extends NavigatorObserver {
  _TabObserver(this.onChange);

  final ValueChanged<String?> onChange;
  final _stack = <Route<dynamic>>[];

  void _report() {
    String? name;
    for (final r in _stack) {
      final n = r.settings.name;
      if (n == _exploreName || n == _favouritesName || n == _profileName) {
        name = n;
      }
    }
    onChange(name);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.add(route);
    _report();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.remove(route);
    _report();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.remove(route);
    _report();
  }
}

/// Curved gradient header for the hamburger menu.
class DrawerBanner extends StatelessWidget {
  const DrawerBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
            16, MediaQuery.paddingOf(context).top + 24, 16, 48),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryDark, AppColors.primaryLight],
          ),
          borderRadius:
              BorderRadius.vertical(bottom: Radius.elliptical(200, 70)),
        ),
        child: const Column(
          children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.surface,
              child: AppLogo(size: 60),
            ),
            SizedBox(height: 12),
            Text('Social Check',
                style: TextStyle(
                    color: AppColors.onPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800)),
          ],
        ),
      );
}

/// One business's accounts, laid out like Explore.
class BusinessScreen extends StatefulWidget {
  const BusinessScreen({super.key, required this.name});

  final String name;

  @override
  State<BusinessScreen> createState() => _BusinessScreenState();
}

class _BusinessScreenState extends State<BusinessScreen> {
  PlatformType? _picked;

  Future<bool> _open(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.tryParse(url.trim());
    var opened = false;
    if (uri != null && uri.scheme == 'https') {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (e) {
        debugPrint('Could not open link: $e');
      }
    }
    if (!opened) {
      messenger.showSnackBar(
          const SnackBar(content: Text('This link could not be opened.')));
    }
    return opened;
  }

  Future<void> _remove(ChannelModel account) async {
    final controller = context.read<HomeController>();
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Remove ${account.name}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Remove')),
        ],
      ),
    );
    if (yes != true) return;
    final error = await controller.removeChannel(account.id);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final favourites = context.watch<FavouritesController>();
    final home = context.watch<HomeController>();
    final isAdmin = context.watch<AuthController>().isAdmin;
    // Start on the first platform that has an account.
    final type = _picked ??
        PlatformData.all.map((p) => p.type).firstWhere(
            (t) => home.businessChannels(widget.name, t).isNotEmpty,
            orElse: () => PlatformType.instagram);
    final platform = PlatformData.all.firstWhere((p) => p.type == type);
    final accounts = home.businessChannels(widget.name, type);
    final action = switch (type) {
      PlatformType.youtube => 'Subscribe',
      PlatformType.telegram => 'Join',
      _ => 'Follow',
    };
    final doneAction = switch (type) {
      PlatformType.youtube => 'Subscribed',
      PlatformType.telegram => 'Joined',
      _ => 'Followed',
    };

    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: Column(
        children: [
          SizedBox(
            height: 96,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final p in PlatformData.all)
                  InkWell(
                    onTap: () => setState(() => _picked = p.type),
                    child: SizedBox(
                      width: 76,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                width: 2.5,
                                color: p.type == type
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 26,
                              backgroundColor: AppColors.surface,
                              child: PlatformIcon(p, size: 26),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(p.name,
                              maxLines: 1,
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (accounts.isEmpty)
                  Text('No ${platform.name} account added yet.'),
                for (final account in accounts)
                  Card(
                    color: Colors.transparent,
                    margin: EdgeInsets.zero,
                    shape: Border(
                        bottom: BorderSide(color: Theme.of(context).dividerColor)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: PlatformIcon(platform),
                      title: Text(account.name),
                      onTap: () => _open(account.url),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FilledButton(
                            onPressed: () async {
                              if (await _open(account.url)) {
                                await favourites.setFollowed(account.id, true);
                              }
                            },
                            child: Text(favourites.isFollowed(account.id)
                                ? doneAction
                                : action),
                          ),
                          if (isAdmin)
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _remove(account),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (isAdmin)
                  OutlinedButton.icon(
                    onPressed: () => showAddCreatorSheet(context, home,
                        initial: type, business: widget.name),
                    icon: const Icon(Icons.add),
                    label: const Text('Add account'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}