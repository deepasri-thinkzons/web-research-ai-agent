import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
// ignore: depend_on_referenced_packages
import 'package:pdf/widgets.dart' as pw;
// ignore: depend_on_referenced_packages
import 'package:printing/printing.dart';
// ignore: depend_on_referenced_packages
import 'package:share_plus/share_plus.dart';
// ignore: depend_on_referenced_packages
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/auth_gate.dart';
import 'services/api_service.dart';

// API responses are untrusted JSON; normalize list fields before rendering or exporting.
List<dynamic> _asList(Object? value) => value is List ? value : const [];

const _ink = Color(0xFF17152F);
const _muted = Color(0xFF77758F);
const _aqua = Color(0xFF19C8C5);
const _aquaDark = Color(0xFF079B9B);
const _purple = Color(0xFF7656E8);
const _lavender = Color(0xFFF0EDFF);
const _mist = Color(0xFFF5F7FC);
const _line = Color(0xFFE7E8F1);
const _white = Colors.white;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    publishableKey: const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );
  runApp(const ResearchAgentApp());
}

class ResearchAgentApp extends StatelessWidget {
  const ResearchAgentApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Researchly — AI Research Studio',
    // flutter_markdown still uses the framework Material types internally.
    builder: (context, child) =>
        // ignore: deprecated_member_use
        MaterialUiCompatibilityBridge(child: child ?? const SizedBox.shrink()),
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: _mist,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _purple,
        brightness: Brightness.light,
      ),
      fontFamily: 'Arial',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: _ink,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.5,
        ),
        headlineMedium: TextStyle(
          color: _ink,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ),
        titleLarge: TextStyle(color: _ink, fontWeight: FontWeight.w800),
        bodyLarge: TextStyle(color: _ink, height: 1.55),
        bodyMedium: TextStyle(color: _muted, height: 1.5),
      ),
    ),
    home: const AuthGate(child: ResearchWorkspace()),
  );
}

class ResearchWorkspace extends StatefulWidget {
  const ResearchWorkspace({super.key});
  @override
  State<ResearchWorkspace> createState() => _ResearchWorkspaceState();
}

class _ResearchWorkspaceState extends State<ResearchWorkspace> {
  int _index = 0;
  Map<String, dynamic>? _latest;
  bool _working = false;
  int _workflowStep = 0;
  Timer? _workflowTimer;
  final _query = TextEditingController();
  String _style = 'Conclusive';

  final _pages = const [
    'Home',
    'Research',
    'Research works',
    'Reports',
    'Explore',
  ];

  @override
  void dispose() {
    _workflowTimer?.cancel();
    _query.dispose();
    super.dispose();
  }

