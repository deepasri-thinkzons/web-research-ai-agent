import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;

import 'services/api_service.dart';

// Flow: landing page -> research API -> report page; history API -> saved report page.
List<dynamic> _asList(Object? value) => value is List ? value : const [];

void main() {
  runApp(const ResearchAgentApp());
}

const Color _canvas = Color(0xFFF4FBFC);
const Color _surface = Color(0xFFFFFFFF);
const Color _surfaceRaised = Color(0xFFEAF8F8);
const Color _border = Color(0xFFCEE7E9);
const Color _blue = Color(0xFF0EA5A8);
const Color _blueLight = Color(0xFF22D3EE);
const Color _purple = Color(0xFF8B5CF6);
const Color _emerald = Color(0xFF10B981);
const Color _white = Color(0xFF172033);
const Color _muted = Color(0xFF64748B);

class ResearchAgentApp extends StatelessWidget {
  const ResearchAgentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Research Agent',
      // flutter_markdown still uses the framework Material types internally.
      // ignore: deprecated_member_use
      builder: (context, child) => MaterialUiCompatibilityBridge(
        child: child ?? const SizedBox.shrink(),
      ),
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: _canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _blue,
          brightness: Brightness.light,
          surface: _surface,
        ),
        useMaterial3: true,
        fontFamily: 'Segoe UI',
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: _white),
          bodyLarge: TextStyle(color: _white),
        ),
      ),
      home: const ResearchLandingPage(),
    );
  }
}

class ResearchLandingPage extends StatefulWidget {
  const ResearchLandingPage({super.key});

  @override
  State<ResearchLandingPage> createState() => _ResearchLandingPageState();
}

class _ResearchLandingPageState extends State<ResearchLandingPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _promptController = TextEditingController();
  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _howItWorksKey = GlobalKey();
  final GlobalKey _whoItsForKey = GlobalKey();
  final GlobalKey _architectureKey = GlobalKey();

  String _reportStyle = 'Conclusive';
  bool _submitting = false;
  int _mobileNavigationIndex = 0;
  Offset? _cursorPosition;

  static const _topics = [
    (
      'Agriculture Analytics',
      'Which dashboard visualizations help farmers make faster intervention decisions without geospatial overwhelm?',
    ),
    (
      'EV Battery Strategy',
      'Compare solid-state vs. sodium-ion EV battery supply chains in 2026',
    ),
    (
      'Manufacturing AI',
      'How do edge-deployed vision models reduce defect rates in PCB manufacturing?',
    ),
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final context = key.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
      alignment: 0.08,
    );
  }

  Future<void> _submitResearch() async {
    final query = _promptController.text.trim();
    if (query.length < 3) {
      _showMessage('Enter a research question first.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final result = await ApiService.runResearch(
        query: query,
        reportStyle: _reportStyle,
      );
      if (!mounted) return;
      ResearchResultStore.result = result;
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ReportPage(result: result)),
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _surfaceRaised,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 900;
        final scaffold = Scaffold(
          body: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _HeaderDelegate(
                  compact: compact,
                  onHowItWorks: () => _scrollTo(_howItWorksKey),
                  onWhoItsFor: () => _scrollTo(_whoItsForKey),
                  onArchitecture: () => _scrollTo(_architectureKey),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  key: _heroKey,
                  child: _HeroSection(
                    controller: _promptController,
                    reportStyle: _reportStyle,
                    submitting: _submitting,
                    topics: _topics,
                    onStyleChanged: (value) =>
                        setState(() => _reportStyle = value),
                    onTopicSelected: (topic) {
                      _promptController.text = topic.$2;
                      _promptController.selection = TextSelection.collapsed(
                        offset: topic.$2.length,
                      );
                    },
                    onSubmit: _submitResearch,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  key: _howItWorksKey,
                  child: const _HowItWorksSection(),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  key: _whoItsForKey,
                  child: const _WhoItsForSection(),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  key: _architectureKey,
                  child: const _ArchitectureSection(),
                ),
              ),
              SliverToBoxAdapter(
                child: _ClosingSection(onStart: () => _scrollTo(_heroKey)),
              ),
              SliverToBoxAdapter(
                child: _Footer(
                  onHome: () => _scrollController.animateTo(
                    0,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                  ),
                  onResearch: () => _scrollTo(_heroKey),
                  onAbout: () => _scrollTo(_whoItsForKey),
                  onHistory: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const HistoryPage(),
                    ),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: compact
              ? _MobileNavigation(
                  selectedIndex: _mobileNavigationIndex,
                  onDestinationSelected: (index) {
                    setState(() => _mobileNavigationIndex = index);
                    switch (index) {
                      case 0:
                        _scrollController.animateTo(
                          0,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOut,
                        );
                        break;
                      case 1:
                        _scrollTo(_heroKey);
                        break;
                      case 2:
                        _scrollTo(_howItWorksKey);
                        break;
                      case 3:
                        _scrollTo(_architectureKey);
                        break;
                    }
                  },
                )
              : null,
        );
        return MouseRegion(
          onHover: (event) {
            if (_cursorPosition == event.localPosition) return;
            setState(() => _cursorPosition = event.localPosition);
          },
          onExit: (_) {
            if (_cursorPosition != null) {
              setState(() => _cursorPosition = null);
            }
          },
          child: Stack(
            children: [
              scaffold,
              if (_cursorPosition != null)
                IgnorePointer(
                  child: Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 90),
                        curve: Curves.easeOut,
                        left: _cursorPosition!.dx - 72,
                        top: _cursorPosition!.dy - 72,
                        child: Container(
                          width: 144,
                          height: 144,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                _blueLight.withValues(alpha: 0.15),
                                _purple.withValues(alpha: 0.07),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 45),
                        curve: Curves.easeOut,
                        left: _cursorPosition!.dx - 7,
                        top: _cursorPosition!.dy - 7,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _white.withValues(alpha: 0.75),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: _blue.withValues(alpha: 0.35),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  final bool compact;
  final VoidCallback onHowItWorks;
  final VoidCallback onWhoItsFor;
  final VoidCallback onArchitecture;

  const _HeaderDelegate({
    required this.compact,
    required this.onHowItWorks,
    required this.onWhoItsFor,
    required this.onArchitecture,
  });

  @override
  double get minExtent => compact ? 68 : 76;

  @override
  double get maxExtent => minExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: _canvas.withValues(alpha: 0.96),
      padding: EdgeInsets.symmetric(horizontal: compact ? 18 : 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Row(
            children: [
              const _Brand(),
              const Spacer(),
              if (!compact) ...[
                _HeaderLink('How it works', onHowItWorks),
                _HeaderLink("Who it's for", onWhoItsFor),
                _HeaderLink('Architecture', onArchitecture),
                _HeaderLink('History', () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const HistoryPage(),
                    ),
                  );
                }),
                const SizedBox(width: 18),
                const _StatusPill(),
                const SizedBox(width: 12),
              ],
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: _border),
                ),
                child: const Icon(Icons.tune_rounded, size: 18, color: _muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _HeaderDelegate oldDelegate) =>
      compact != oldDelegate.compact;
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: _blue.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _blue.withValues(alpha: 0.45)),
          ),
          child: const Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.hub_outlined, color: _blueLight, size: 18),
              Positioned(
                top: 7,
                right: 7,
                child: CircleAvatar(radius: 2, backgroundColor: _emerald),
              ),
            ],
          ),
        ),
        const SizedBox(width: 11),
        const Text(
          'Research Agent',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ],
    );
  }
}