  Future<void> _startResearch() async {
    final question = _query.text.trim();
    if (question.length < 3) {
      _notice('Add a research question with at least 3 characters.');
      return;
    }
    setState(() {
      _working = true;
      _workflowStep = 0;
      _index = 1;
    });
    _workflowTimer?.cancel();
    _workflowTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted || !_working) {
        timer.cancel();
        return;
      }
      if (_workflowStep < 4) setState(() => _workflowStep++);
    });
    try {
      final result = await ApiService.runResearch(
        query: question,
        reportStyle: _style,
      );
      if (!mounted) return;
      _workflowTimer?.cancel();
      setState(() {
        _latest = result;
        _working = false;
        _workflowStep = 5;
        _index = 3;
      });
      _notice('Your research report is ready.');
    } catch (e) {
      if (!mounted) return;
      _workflowTimer?.cancel();
      setState(() => _working = false);
      _notice(e.toString());
    }
  }

  void _notice(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _ink,
      ),
    );
  }

  void _openReport(Map<String, dynamic> result) {
    setState(() {
      _latest = result;
      _index = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 850;
    final profile = user?.userMetadata ?? {};
    final avatar = profile['avatar_url'] ?? profile['picture'];
    final name =
        (profile['full_name'] ??
                profile['name'] ??
                user?.email?.split('@').first ??
                'Researcher')
            .toString();

    final page = _working
        ? WorkflowScreen(step: _workflowStep, query: _query.text)
        : switch (_index) {
            0 => HomeScreen(
              name: name,
              onResearch: () => setState(() => _index = 1),
              onHistory: () => setState(() => _index = 2),
              onOpenReport: _latest == null
                  ? null
                  : () => _openReport(_latest!),
            ),
            1 => ResearchScreen(
              controller: _query,
              style: _style,
              onStyle: (v) => setState(() => _style = v),
              onSubmit: _startResearch,
            ),
            2 => ResearchWorksScreen(onOpen: _openReport),
            4 => ExploreScreen(onOpen: _openReport),
            _ =>
              _latest == null
                  ? ReportsEmptyScreen(
                      onResearch: () => setState(() => _index = 1),
                    )
                  : ReportScreen(
                      result: _latest!,
                      onBack: () => setState(() => _index = 2),
                    ),
          };

    return Scaffold(
      body: Row(
        children: [
          if (!compact)
            _SideNavigation(
              index: _index,
              onSelect: (v) => setState(() => _index = v),
              name: name,
              avatar: avatar is String ? avatar : null,
            ),
          Expanded(
            child: Column(
              children: [
                _TopBar(
                  compact: compact,
                  title: _working ? 'Research workflow' : _pages[_index],
                  name: name,
                  avatar: avatar is String ? avatar : null,
                  onProfile: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProfilePage(
                        onMyResearch: () {
                          Navigator.of(context).pop();
                          setState(() => _index = 2);
                        },
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 380),
                    switchInCurve: Curves.easeOutCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(.025, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(
                      key: ValueKey('$_index-$_working-${_latest?['query']}'),
                      child: page,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: compact && !_working
          ? NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (v) => setState(() => _index = v),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.grid_view_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search_rounded),
                  label: 'Research',
                ),
                NavigationDestination(
                  icon: Icon(Icons.folder_copy_rounded),
                  label: 'Works',
                ),
                NavigationDestination(
                  icon: Icon(Icons.auto_stories_rounded),
                  label: 'Reports',
                ),
                NavigationDestination(
                  icon: Icon(Icons.public_rounded),
                  label: 'Explore',
                ),
              ],
            )
          : null,
    );
  }
}

class _SideNavigation extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  final String name;
  final String? avatar;
  const _SideNavigation({
    required this.index,
    required this.onSelect,
    required this.name,
    this.avatar,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: 248,
    decoration: const BoxDecoration(
      color: _white,
      border: Border(right: BorderSide(color: _line)),
    ),
    padding: const EdgeInsets.fromLTRB(18, 28, 18, 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [_aqua, _purple]),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.travel_explore_rounded,
                color: _white,
                size: 24,
              ),
            ),
            const SizedBox(width: 11),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RESEARCHLY',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                    color: _ink,
                  ),
                ),
                Text(
                  'AI RESEARCH STUDIO',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 1.3,
                    color: _muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 42),
        const _SmallLabel('WORKSPACE'),
        const SizedBox(height: 12),
        for (final item in [
          (0, Icons.grid_view_rounded, 'Home'),
          (1, Icons.search_rounded, 'Research'),
          (2, Icons.folder_copy_rounded, 'Research works'),
          (3, Icons.auto_stories_rounded, 'Reports'),
          (4, Icons.public_rounded, 'Explore'),
        ])
          _NavItem(
            index: item.$1,
            selected: index == item.$1,
            icon: item.$2,
            label: item.$3,
            onTap: () => onSelect(item.$1),
          ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_lavender, Color(0xFFE3FAF8)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.auto_awesome_rounded, color: _purple),
              SizedBox(height: 10),
              Text(
                'Curiosity, meet clarity.',
                style: TextStyle(color: _ink, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 5),
              Text(
                'Turn your questions into useful knowledge.',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            _Avatar(url: avatar, name: name, radius: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(
              Icons.verified_user_outlined,
              color: _aquaDark,
              size: 17,
            ),
          ],
        ),
      ],
    ),
  );
}

class _NavItem extends StatelessWidget {
  final int index;
  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _NavItem({
    required this.index,
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? _lavender : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: selected ? _purple : _muted),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: selected ? _purple : _muted,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (selected)
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: _aqua,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  final bool compact;
  final String title;
  final String name;
  final String? avatar;
  final VoidCallback onProfile;
  const _TopBar({
    required this.compact,
    required this.title,
    required this.name,
    this.avatar,
    required this.onProfile,
  });
  @override
  Widget build(BuildContext context) => Container(
    height: 76,
    padding: EdgeInsets.symmetric(horizontal: compact ? 18 : 34),
    decoration: const BoxDecoration(
      color: _white,
      border: Border(bottom: BorderSide(color: _line)),
    ),
    child: Row(
      children: [
        if (compact) const Icon(Icons.travel_explore_rounded, color: _purple),
        if (compact) const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: _ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        if (!compact)
          const Text(
            'Your ideas deserve deeper answers.',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
        const SizedBox(width: 16),
        InkWell(
          onTap: onProfile,
          borderRadius: BorderRadius.circular(30),
          child: Row(
            children: [
              _Avatar(url: avatar, name: name, radius: 19),
              if (!compact) ...[
                const SizedBox(width: 9),
                Text(
                  name,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(Icons.keyboard_arrow_down_rounded, color: _muted),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _Avatar extends StatelessWidget {
  final String? url;
  final String name;
  final double radius;
  const _Avatar({this.url, required this.name, required this.radius});
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: _lavender,
    backgroundImage: url == null || url!.isEmpty ? null : NetworkImage(url!),
    child: url == null || url!.isEmpty
        ? Text(
            name.isEmpty ? 'R' : name[0].toUpperCase(),
            style: const TextStyle(color: _purple, fontWeight: FontWeight.w900),
          )
        : null,
  );
}

class _SmallLabel extends StatelessWidget {
  final String text;
  const _SmallLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: _muted,
      fontSize: 10,
      letterSpacing: 1.5,
      fontWeight: FontWeight.w900,
    ),
  );
}

class _PageFrame extends StatelessWidget {
  final Widget child;
  const _PageFrame({required this.child});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(22, 28, 22, 38),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: child,
      ),
    ),
  );
}

class HomeScreen extends StatelessWidget {
  final String name;
  final VoidCallback onResearch;
  final VoidCallback onHistory;
  final VoidCallback? onOpenReport;
  const HomeScreen({
    super.key,
    required this.name,
    required this.onResearch,
    required this.onHistory,
    this.onOpenReport,
  });
  @override
  Widget build(BuildContext context) => _PageFrame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF201A46), Color(0xFF49358D), Color(0xFF087F86)],
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: LayoutBuilder(
            builder: (context, c) => Flex(
              direction: c.maxWidth < 650 ? Axis.vertical : Axis.horizontal,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExpandedIfWide(
                  isWide: c.maxWidth >= 650,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .13),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          '✦ YOUR PERSONAL RESEARCH SPACE',
                          style: TextStyle(
                            color: _white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Think bigger, $name.',
                        style: const TextStyle(
                          color: _white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Explore a question. Follow the evidence. Leave with clarity.',
                        style: TextStyle(
                          color: Color(0xFFE6E3FF),
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: onResearch,
                        icon: const Icon(Icons.bolt_rounded),
                        label: const Text('Start a new research'),
                        style: FilledButton.styleFrom(
                          backgroundColor: _aqua,
                          foregroundColor: _ink,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (c.maxWidth >= 650) const SizedBox(width: 25),
                if (c.maxWidth >= 650) const _HeroOrbital(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'Your workspace, at a glance',
          style: TextStyle(
            color: _ink,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 15),
        LayoutBuilder(
          builder: (context, c) {
            final count = c.maxWidth < 540
                ? 1
                : c.maxWidth < 850
                ? 2
                : 3;
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: count,
              mainAxisSpacing: 13,
              crossAxisSpacing: 13,
              childAspectRatio: 2.45,
              children: const [
                _MetricCard(
                  icon: Icons.travel_explore_rounded,
                  value: 'AI-powered',
                  label: 'Research engine',
                  tint: _aqua,
                ),
                _MetricCard(
                  icon: Icons.fact_check_rounded,
                  value: 'Evidence-led',
                  label: 'Source-focused insights',
                  tint: _purple,
                ),
                _MetricCard(
                  icon: Icons.auto_stories_rounded,
                  value: 'Step by step',
                  label: 'Readable reports',
                  tint: Color(0xFFED9C45),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pick up where curiosity takes you',
                style: TextStyle(
                  color: _ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton(
              onPressed: onHistory,
              child: const Text('View research works →'),
            ),
          ],
        ),
        _ActionCard(
          icon: Icons.search_rounded,
          title: 'Have a question in mind?',
          subtitle: 'Start a focused research session and turn it into a clear report.',
          action: 'Start researching',
          onTap: onResearch,
        ),
        if (onOpenReport != null) ...[
          const SizedBox(height: 13),
          _ActionCard(
            icon: Icons.auto_stories_rounded,
            title: 'Continue with your latest report',
            subtitle: 'Open the report you were just exploring.',
            action: 'Open report',
            onTap: onOpenReport!,
          ),
        ],
      ],
    ),
  );
}

class ExpandedIfWide extends StatelessWidget {
  final bool isWide;
  final Widget child;
  const ExpandedIfWide({super.key, required this.isWide, required this.child});
  @override
  Widget build(BuildContext context) => isWide ? Expanded(child: child) : child;
}

class _HeroOrbital extends StatelessWidget {
  const _HeroOrbital();
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 260,
    height: 210,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: .18),
              width: 1.4,
            ),
          ),
        ),
        Container(
          width: 130,
          height: 130,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [_aqua, _purple]),
            boxShadow: [
              BoxShadow(color: _aqua.withValues(alpha: .3), blurRadius: 35),
            ],
          ),
          child: const Icon(
            Icons.psychology_alt_rounded,
            size: 65,
            color: _white,
          ),
        ),
        const Positioned(
          top: 15,
          right: 32,
          child: _OrbitChip(icon: Icons.search, text: 'Discover'),
        ),
        const Positioned(
          bottom: 18,
          left: 4,
          child: _OrbitChip(icon: Icons.verified, text: 'Verify'),
        ),
        const Positioned(
          bottom: 22,
          right: 0,
          child: _OrbitChip(icon: Icons.auto_awesome, text: 'Explain'),
        ),
      ],
    ),
  );
}

class _OrbitChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _OrbitChip({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white24),
    ),
    child: Row(
      children: [
        Icon(icon, size: 13, color: _aqua),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            color: _white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color tint;
  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.tint,
  });
  @override
  Widget build(BuildContext context) => _Panel(
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: tint.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: tint),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String action;
  final VoidCallback onTap;
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.action,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => _Panel(
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _lavender,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: _purple),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: _muted, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        FilledButton.tonal(onPressed: onTap, child: Text(action)),
      ],
    ),
  );
}