class _HeaderLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _HeaderLink(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: _muted,
        padding: const EdgeInsets.symmetric(horizontal: 13),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13)),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: _emerald.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _emerald.withValues(alpha: 0.24)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 3, backgroundColor: _emerald),
          SizedBox(width: 7),
          Text(
            'API Connected',
            style: TextStyle(
              color: _emerald,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final TextEditingController controller;
  final String reportStyle;
  final bool submitting;
  final List<(String, String)> topics;
  final ValueChanged<String> onStyleChanged;
  final ValueChanged<(String, String)> onTopicSelected;
  final VoidCallback onSubmit;

  const _HeroSection({
    required this.controller,
    required this.reportStyle,
    required this.submitting,
    required this.topics,
    required this.onStyleChanged,
    required this.onTopicSelected,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE9FDFC), Color(0xFFF2EFFC), Color(0xFFF9FBFF)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -90,
            top: 50,
            child: _DecorativeOrb(
              size: 270,
              color: _purple.withValues(alpha: 0.10),
            ),
          ),
          Positioned(
            left: -70,
            bottom: 100,
            child: _DecorativeOrb(
              size: 220,
              color: _blue.withValues(alpha: 0.10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 82, 20, 96),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1140),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final stacked = constraints.maxWidth < 900;
                    final heroCopy = Column(
                      crossAxisAlignment: stacked
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _surface,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: _border),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x140F766E),
                                blurRadius: 20,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                size: 15,
                                color: _purple,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'SMARTER RESEARCH, CLEARER ANSWERS',
                                style: TextStyle(
                                  color: _purple,
                                  fontSize: 10,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Turn complex questions into clear answers.',
                          textAlign: stacked
                              ? TextAlign.center
                              : TextAlign.left,
                          style: TextStyle(
                            fontSize: stacked ? 40 : 54,
                            height: 1.05,
                            letterSpacing: -2,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [_purple, _blue, _blueLight],
                          ).createShader(bounds),
                          child: Text(
                            'Research, visualized.',
                            textAlign: stacked
                                ? TextAlign.center
                                : TextAlign.left,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: stacked ? 40 : 54,
                              height: 1.05,
                              letterSpacing: -2,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Ask one question. We search trusted sources, verify the evidence, and turn it into a focused report you can understand.',
                          textAlign: stacked
                              ? TextAlign.center
                              : TextAlign.left,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 17,
                            height: 1.65,
                          ),
                        ),
                        const SizedBox(height: 26),
                        Wrap(
                          alignment: stacked
                              ? WrapAlignment.center
                              : WrapAlignment.start,
                          spacing: 18,
                          runSpacing: 10,
                          children: const [
                            _HeroBenefit(
                              icon: Icons.verified_rounded,
                              label: 'Source-grounded',
                            ),
                            _HeroBenefit(
                              icon: Icons.bolt_rounded,
                              label: 'Fast synthesis',
                            ),
                            _HeroBenefit(
                              icon: Icons.visibility_rounded,
                              label: 'Easy to read',
                            ),
                          ],
                        ),
                      ],
                    );
                    final preview = const _ResearchPreview();
                    final topContent = stacked
                        ? Column(
                            children: [
                              heroCopy,
                              const SizedBox(height: 44),
                              preview,
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(flex: 6, child: heroCopy),
                              const SizedBox(width: 54),
                              Expanded(flex: 5, child: preview),
                            ],
                          );
                    return Column(
                      children: [
                        topContent,
                        const SizedBox(height: 54),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: _surface.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: _border),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x1A4338CA),
                                blurRadius: 42,
                                offset: Offset(0, 18),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              TextField(
                                controller: controller,
                                minLines: 4,
                                maxLines: 8,
                                decoration: const InputDecoration(
                                  hintText:
                                      'What would you like to understand?',
                                  hintStyle: TextStyle(color: _muted),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.all(10),
                                ),
                              ),
                              const Divider(color: _border, height: 24),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final compact = constraints.maxWidth < 560;
                                  final selector = _ReportStyleSelector(
                                    value: reportStyle,
                                    onChanged: onStyleChanged,
                                  );
                                  final submit = FilledButton(
                                    onPressed: submitting ? null : onSubmit,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _purple,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 28,
                                        vertical: 18,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: submitting
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'Start research',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              SizedBox(width: 8),
                                              Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 18,
                                              ),
                                            ],
                                          ),
                                  );
                                  if (compact) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        selector,
                                        const SizedBox(height: 12),
                                        submit,
                                      ],
                                    );
                                  }
                                  return Row(
                                    children: [
                                      selector,
                                      const Spacer(),
                                      submit,
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Try one of these ideas',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: topics
                              .map(
                                (topic) => _TopicChip(
                                  topic: topic,
                                  onTap: () => onTopicSelected(topic),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorativeOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _DecorativeOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(color: color, blurRadius: size / 2, spreadRadius: size / 8),
        ],
      ),
    );
  }
}

class _HeroBenefit extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroBenefit({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: _emerald.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 14, color: _emerald),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: _white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ResearchPreview extends StatelessWidget {
  const _ResearchPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 430,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF111827), Color(0xFF2E1065), Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D4338CA),
            blurRadius: 48,
            offset: Offset(0, 24),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  for (final color in [
                    Color(0xFFEF4444),
                    Color(0xFFF59E0B),
                    Color(0xFF10B981),
                  ])
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _emerald.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'LIVE',
                      style: TextStyle(
                        color: Color(0xFF6EE7B7),
                        fontSize: 9,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Evidence map',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Cross-source signal analysis',
                style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 11),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: CustomPaint(
                    painter: _EvidenceGraphPainter(),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: _emerald,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      '12 trusted sources analyzed',
                      style: TextStyle(
                        color: Color(0xFFE2E8F0),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '94%',
                    style: TextStyle(
                      color: _blueLight.withValues(alpha: 0.95),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            right: -10,
            top: 82,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.hub_rounded, size: 16, color: _purple),
                  SizedBox(width: 7),
                  Text(
                    'Facts connected',
                    style: TextStyle(
                      color: _white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: -8,
            bottom: 70,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: _border),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome_rounded, size: 16, color: _blue),
                  SizedBox(width: 7),
                  Text(
                    'Answer synthesized',
                    style: TextStyle(
                      color: _white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EvidenceGraphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    for (var index = 1; index < 6; index++) {
      final x = size.width * index / 6;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var index = 1; index < 5; index++) {
      final y = size.height * index / 5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final paths = [
      (Color(0xFF22D3EE), 0.68, 22.0),
      (Color(0xFFA78BFA), 0.48, 48.0),
      (Color(0xFFEC4899), 0.30, 78.0),
    ];
    for (final (color, amplitude, phase) in paths) {
      final path = Path()..moveTo(0, size.height * 0.72);
      for (var x = 0.0; x <= size.width; x += 6) {
        final normalized = x / size.width;
        final y =
            size.height * (0.55 + amplitude * 0.18) +
            (size.height * 0.18) *
                (0.5 * (1 + (normalized * 5 * 3.14159 + phase / 10).sin()));
        path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

extension on double {
  double sin() => math.sin(this);
}

class _ReportStyleSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _ReportStyleSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      initialValue: value,
      onSelected: onChanged,
      position: PopupMenuPosition.over,
      color: _surfaceRaised,
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'Conclusive', child: Text('Conclusive')),
        PopupMenuItem(value: 'Comparative', child: Text('Comparative')),
        PopupMenuItem(value: 'Executive Brief', child: Text('Executive Brief')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: _surfaceRaised,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'REPORT STYLE:',
              style: TextStyle(
                color: _muted,
                fontSize: 10,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              value.toUpperCase(),
              style: const TextStyle(
                color: _blueLight,
                fontSize: 10,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 5),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: _muted,
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  final (String, String) topic;
  final VoidCallback onTap;

  const _TopicChip({required this.topic, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 250),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.topic_rounded, size: 14, color: _blueLight),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                topic.$1,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HowItWorksSection extends StatefulWidget {
  const _HowItWorksSection();

  @override
  State<_HowItWorksSection> createState() => _HowItWorksSectionState();
}

class _HowItWorksSectionState extends State<_HowItWorksSection> {
  double _progress = 0;
  final GlobalKey _sectionKey = GlobalKey();

  void _updateProgress(ScrollNotification notification) {
    final context = _sectionKey.currentContext;
    if (context == null) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final viewportHeight = notification.metrics.viewportDimension;
    final top = box.localToGlobal(Offset.zero).dy;
    final nextProgress =
        ((viewportHeight - top) / (viewportHeight + box.size.height)).clamp(
          0.0,
          1.0,
        );
    if ((nextProgress - _progress).abs() < 0.01) return;
    setState(() => _progress = nextProgress);
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        _updateProgress(notification);
        return false;
      },
      child: Container(
        key: _sectionKey,
        child: _Section(
          eyebrow: 'HOW IT WORKS',
          title: 'From question to clarity',
          subtitle: 'Follow the process as it fills in with your scroll.',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 760;
              const steps = [
                (
                  '01',
                  'Ask',
                  'Describe the question you want answered.',
                  Icons.chat_bubble_outline_rounded,
                ),
                (
                  '02',
                  'Investigate',
                  'We find, read, and compare trusted evidence.',
                  Icons.travel_explore_rounded,
                ),
                (
                  '03',
                  'Understand',
                  'Facts become a concise report with clear highlights.',
                  Icons.auto_awesome_rounded,
                ),
              ];
              return Column(
                children: [
                  _FlowProgress(progress: _progress, compact: compact),
                  const SizedBox(height: 26),
                  if (compact)
                    Column(
                      children: [
                        for (var index = 0; index < steps.length; index++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _StepCard(
                              number: steps[index].$1,
                              title: steps[index].$2,
                              description: steps[index].$3,
                              icon: steps[index].$4,
                              active: _progress >= index / 2,
                            ),
                          ),
                      ],
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var index = 0; index < steps.length; index++)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: index == steps.length - 1 ? 0 : 14,
                              ),
                              child: _StepCard(
                                number: steps[index].$1,
                                title: steps[index].$2,
                                description: steps[index].$3,
                                icon: steps[index].$4,
                                active: _progress >= index / 2,
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FlowProgress extends StatelessWidget {
  final double progress;
  final bool compact;

  const _FlowProgress({required this.progress, required this.compact});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: compact ? 8 : 10,
          decoration: BoxDecoration(
            color: _border,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            width: constraints.maxWidth * progress,
            constraints: BoxConstraints(minWidth: progress == 0 ? 0 : 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_purple, _blue, _blueLight],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      },
    );
  }
}

class _StepCard extends StatelessWidget {
  final String number;
  final String title;
  final String description;
  final IconData icon;
  final bool active;

  const _StepCard({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      height: 210,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: active ? _surface : _surface.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: active ? _blue.withValues(alpha: 0.45) : _border,
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: _blue.withValues(alpha: 0.12),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
              ]
            : const [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                number,
                style: TextStyle(
                  color: active ? _blueLight : _muted,
                  fontSize: 31,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const Spacer(),
              Icon(icon, color: active ? _purple : _muted, size: 24),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(color: _muted, height: 1.55, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _WhoItsForSection extends StatelessWidget {
  const _WhoItsForSection();

  @override
  Widget build(BuildContext context) {
    final personas = [
      (
        Icons.agriculture_outlined,
        'AgTech & Field Analysts',
        'Turn dense NDVI, geospatial, and sensor literature into clear intervention frameworks.',
        'Field intelligence',
      ),
      (
        Icons.query_stats_outlined,
        'Product & Strategy Teams',
        'Synthesize market landscapes, user workflows, and competitive benchmarks fast.',
        'Market clarity',
      ),
      (
        Icons.science_outlined,
        'Academic & Technical Researchers',
        'Automate cross-source evidence gathering and structured literature synthesis.',
        'Evidence synthesis',
      ),
      (
        Icons.insights_outlined,
        'Consultants & Decision Makers',
        'Get conclusive answers without sifting through dozens of raw tabs and PDFs.',
        'Decision support',
      ),
    ];

    return _Section(
      eyebrow: 'WHO IT IS FOR',
      title: 'Built around your role',
      subtitle: 'Choose a role to see how the research workflow fits your day.',
      usageCloud: const _UseCasesCloud(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 560
              ? 1
              : constraints.maxWidth < 900
              ? 2
              : 4;
          final width = (constraints.maxWidth - (columns - 1) * 14) / columns;
          return Wrap(
            spacing: 14,
            runSpacing: 14,
            children: personas
                .map(
                  (persona) => SizedBox(
                    width: width,
                    child: _PersonaCard(
                      icon: persona.$1,
                      title: persona.$2,
                      description: persona.$3,
                      tag: persona.$4,
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}

class _PersonaCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final String tag;

  const _PersonaCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.tag,
  });

  @override
  State<_PersonaCard> createState() => _PersonaCardState();
}

class _PersonaCardState extends State<_PersonaCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 245,
        padding: const EdgeInsets.all(22),
        transform: _hovered
            ? (Matrix4.identity()..translateByDouble(0, -8, 0, 1))
            : Matrix4.identity(),
        decoration: BoxDecoration(
          gradient: _hovered
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFFFFF), Color(0xFFEAFBFA)],
                )
              : null,
          color: _hovered ? null : _surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _hovered ? _blue.withValues(alpha: 0.55) : _border,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: _blue.withValues(alpha: 0.16),
                    blurRadius: 30,
                    offset: const Offset(0, 16),
                  ),
                ]
              : const [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _hovered
                    ? _purple.withValues(alpha: 0.14)
                    : _blue.withValues(alpha: 0.11),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                widget.icon,
                color: _hovered ? _purple : _blueLight,
                size: 23,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              widget.title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 9),
            Text(
              widget.description,
              style: const TextStyle(color: _muted, height: 1.5, fontSize: 12),
            ),
            const Spacer(),
            Text(
              widget.tag.toUpperCase(),
              style: TextStyle(
                color: _hovered ? _purple : _blue,
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UseCasesCloud extends StatefulWidget {
  const _UseCasesCloud();

  @override
  State<_UseCasesCloud> createState() => _UseCasesCloudState();
}

class _UseCasesCloudState extends State<_UseCasesCloud> {
  int _selected = 0;

  static const _uses = [
    (
      'Compare options',
      'Evaluate alternatives using consistent evidence and trade-offs.',
      Icons.compare_arrows_rounded,
    ),
    (
      'Plan a project',
      'Turn a broad idea into a researched roadmap and key decisions.',
      Icons.route_rounded,
    ),
    (
      'Learn a topic',
      'Build a clear explanation from reliable sources at your pace.',
      Icons.school_rounded,
    ),
    (
      'Prepare a brief',
      'Create a focused summary for a meeting, report, or presentation.',
      Icons.description_rounded,
    ),
    (
      'Validate a claim',
      'Check important statements across multiple trusted sources.',
      Icons.fact_check_rounded,
    ),
    (
      'Explore a market',
      'Understand trends, competitors, risks, and opportunities.',
      Icons.insights_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 28),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF111827), Color(0xFF312E81)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 760;
          final cloud = Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var index = 0; index < _uses.length; index++)
                MouseRegion(
                  onEnter: (_) => setState(() => _selected = index),
                  child: GestureDetector(
                    onTap: () => setState(() => _selected = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _selected == index
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: _selected == index
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Text(
                        _uses[index].$1,
                        style: TextStyle(
                          color: _selected == index ? _purple : Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
          final details = AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Row(
              key: ValueKey(_selected),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _blueLight.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_uses[_selected].$3, color: _blueLight, size: 21),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _uses[_selected].$1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _uses[_selected].$2,
                        style: const TextStyle(
                          color: Color(0xFFCBD5E1),
                          height: 1.45,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
          if (compact) {
            return Column(
              children: [cloud, const SizedBox(height: 22), details],
            );
          }
          return Row(
            children: [
              Expanded(flex: 6, child: cloud),
              const SizedBox(width: 30),
              Expanded(flex: 4, child: details),
            ],
          );
        },
      ),
    );
  }
}

class _ArchitectureSection extends StatelessWidget {
  const _ArchitectureSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      eyebrow: 'SEE HOW IT WORKS',
      title: 'Inside the research helper',
      subtitle: 'Follow the simple journey from a question to a clear answer.',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 760 ? 1 : 2;
          final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: width,
                child: const _ArchitectureCard(
                  index: '01',
                  title: 'Our Helpful Tools',
                  eyebrow: 'WHAT WE USE',
                  description:
                      'We use search, page reading, and AI to work together.',
                  preview: _ToolNetworkPreview(),
                ),
              ),
              SizedBox(
                width: width,
                child: const _ArchitectureCard(
                  index: '02',
                  title: 'How We Read Web Pages',
                  eyebrow: 'HOW WE FIND FACTS',
                  description: 'We remove ads and clutter, then keep the most helpful facts.',
                  preview: _ScrapingPreview(),
                ),
              ),
              SizedBox(
                width: width,
                child: const _ArchitectureCard(
                  index: '03',
                  title: 'How the Helper Thinks',
                  eyebrow: 'HOW IT SOLVES THE QUESTION',
                  description: 'It breaks the question into parts, checks facts, and explains the answer.',
                  preview: _AgentLoopPreview(),
                ),
              ),
              SizedBox(
                width: width,
                child: const _ArchitectureCard(
                  index: '04',
                  title: 'How Your Report Is Made',
                  eyebrow: 'HOW THE ANSWER IS WRITTEN',
                  description: 'The facts are arranged into easy-to-read numbered points.',
                  preview: _ReportPreview(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ArchitectureCard extends StatelessWidget {
  final String index;
  final String title;
  final String eyebrow;
  final String description;
  final Widget preview;

  const _ArchitectureCard({
    required this.index,
    required this.title,
    required this.eyebrow,
    required this.description,
    required this.preview,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 500,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                index,
                style: const TextStyle(
                  color: _blueLight,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                eyebrow,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 10,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(color: _muted, height: 1.45, fontSize: 12),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Container(
                width: double.infinity,
                color: const Color(0xFF0A1020),
                padding: const EdgeInsets.all(14),
                // To use an asset GIF, replace `preview` with
                // `Image.asset('assets/workflow.gif', fit: BoxFit.cover)`.
                child: preview,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

abstract class _LoopingPreview extends StatefulWidget {
  const _LoopingPreview();
}

abstract class _LoopingPreviewState<T extends _LoopingPreview> extends State<T>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

class _ToolNetworkPreview extends _LoopingPreview {
  const _ToolNetworkPreview();

  @override
  State<_ToolNetworkPreview> createState() => _ToolNetworkPreviewState();
}

class _ToolNetworkPreviewState
    extends _LoopingPreviewState<_ToolNetworkPreview> {
  @override
  Widget build(BuildContext context) {
    const nodes = [
      ('Live Web Search', Icons.travel_explore),
      ('DOM Scraper', Icons.code_rounded),
      ('Knowledge Parser', Icons.schema_rounded),
      ('Synthesis LLM', Icons.auto_awesome_rounded),
    ];

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final pulse = controller.value * 2 * math.pi;
        return Stack(
          children: [
            for (var i = 0; i < nodes.length; i++)
              Positioned(
                left: i.isEven ? 0 : null,
                right: i.isOdd ? 0 : null,
                top: 20 + i * 60,
                child: _ToolNode(
                  label: nodes[i].$1,
                  icon: nodes[i].$2,
                  active: ((controller.value * 4).floor() % 4) == i,
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              top: 107,
              child: Center(
                child: Container(
                  width: 94,
                  height: 94,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _blue.withValues(alpha: 0.12),
                    border: Border.all(
                      color: _blue.withValues(
                        alpha: 0.4 + (0.3 * (1 + math.sin(pulse)) / 2),
                      ),
                      width: 2,
                    ),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.hub_outlined, color: _blueLight),
                      SizedBox(height: 4),
                      Text(
                        'Research\nAgent',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 18,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: _emerald.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _emerald.withValues(alpha: 0.3)),
                ),
                child: const Text(
                  '● API Connected',
                  style: TextStyle(
                    color: _emerald,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ToolNode extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;

  const _ToolNode({
    required this.label,
    required this.icon,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      width: 128,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: active ? _blue.withValues(alpha: 0.13) : _surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: active ? _blueLight : _border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: active ? _blueLight : _muted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: active ? _white : _muted,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScrapingPreview extends _LoopingPreview {
  const _ScrapingPreview();

  @override
  State<_ScrapingPreview> createState() => _ScrapingPreviewState();
}

class _ScrapingPreviewState extends _LoopingPreviewState<_ScrapingPreview> {
  static const _lines = [
    '> discover_sources("EV battery")',
    '<div class="noise">advertisement...</div>',
    '> remove_boilerplate()',
    'Clean text: supply chain capacity...',
    '> chunk_text(tokens=512)',
    '[evidence] 2026 production forecast',
    '> score_relevance()  0.94',
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final offset = (controller.value * _lines.length).floor();
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF070D19),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _border),
          ),
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  for (final color in [
                    Color(0xFFEF4444),
                    Color(0xFFF59E0B),
                    Color(0xFF10B981),
                  ])
                    Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.only(right: 5),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  const Spacer(),
                  const Text(
                    'scraper.log',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 9,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < 7; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _lines[(i + offset) % _lines.length],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: i == 3 || i == 6 ? _blueLight : _muted,
                      fontSize: 9,
                      height: 1.25,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              const Spacer(),
              LinearProgressIndicator(
                value: controller.value,
                minHeight: 3,
                color: _blue,
                backgroundColor: _border,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AgentLoopPreview extends _LoopingPreview {
  const _AgentLoopPreview();

  @override
  State<_AgentLoopPreview> createState() => _AgentLoopPreviewState();
}

class _AgentLoopPreviewState extends _LoopingPreviewState<_AgentLoopPreview> {
  static const _stages = [
    'Decompose Query',
    'Fetch & Scrape',
    'Cross-Verify',
    'Synthesize',
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final active = (controller.value * _stages.length).floor();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AGENT REASONING LOOP',
              style: TextStyle(
                color: _muted,
                fontSize: 9,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            for (var i = 0; i < _stages.length; i++) ...[
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: i == active ? _blue.withValues(alpha: 0.16) : _surface,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: i == active ? _blueLight : _border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: i <= active
                            ? _blue.withValues(alpha: 0.16)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i <= active ? _blueLight : _muted,
                        ),
                      ),
                      child: Icon(
                        i < active
                            ? Icons.check_rounded
                            : Icons.circle_outlined,
                        size: 12,
                        color: i <= active ? _blueLight : _muted,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _stages[i],
                      style: TextStyle(
                        color: i == active ? _white : _muted,
                        fontSize: 11,
                        fontWeight: i == active
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (i < _stages.length - 1)
                Container(
                  width: 1,
                  height: 11,
                  margin: const EdgeInsets.only(left: 22),
                  color: i < active ? _blue : _border,
                ),
            ],
            const Spacer(),
            LinearProgressIndicator(
              value: controller.value,
              minHeight: 4,
              color: _blue,
              backgroundColor: _border,
            ),
          ],
        );
      },
    );
  }
}

class _ReportPreview extends _LoopingPreview {
  const _ReportPreview();

  @override
  State<_ReportPreview> createState() => _ReportPreviewState();
}

class _ReportPreviewState extends _LoopingPreviewState<_ReportPreview> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final visible = (controller.value * 4).floor();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: _blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'RESEARCH QUESTION',
                style: TextStyle(
                  color: _blueLight,
                  fontSize: 8,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 11),
            Container(
              height: 9,
              width: 190,
              decoration: BoxDecoration(
                color: _muted.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 9,
              width: 145,
              decoration: BoxDecoration(
                color: _muted.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'RESEARCH HIGHLIGHTS',
              style: TextStyle(
                color: _muted,
                fontSize: 8,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < 3; i++)
              AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: visible > i ? 1 : 0,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _HighlightRow(
                    number: '${i + 1}'.padLeft(2, '0'),
                    text: i == 0
                        ? 'Evidence supports a clear intervention'
                        : i == 1
                        ? 'Cross-source findings converge'
                        : 'Decision implications are conclusive',
                  ),
                ),
              ),
            const Spacer(),
            Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 13,
                  color: _emerald,
                ),
                const SizedBox(width: 7),
                Text(
                  visible >= 3 ? 'Final render complete' : 'Synthesizing...',
                  style: const TextStyle(
                    color: _emerald,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _HighlightRow extends StatelessWidget {
  final String number;
  final String text;

  const _HighlightRow({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: const TextStyle(
              color: _blueLight,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: _muted, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClosingSection extends StatelessWidget {
  final VoidCallback onStart;

  const _ClosingSection({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 80),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 38),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE0F7F7), Color(0xFFF1EBFF)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _border),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stacked = constraints.maxWidth < 650;
                final text = Column(
                  crossAxisAlignment: stacked
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ready to learn something new?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ask a question and let the helper find and explain the facts.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _muted),
                    ),
                  ],
                );
                final button = FilledButton.icon(
                  onPressed: onStart,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Start Learning'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 17,
                    ),
                  ),
                );
                if (stacked) {
                  return Column(
                    children: [text, const SizedBox(height: 22), button],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: text),
                    button,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final VoidCallback onHome;
  final VoidCallback onResearch;
  final VoidCallback onAbout;
  final VoidCallback onHistory;

  const _Footer({
    required this.onHome,
    required this.onResearch,
    required this.onAbout,
    required this.onHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 20,
            runSpacing: 16,
            children: [
              const _Brand(),
              Wrap(
                spacing: 22,
                children: [
                  TextButton(
                    onPressed: onHome,
                    child: const Text(
                      'Home',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: onResearch,
                    child: const Text(
                      'Research',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: onHistory,
                    child: const Text(
                      'History',
                      style: TextStyle(color: _purple, fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: onAbout,
                    child: const Text(
                      'About',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const Text(
                '© 2026 Research Agent',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const _MobileNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      backgroundColor: _surface,
      indicatorColor: _blue.withValues(alpha: 0.16),
      height: 68,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
        NavigationDestination(
          icon: Icon(Icons.search_rounded),
          label: 'Research',
        ),
        NavigationDestination(
          icon: Icon(Icons.timeline_rounded),
          label: 'Workflow',
        ),
        NavigationDestination(
          icon: Icon(Icons.account_tree_outlined),
          label: 'Architecture',
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? usageCloud;

  const _Section({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.child,
    this.usageCloud,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 82),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MicroLabel(eyebrow),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 31,
                  letterSpacing: -0.7,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 30),
              child,
              ?usageCloud,
            ],
          ),
        ),
      ),
    );
  }
}

class _MicroLabel extends StatelessWidget {
  final String label;

  const _MicroLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: _blueLight,
        fontSize: 11,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class ResearchResultStore {
  static Map<String, dynamic>? result;
}

class ReportPage extends StatelessWidget {
  final Map<String, dynamic> result;

  const ReportPage({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final highlights = _asList(result['research_highlights']);
    final sources = _asList(result['sources']);
    final report = result['report']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Research Report'),
        backgroundColor: _canvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: _white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 60),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _MicroLabel('RESEARCH RESULTS'),
                const SizedBox(height: 12),
                Text(
                  result['query']?.toString() ?? 'Untitled research',
                  style: const TextStyle(
                    fontSize: 28,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MetadataPill(
                      label:
                          'REPORT STYLE: ${result['report_style']?.toString().toUpperCase() ?? 'CONCLUSIVE'}',
                      color: _purple,
                    ),
                    const _MetadataPill(
                      label: 'SOURCE-GROUNDING ENABLED',
                      color: _emerald,
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                const Text(
                  'Research Highlights',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                if (highlights.isEmpty)
                  const _ContentPanel(
                    child: Text(
                      'No highlights were returned for this research.',
                      style: TextStyle(color: _muted),
                    ),
                  )
                else
                  for (final (index, highlight) in highlights.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ReportHighlight(
                        number: '${index + 1}'.padLeft(2, '0'),
                        text: highlight.toString(),
                      ),
                    ),
                const SizedBox(height: 28),
                const Text(
                  'Full Research Report',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                _ContentPanel(
                  child: report.isEmpty
                      ? const Text(
                          'No full report was returned for this research.',
                          style: TextStyle(color: _muted),
                        )
                      : _ReportMarkdown(report: report),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Sources',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                _ContentPanel(
                  child: sources.isEmpty
                      ? const Text(
                          'No sources were returned.',
                          style: TextStyle(color: _muted),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: sources.map((source) {
                            final item = source is Map ? source : {};
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: SelectableText(
                                item['url']?.toString() ??
                                    item['title']?.toString() ??
                                    source.toString(),
                                style: const TextStyle(
                                  color: _purple,
                                  height: 1.45,
                                ),
                              ),
                            );
                          }).toList(),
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

class _ReportMarkdown extends StatelessWidget {
  final String report;

  const _ReportMarkdown({required this.report});

  @override
  Widget build(BuildContext context) {
    return MarkdownBody(
      data: report,
      selectable: true,
      extensionSet: md.ExtensionSet.gitHubFlavored,
      styleSheet: MarkdownStyleSheet(
        h1: const TextStyle(
          color: _white,
          fontSize: 28,
          height: 1.25,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        h2: const TextStyle(
          color: _purple,
          fontSize: 20,
          height: 1.35,
          fontWeight: FontWeight.w800,
        ),
        h3: const TextStyle(
          color: _blue,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
        p: const TextStyle(color: _white, fontSize: 14, height: 1.75),
        strong: const TextStyle(color: _white, fontWeight: FontWeight.w800),
        blockquote: const TextStyle(
          color: _muted,
          fontSize: 14,
          height: 1.65,
          fontStyle: FontStyle.italic,
        ),
        blockquoteDecoration: BoxDecoration(
          color: _surfaceRaised,
          borderRadius: BorderRadius.circular(12),
          border: const Border(left: BorderSide(color: _purple, width: 4)),
        ),
        tableHead: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
        tableBody: const TextStyle(color: _white, fontSize: 12, height: 1.55),
        tableHeadAlign: TextAlign.left,
        tableBorder: TableBorder.all(color: _border, width: 1),
        tableColumnWidth: const IntrinsicColumnWidth(),
        tableCellsPadding: const EdgeInsets.all(12),
        tableCellsDecoration: const BoxDecoration(color: _surface),
        listIndent: 22,
        code: const TextStyle(
          color: _white,
          fontFamily: 'monospace',
          fontSize: 12,
          height: 1.55,
        ),
        codeblockDecoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _purple.withValues(alpha: 0.35)),
        ),
        codeblockPadding: const EdgeInsets.all(16),
        horizontalRuleDecoration: const BoxDecoration(
          border: Border(top: BorderSide(color: _border, width: 1)),
        ),
      ),
      builders: {'code': _MermaidBuilder()},
    );
  }
}

class _MermaidBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(element, preferredStyle) {
    if (element.attributes['class'] != 'language-mermaid') {
      return Text(element.textContent, style: preferredStyle);
    }

    final diagram = element.textContent.trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF111827), Color(0xFF312E81)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _blueLight.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_tree_rounded, color: _blueLight, size: 18),
              SizedBox(width: 8),
              Text(
                'WORKFLOW',
                style: TextStyle(
                  color: _blueLight,
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            diagram,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'monospace',
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  static const int _pageSize = 5;

  late Future<HistoryPageData> _historyFuture;
  int _offset = 0;

  @override
  void initState() {
    super.initState();
    _historyFuture = ApiService.getHistory(limit: _pageSize, offset: _offset);
  }

  void _refresh() {
    setState(
      () => _historyFuture = ApiService.getHistory(
        limit: _pageSize,
        offset: _offset,
      ),
    );
  }

  void _changePage(int direction) {
    final nextOffset = _offset + direction * _pageSize;
    if (nextOffset < 0) return;
    if (nextOffset == _offset) return;
    setState(() {
      _offset = nextOffset;
      _historyFuture = ApiService.getHistory(limit: _pageSize, offset: _offset);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Research History'),
        backgroundColor: _canvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: _white,
        actions: [
          IconButton(
            tooltip: 'Refresh history',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 32, 20, 60),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _MicroLabel('SAVED RESEARCH'),
                const SizedBox(height: 12),
                const Text(
                  'Your research history',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Review previous questions, report styles, and generated findings.',
                  style: TextStyle(color: _muted, height: 1.5),
                ),
                const SizedBox(height: 28),
                FutureBuilder<HistoryPageData>(
                  future: _historyFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(48),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return _ContentPanel(
                        child: Text(
                          'Unable to load history: ${snapshot.error}',
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      );
                    }
                    final page = snapshot.data;
                    final items = page?.items ?? [];
                    if (items.isEmpty) {
                      return const _ContentPanel(
                        child: Text(
                          'No research history found yet.',
                          style: TextStyle(color: _muted),
                        ),
                      );
                    }
                    final total = page?.total ?? 0;
                    final hasNext = total > 0
                        ? _offset + items.length < total
                        : items.length == _pageSize;
                    final pageNumber = (_offset ~/ _pageSize) + 1;
                    final pageCount = total > 0
                        ? (total / _pageSize).ceil()
                        : pageNumber + (hasNext ? 1 : 0);
                    return Column(
                      children: [
                        ...items.map((item) {
                          final entry = item is Map
                              ? item
                              : const <String, dynamic>{};
                          final query =
                              entry['query']?.toString() ?? 'Untitled research';
                          final date =
                              entry['created_at']?.toString() ??
                              'Date unavailable';
                          final style =
                              entry['report_style']?.toString() ??
                              'Saved report';
                          final savedHighlights = _asList(entry['highlights']);
                          final highlights = savedHighlights.isNotEmpty
                              ? savedHighlights
                              : _asList(entry['research_highlights']);
                          final report = entry['report']?.toString() ?? '';
                          final sources = _asList(entry['sources']);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ReportPage(
                                    result: {
                                      'query': query,
                                      'report_style': style,
                                      'research_highlights': highlights,
                                      'report': report,
                                      'sources': sources,
                                    },
                                  ),
                                ),
                              ),
                              borderRadius: BorderRadius.circular(16),
                              child: _ContentPanel(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'QUESTION',
                                      style: TextStyle(
                                        color: _blueLight,
                                        fontSize: 10,
                                        letterSpacing: 1.1,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      query,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        _MetadataPill(
                                          label: style.toUpperCase(),
                                          color: _purple,
                                        ),
                                        _MetadataPill(
                                          label: date,
                                          color: _blue,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    const Row(
                                      children: [
                                        Text(
                                          'Open saved report',
                                          style: TextStyle(
                                            color: _purple,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        SizedBox(width: 6),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 16,
                                          color: _purple,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _offset == 0
                                  ? null
                                  : () => _changePage(-1),
                              icon: const Icon(Icons.chevron_left_rounded),
                              label: const Text('Previous'),
                            ),
                            Text(
                              'Page $pageNumber of $pageCount',
                              style: const TextStyle(
                                color: _muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: hasNext ? () => _changePage(1) : null,
                              iconAlignment: IconAlignment.end,
                              icon: const Icon(Icons.chevron_right_rounded),
                              label: const Text('Next'),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContentPanel extends StatelessWidget {
  final Widget child;

  const _ContentPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F766E),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ReportHighlight extends StatelessWidget {
  final String number;
  final String text;

  const _ReportHighlight({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: const TextStyle(
              color: _purple,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(text, style: const TextStyle(height: 1.55))),
        ],
      ),
    );
  }
}

class _MetadataPill extends StatelessWidget {
  final String label;
  final Color color;

  const _MetadataPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