class ResearchScreen extends StatelessWidget {
  final TextEditingController controller;
  final String style;
  final ValueChanged<String> onStyle;
  final VoidCallback onSubmit;
  const ResearchScreen({
    super.key,
    required this.controller,
    required this.style,
    required this.onStyle,
    required this.onSubmit,
  });
  @override
  Widget build(BuildContext context) => _PageFrame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _PageHeading(
          eyebrow: 'RESEARCH STUDIO',
          title: 'What do you want to understand?',
          subtitle:
              'One thoughtful question is the start of a powerful discovery.',
        ),
        const SizedBox(height: 22),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR RESEARCH QUESTION',
                style: TextStyle(
                  color: _purple,
                  fontSize: 10,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                minLines: 5,
                maxLines: 8,
                style: const TextStyle(color: _ink, fontSize: 16),
                decoration: InputDecoration(
                  hintText:
                      'Example: How is AI changing early disease detection?',
                  hintStyle: const TextStyle(color: Color(0xFFAAA8BB)),
                  filled: true,
                  fillColor: _mist,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(18),
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'CHOOSE YOUR REPORT STYLE',
                style: TextStyle(
                  color: _purple,
                  fontSize: 10,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children:
                    [
                          'Detailed',
                          'Executive Brief',
                          'Analytical',
                          'Comparative',
                          'Conclusive',
                        ]
                        .map(
                          (v) => ChoiceChip(
                            label: Text(v),
                            selected: style == v,
                            onSelected: (_) => onStyle(v),
                            selectedColor: _lavender,
                            labelStyle: TextStyle(
                              color: style == v ? _purple : _muted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                        .toList(),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onSubmit,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Begin AI research'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _purple,
                    foregroundColor: _white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const _SectionHint(
          icon: Icons.lightbulb_outline_rounded,
          title: 'A strong question gets a stronger report',
          body: 'Be specific about the topic, audience, location, timeframe, or comparison you want explored.',
        ),
      ],
    ),
  );
}

class WorkflowScreen extends StatelessWidget {
  final int step;
  final String query;
  const WorkflowScreen({super.key, required this.step, required this.query});
  static const stages = [
    (
      'Understanding the question',
      'Turning your prompt into a focused research target.',
      Icons.center_focus_strong_rounded,
    ),
    (
      'Collecting web evidence',
      'Searching for relevant pages, facts, and source material.',
      Icons.travel_explore_rounded,
    ),
    (
      'Checking relevance',
      'Reviewing results and refining the search when evidence is weak.',
      Icons.fact_check_rounded,
    ),
    (
      'Extracting key findings',
      'Organizing five focused takeaways from the evidence.',
      Icons.toc_rounded,
    ),
    (
      'Building your report',
      'Shaping the findings into your selected report format.',
      Icons.auto_awesome_rounded,
    ),
    (
      'Building your report',
      'Organizing findings into clear, connected insights.',
      Icons.auto_awesome_rounded,
    ),
  ];
  @override
  Widget build(BuildContext context) => _PageFrame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _PageHeading(
          eyebrow: 'LIVE RESEARCH WORKFLOW',
          title: 'Your research is in motion.',
          subtitle: 'Here is the process your question moves through before the report is ready.',
        ),
        const SizedBox(height: 22),
        const _ResearchScanVisual(),
        const SizedBox(height: 18),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SmallLabel('CURRENT RESEARCH QUESTION'),
              const SizedBox(height: 8),
              Text(
                query,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 25),
              for (var i = 0; i < stages.length; i++)
                _WorkflowStage(
                  number: i + 1,
                  title: stages[i].$1,
                  detail: stages[i].$2,
                  icon: stages[i].$3,
                  active: step.clamp(0, stages.length - 1) == i,
                  done: step > i,
                  last: i == stages.length - 1,
                ),
              const SizedBox(height: 10),
              const Text(
                'Control flow: if evidence is weak, the agent refines the query and searches again (up to three attempts). Once evidence is relevant, it extracts five findings and synthesizes your report.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ResearchScanVisual extends StatefulWidget {
  const _ResearchScanVisual();
  @override
  State<_ResearchScanVisual> createState() => _ResearchScanVisualState();
}

class _ResearchScanVisualState extends State<_ResearchScanVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scan = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _scan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: Container(
      height: 236,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D1942), Color(0xFF36276F), Color(0xFF087E82)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            Positioned(
              right: -40,
              top: -75,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .045),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.radar_rounded,
                        color: Color(0xFF81E8DC),
                        size: 17,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'LIVE WEB DISCOVERY',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Spacer(),
                      _PulseIndicator(),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Scanning for useful evidence…',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Expanded(
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _ScanResultRow(
                                icon: Icons.public_rounded,
                                title: 'Source discovered',
                                detail: 'research · current context',
                                width: (box.maxWidth - 70)
                                    .clamp(150.0, 250.0)
                                    .toDouble(),
                              ),
                              const SizedBox(height: 7),
                              _ScanResultRow(
                                icon: Icons.article_outlined,
                                title: 'Evidence captured',
                                detail: 'findings · comparison · impact',
                                width: (box.maxWidth - 70)
                                    .clamp(150.0, 250.0)
                                    .toDouble(),
                              ),
                              const SizedBox(height: 7),
                              _ScanResultRow(
                                icon: Icons.check_circle_outline_rounded,
                                title: 'Relevance checked',
                                detail: 'signal kept · noise filtered',
                                width: (box.maxWidth - 70)
                                    .clamp(150.0, 250.0)
                                    .toDouble(),
                              ),
                            ],
                          ),
                        ),
                        AnimatedBuilder(
                          animation: _scan,
                          builder: (context, _) {
                            final maxLeft = (box.maxWidth - 105)
                                .clamp(20.0, box.maxWidth)
                                .toDouble();
                            final left =
                                24 +
                                maxLeft *
                                    Curves.easeInOut.transform(_scan.value);
                            return Positioned(
                              left: left,
                              top: 12 + 10 * math.sin(_scan.value * math.pi),
                              child: Container(
                                width: 77,
                                height: 77,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF91FAEA)
                                      .withValues(alpha: .13),
                                  border: Border.all(
                                    color: const Color(0xFF9DF8EE)
                                        .withValues(alpha: .88),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF8DF4E3)
                                          .withValues(alpha: .2),
                                      blurRadius: 20,
                                    ),
                                  ],
                                ),
                                child: const Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Icon(
                                      Icons.search_rounded,
                                      color: Color(0xFFB5FFF4),
                                      size: 42,
                                    ),
                                    Positioned(
                                      right: 4,
                                      bottom: 8,
                                      child: Icon(
                                        Icons.auto_awesome_rounded,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: AnimatedBuilder(
                      animation: _scan,
                      builder: (context, _) => LinearProgressIndicator(
                        value: .24 + _scan.value * .72,
                        minHeight: 4,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation(
                          Color(0xFF82F1E2),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PulseIndicator extends StatefulWidget {
  const _PulseIndicator();
  @override
  State<_PulseIndicator> createState() => _PulseIndicatorState();
}

class _PulseIndicatorState extends State<_PulseIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);
  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, _) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: .13)),
      ),
      child: Row(
        children: [
          Container(
            width: 6 + _pulse.value * 2,
            height: 6 + _pulse.value * 2,
            decoration: const BoxDecoration(
              color: Color(0xFF80F0E1),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'WORKING',
            style: TextStyle(
              color: Colors.white,
              fontSize: 8,
              fontWeight: FontWeight.w900,
              letterSpacing: .7,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ScanResultRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final double width;
  const _ScanResultRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.width,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: width,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white.withValues(alpha: .12)),
    ),
    child: Row(
      children: [
        Icon(icon, color: const Color(0xFF9DEDE4), size: 14),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white60, fontSize: 7),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _WorkflowStage extends StatelessWidget {
  final int number;
  final String title;
  final String detail;
  final IconData icon;
  final bool active;
  final bool done;
  final bool last;
  const _WorkflowStage({
    required this.number,
    required this.title,
    required this.detail,
    required this.icon,
    required this.active,
    required this.done,
    required this.last,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: done
                    ? _aqua.withValues(alpha: .15)
                    : active
                    ? _lavender
                    : _mist,
                shape: BoxShape.circle,
                border: Border.all(
                  color: done
                      ? _aqua
                      : active
                      ? _purple
                      : _line,
                  width: 1.5,
                ),
              ),
              child: Icon(
                done ? Icons.check_rounded : icon,
                color: done
                    ? _aquaDark
                    : active
                    ? _purple
                    : _muted,
                size: 20,
              ),
            ),
            if (!last)
              Container(width: 2, height: 40, color: done ? _aqua : _line),
          ],
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: active || done ? _ink : _muted,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (active) const _Tag(text: 'IN PROGRESS', color: _purple),
                    if (done) const _Tag(text: 'DONE', color: _aquaDark),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class ResearchWorksScreen extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>> onOpen;
  const ResearchWorksScreen({super.key, required this.onOpen});
  @override
  State<ResearchWorksScreen> createState() => _ResearchWorksScreenState();
}

class ExploreScreen extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>> onOpen;
  const ExploreScreen({super.key, required this.onOpen});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late Future<HistoryPageData> _feed;

  @override
  void initState() {
    super.initState();
    _feed = ApiService.getExplore();
  }

  void _refresh() => setState(() => _feed = ApiService.getExplore());

  @override
  Widget build(BuildContext context) => _PageFrame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _PageHeading(
          eyebrow: 'COMMUNITY DISCOVERIES',
          title: 'Explore research',
          subtitle: 'Ideas and findings shared by the Researchly community.',
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF9F8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD9F0ED)),
          ),
          child: const Row(
            children: [
              Icon(Icons.public_rounded, color: _aquaDark, size: 19),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Previously saved history is included here. New reports stay private until their authors choose to publish them. Your Research works library shows your own work.',
                  style: TextStyle(color: _ink, fontSize: 12, height: 1.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FutureBuilder<HistoryPageData>(
          future: _feed,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(45),
                  child: CircularProgressIndicator(color: _purple),
                ),
              );
            }
            if (snapshot.hasError) {
              return _SectionHint(
                icon: Icons.cloud_off_rounded,
                title: 'Explore is unavailable right now',
                body: snapshot.error.toString(),
              );
            }
            final items = snapshot.data?.items ?? const [];
            if (items.isEmpty) {
              return _SectionHint(
                icon: Icons.auto_awesome_rounded,
                title: 'The community board is waiting',
                body: 'When someone publishes a report, it will show up here as a discovery tile.',
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${snapshot.data?.total ?? items.length} reports in Explore',
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, box) {
                    final columns = box.maxWidth < 620
                        ? 1
                        : box.maxWidth < 980
                        ? 2
                        : 3;
                    return Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: items.map((raw) {
                        final item = raw is Map
                            ? raw
                            : const <String, dynamic>{};
                        final query =
                            item['query']?.toString() ?? 'Community research';
                        final report = item['report']?.toString() ?? '';
                        final highlights = _asList(item['highlights']);
                        final excerpt = highlights.isNotEmpty
                            ? highlights.first.toString()
                            : report
                                  .replaceAll(RegExp(r'[#*`>_]'), '')
                                  .replaceAll(RegExp(r'\s+'), ' ')
                                  .trim();
                        final style =
                            item['report_style']?.toString() ?? 'Research';
                        final date =
                            item['created_at']?.toString().split('T').first ??
                            '';
                        final sources = _asList(item['sources']);
                        return SizedBox(
                          width: columns == 1
                              ? box.maxWidth
                              : (box.maxWidth - (columns - 1) * 14) / columns,
                          child: InkWell(
                            onTap: () => widget.onOpen({
                              'id': item['id'],
                              'query': query,
                              'report_style': style,
                              'report': report,
                              'research_highlights': highlights,
                              'sources': sources,
                              'is_public': true,
                              'is_owner': false,
                            }),
                            borderRadius: BorderRadius.circular(19),
                            child: Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: _white,
                                borderRadius: BorderRadius.circular(19),
                                border: Border.all(color: _line),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x080E1230),
                                    blurRadius: 15,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [_aqua, _purple],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.auto_awesome_rounded,
                                          color: _white,
                                          size: 17,
                                        ),
                                      ),
                                      const SizedBox(width: 9),
                                      const Expanded(
                                        child: Text(
                                          'COMMUNITY RESEARCH',
                                          style: TextStyle(
                                            color: _muted,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: .8,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.public_rounded,
                                        color: _aquaDark,
                                        size: 17,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 15),
                                  Text(
                                    query,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: _ink,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 17,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  Text(
                                    excerpt.isEmpty
                                        ? 'Open this report to read the shared findings.'
                                        : excerpt,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: _muted,
                                      fontSize: 12,
                                      height: 1.55,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Wrap(
                                    spacing: 7,
                                    runSpacing: 7,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _lavender,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          style,
                                          style: const TextStyle(
                                            color: _purple,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEAF8F6),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          '${sources.length} sources',
                                          style: const TextStyle(
                                            color: _aquaDark,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.schedule_rounded,
                                        size: 13,
                                        color: _muted,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        date,
                                        style: const TextStyle(
                                          color: _muted,
                                          fontSize: 10,
                                        ),
                                      ),
                                      const Spacer(),
                                      const Text(
                                        'Read report',
                                        style: TextStyle(
                                          color: _purple,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 11,
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 13,
                                        color: _purple,
                                      ),
                                    ],
                                  ),
                                ],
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
          },
        ),
        const SizedBox(height: 22),
        Align(
          alignment: Alignment.center,
          child: TextButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Refresh community feed'),
          ),
        ),
      ],
    ),
  );
}

class _ResearchWorksScreenState extends State<ResearchWorksScreen> {
  int _offset = 0;
  HistoryPageData? _data;
  bool _loading = true;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await ApiService.getHistory(limit: 8, offset: _offset);
      if (mounted) {
        setState(() {
          _data = d;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => _PageFrame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _PageHeading(
          eyebrow: 'YOUR LIBRARY',
          title: 'Research works',
          subtitle: 'Every question you have explored, gathered in one place.',
        ),
        const SizedBox(height: 20),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(50),
              child: CircularProgressIndicator(color: _purple),
            ),
          )
        else if (_error != null)
          _SectionHint(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load your research',
            body: _error!,
          )
        else if (_data!.items.isEmpty)
          const _SectionHint(
            icon: Icons.folder_open_rounded,
            title: 'Your library is ready',
            body: 'Start a research session and your saved work will appear here.',
          )
        else ...[
          Row(
            children: [
              Text(
                '${_data!.total} saved reports',
                style: const TextStyle(
                  color: _muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth < 560
                  ? 1
                  : c.maxWidth < 900
                  ? 2
                  : 3;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _data!.items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 13,
                  mainAxisSpacing: 13,
                  childAspectRatio: cols == 1 ? 2.6 : 1.35,
                ),
                itemBuilder: (context, i) {
                  final item = _data!.items[i];
                  final entry = item is Map ? item : const <String, dynamic>{};
                  final query = entry['query']?.toString() ?? 'Research report';
                  final style = entry['report_style']?.toString() ?? 'Research';
                  final report = entry['report']?.toString() ?? '';
                  final savedHighlights = _asList(entry['highlights']);
                  final highlights = savedHighlights.isNotEmpty
                      ? savedHighlights
                      : _asList(entry['research_highlights']);
                  final sources = _asList(entry['sources']);
                  final date =
                      entry['created_at']?.toString().split('T').first ?? '';
                  return _ReportLibraryCard(
                    query: query,
                    style: style,
                    date: date,
                    onTap: () => widget.onOpen({
                      'id': entry['id'],
                      'is_owner': true,
                      'query': query,
                      'report_style': style,
                      'report': report,
                      'research_highlights': highlights,
                      'sources': sources,
                    }),
                  );
                },
              );
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _offset == 0
                    ? null
                    : () {
                        _offset = (_offset - 8).clamp(0, 100000).toInt();
                        _load();
                      },
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                '${(_offset ~/ 8) + 1}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              IconButton(
                onPressed: _offset + 8 >= _data!.total
                    ? null
                    : () {
                        _offset += 8;
                        _load();
                      },
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}

class _ReportLibraryCard extends StatelessWidget {
  final String query;
  final String style;
  final String date;
  final VoidCallback onTap;
  const _ReportLibraryCard({
    required this.query,
    required this.style,
    required this.date,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(19),
    child: _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _Tag(text: 'RESEARCH REPORT', color: _purple),
              const Spacer(),
              const Icon(Icons.north_east_rounded, color: _aquaDark, size: 18),
            ],
          ),
          const SizedBox(height: 15),
          Expanded(
            child: Text(
              query,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _ink,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                style,
                style: const TextStyle(
                  color: _purple,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(date, style: const TextStyle(color: _muted, fontSize: 10)),
            ],
          ),
        ],
      ),
    ),
  );
}

class ReportsEmptyScreen extends StatelessWidget {
  final VoidCallback onResearch;
  const ReportsEmptyScreen({super.key, required this.onResearch});
  @override
  Widget build(BuildContext context) => _PageFrame(
    child: Column(
      children: [
        const SizedBox(height: 80),
        const Icon(Icons.auto_stories_rounded, size: 65, color: _purple),
        const SizedBox(height: 18),
        const Text(
          'Your reports will live here',
          style: TextStyle(
            color: _ink,
            fontWeight: FontWeight.w900,
            fontSize: 24,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Run your first research session to create a report.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: onResearch,
          child: const Text('Start researching'),
        ),
      ],
    ),
  );
}

class ReportScreen extends StatefulWidget {
  final Map<String, dynamic> result;
  final VoidCallback onBack;
  const ReportScreen({super.key, required this.result, required this.onBack});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _controller = PageController();
  int _step = 0;
  bool _isPublic = false;
  bool _canManageVisibility = false;
  bool _savingVisibility = false;
  String? _recordId;

  @override
  void initState() {
    super.initState();
    _recordId = (widget.result['history_id'] ?? widget.result['id'])
        ?.toString();
    _isPublic = widget.result['is_public'] == true;
    _canManageVisibility =
        widget.result['is_owner'] == true ||
        widget.result['history_id'] != null;
  }

  List<String> get _cards {
    final h = _asList(widget.result['research_highlights'])
        .map((e) => e.toString())
        .where((e) => e.trim().isNotEmpty)
        .toList();
    final report = widget.result['report']?.toString() ?? '';
    final parts = <String>[];
    if (h.isNotEmpty) {
      parts.addAll(h);
    }
    if (parts.isEmpty && report.isNotEmpty) {
      final chunks = report
          .split(RegExp(r'(?=\n#{1,3}\\s)'))
          .where((e) => e.trim().isNotEmpty)
          .toList();
      parts.addAll(chunks);
    }
    if (parts.isEmpty) {
      parts.add(
        'The research report is ready. Open the full report below to explore the findings.',
      );
    }
    return parts;
  }

  String get _fullText =>
      'QUESTION\n${widget.result['query'] ?? ''}\n\n${widget.result['report'] ?? ''}\n\nSOURCES\n${_asList(widget.result['sources']).join('\n')}';
  Future<Uint8List> _pdfBytes() async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text(
            'Researchly | Research Report',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Research question: ${widget.result['query'] ?? ''}'),
          pw.SizedBox(height: 16),
          pw.Text(widget.result['report']?.toString() ?? 'No report content'),
          pw.SizedBox(height: 16),
          pw.Text(
            'Sources',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          ..._asList(widget.result['sources']).map(
            (s) =>
                pw.Text(s.toString(), style: const pw.TextStyle(fontSize: 9)),
          ),
        ],
      ),
    );
    return doc.save();
  }

  Future<void> _download() async {
    try {
      await Printing.layoutPdf(
        onLayout: (_) => _pdfBytes(),
        name: 'research-report.pdf',
      );
    } catch (e) {
      if (mounted) _message('PDF export failed: $e');
    }
  }

  Future<void> _share() async {
    try {
      await SharePlus.instance.share(
        ShareParams(title: 'Research report', text: _fullText),
      );
    } catch (e) {
      if (mounted) _message('Share failed: $e');
    }
  }

  void _message(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _setPublished(bool value) async {
    if (_recordId == null || _recordId!.isEmpty) {
      _message('This report is not saved to your research works yet.');
      return;
    }
    setState(() => _savingVisibility = true);
    try {
      await ApiService.setResearchPublished(id: _recordId!, isPublic: value);
      if (mounted) {
        setState(() => _isPublic = value);
        _message(value ? 'Published to Explore.' : 'Removed from Explore.');
      }
    } catch (error) {
      if (mounted) _message(error.toString());
    } finally {
      if (mounted) setState(() => _savingVisibility = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cards = _cards;
    final report = widget.result['report']?.toString() ?? '';
    return _PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TextButton.icon(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Research works'),
              ),
              const Spacer(),
              if (_recordId != null && _canManageVisibility)
                OutlinedButton.icon(
                  onPressed: _savingVisibility
                      ? null
                      : () => _setPublished(!_isPublic),
                  icon: _savingVisibility
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _isPublic
                              ? Icons.public_off_rounded
                              : Icons.public_rounded,
                        ),
                  label: Text(
                    _isPublic ? 'Remove from Explore' : 'Publish to Explore',
                  ),
                ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _share,
                icon: const Icon(Icons.share_outlined),
                label: const Text('Share'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _download,
                icon: const Icon(Icons.download_rounded),
                label: const Text('Download PDF'),
                style: FilledButton.styleFrom(backgroundColor: _purple),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const _SmallLabel('YOUR RESEARCH REPORT'),
          const SizedBox(height: 8),
          Text(
            widget.result['query']?.toString() ?? 'Research report',
            style: const TextStyle(
              color: _ink,
              fontWeight: FontWeight.w900,
              fontSize: 26,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_lavender, Color(0xFFE2FAF8)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: _purple),
                    const SizedBox(width: 8),
                    const Text(
                      'INSIGHTS, ONE STEP AT A TIME',
                      style: TextStyle(
                        color: _purple,
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_step + 1} / ${cards.length}',
                      style: const TextStyle(
                        color: _muted,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                SizedBox(
                  height: 205,
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: cards.length,
                    onPageChanged: (v) => setState(() => _step = v),
                    itemBuilder: (context, i) => AnimatedPadding(
                      duration: const Duration(milliseconds: 300),
                      padding: EdgeInsets.only(right: i == _step ? 0 : 12),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: _white,
                          borderRadius: BorderRadius.circular(17),
                          boxShadow: [
                            BoxShadow(
                              color: _purple.withValues(alpha: .07),
                              blurRadius: 18,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'INSIGHT ${i + 1}',
                              style: const TextStyle(
                                color: _aquaDark,
                                fontWeight: FontWeight.w900,
                                fontSize: 10,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: SingleChildScrollView(
                                child: Text(
                                  cards[i],
                                  style: const TextStyle(
                                    color: _ink,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    height: 1.55,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    IconButton(
                      onPressed: _step == 0
                          ? null
                          : () => _controller.previousPage(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOut,
                            ),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (_step + 1) / cards.length,
                        minHeight: 5,
                        borderRadius: BorderRadius.circular(9),
                        backgroundColor: Colors.white,
                        color: _purple,
                      ),
                    ),
                    IconButton(
                      onPressed: _step == cards.length - 1
                          ? null
                          : () => _controller.nextPage(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOut,
                            ),
                      icon: const Icon(Icons.arrow_forward_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Complete report',
            style: TextStyle(
              color: _ink,
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 10),
          _Panel(
            child: MarkdownBody(
              data: report.isEmpty ? 'No report content was returned.' : report,
              selectable: true,
              styleSheet: MarkdownStyleSheet(
                h1: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                ),
                h2: const TextStyle(
                  color: _purple,
                  fontWeight: FontWeight.w800,
                  fontSize: 19,
                ),
                p: const TextStyle(color: _ink, height: 1.65),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Sources & references',
            style: TextStyle(
              color: _ink,
              fontWeight: FontWeight.w900,
              fontSize: 19,
            ),
          ),
          const SizedBox(height: 10),
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _asList(widget.result['sources']).isEmpty
                  ? [
                      const Text(
                        'No source list was returned.',
                        style: TextStyle(color: _muted),
                      ),
                    ]
                  : _asList(widget.result['sources'])
                        .map(
                          (s) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: SelectableText(
                              s.toString(),
                              style: const TextStyle(
                                color: _purple,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        )
                        .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  const _PageHeading({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow,
        style: const TextStyle(
          color: _purple,
          fontSize: 10,
          letterSpacing: 1.6,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        title,
        style: const TextStyle(
          color: _ink,
          fontSize: 30,
          fontWeight: FontWeight.w900,
          letterSpacing: -1,
          height: 1.15,
        ),
      ),
      const SizedBox(height: 8),
      Text(subtitle, style: const TextStyle(color: _muted, fontSize: 14)),
    ],
  );
}

class _Panel extends StatelessWidget {
  final Widget child;
  const _Panel({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: _white,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: _line),
      boxShadow: const [
        BoxShadow(
          color: Color(0x080F1738),
          blurRadius: 18,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: child,
  );
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color;
  const _Tag({required this.text, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .10),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 9,
        fontWeight: FontWeight.w900,
        letterSpacing: .7,
      ),
    ),
  );
}

class _SectionHint extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const _SectionHint({
    required this.icon,
    required this.title,
    required this.body,
  });
  @override
  Widget build(BuildContext context) => _Panel(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _purple, size: 25),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(body, style: const TextStyle(color: _muted, fontSize: 12)),
            ],
          ),
        ),
      ],
    ),
  );
}
