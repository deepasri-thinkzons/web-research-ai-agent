import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'services/api_service.dart';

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

  static const _topics = [
    'Which dashboard visualizations help farmers make faster intervention decisions without geospatial overwhelm?',
    'Compare solid-state vs. sodium-ion EV battery supply chains in 2026',
    'How do edge-deployed vision models reduce defect rates in PCB manufacturing?',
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
        return Scaffold(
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
                      _promptController.text = topic;
                      _promptController.selection = TextSelection.collapsed(
                        offset: topic.length,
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
  final List<String> topics;
  final ValueChanged<String> onStyleChanged;
  final ValueChanged<String> onTopicSelected;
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
        gradient: RadialGradient(
          center: Alignment(0, -0.4),
          radius: 1.25,
          colors: [Color(0xFFDFF8F7), Color(0xFFF3F0FF), _canvas],
          stops: [0, 0.62, 1],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 92, 20, 100),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              children: [
                const _MicroLabel('YOUR SMART RESEARCH HELPER'),
                const SizedBox(height: 22),
                const Text(
                  'Ask a big question. Get a clear answer.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 46,
                    height: 1.12,
                    letterSpacing: -1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'We search reliable websites, read the useful parts, and turn them into an easy-to-understand report.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, fontSize: 17, height: 1.65),
                ),
                const SizedBox(height: 38),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _border),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x66000000),
                        blurRadius: 38,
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
                          hintText: 'What would you like to learn about?',
                          hintStyle: TextStyle(color: _muted),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(10),
                        ),
                      ),
                      const Divider(color: _border, height: 24),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final stacked = constraints.maxWidth < 560;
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
                                horizontal: 24,
                                vertical: 17,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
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
                                        'Submit',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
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
                          if (stacked) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                selector,
                                const SizedBox(height: 12),
                                submit,
                              ],
                            );
                          }
                          return Row(
                            children: [selector, const Spacer(), submit],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Try one of these ideas:',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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
                          label: topic,
                          onTap: () => onTopicSelected(topic),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
  final String label;
  final VoidCallback onTap;

  const _TopicChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 330),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bolt_rounded, size: 14, color: _blueLight),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HowItWorksSection extends StatelessWidget {
  const _HowItWorksSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      eyebrow: 'HOW IT WORKS',
      title: 'Three easy steps',
      subtitle: 'Simple, clear, and made to help you understand.',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final cardWidth = width < 760 ? width : (width - 28) / 3;
          return Wrap(
            spacing: 14,
            runSpacing: 14,
            children: const [
              _StepCard(
                number: '01',
                title: '1. Ask Your Question',
                description: 'Type what you want to learn and choose how detailed your answer should be.',
                width: 0,
              ),
              _StepCard(
                number: '02',
                title: '2. We Find the Facts',
                description: 'We look at many trusted pages and keep only the useful information.',
                width: 0,
              ),
              _StepCard(
                number: '03',
                title: '3. We Explain It Clearly',
                description: 'You receive simple highlights and a clear report that is easy to read.',
                width: 0,
              ),
            ].map((card) => SizedBox(width: cardWidth, child: card)).toList(),
          );
        },
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String number;
  final String title;
  final String description;
  final double width;

  const _StepCard({
    required this.number,
    required this.title,
    required this.description,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: const TextStyle(
              color: _blueLight,
              fontSize: 31,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 30),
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
      ),
      (
        Icons.query_stats_outlined,
        'Product & Strategy Teams',
        'Synthesize market landscapes, user workflows, and competitive benchmarks fast.',
      ),
      (
        Icons.science_outlined,
        'Academic & Technical Researchers',
        'Automate cross-source evidence gathering and structured literature synthesis.',
      ),
      (
        Icons.insights_outlined,
        'Consultants & Decision Makers',
        'Get conclusive answers without sifting through dozens of raw tabs and PDFs.',
      ),
    ];

    return _Section(
      eyebrow: 'WHO IT IS FOR',
      title: 'Made for curious minds',
      subtitle: 'Great for students, teachers, families, and teams learning about a topic.',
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

class _PersonaCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _PersonaCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 210,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _blue.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: _blueLight, size: 21),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 9),
          Text(
            description,
            style: const TextStyle(color: _muted, height: 1.5, fontSize: 12),
          ),
        ],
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

  const _Section({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.child,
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
    final highlights = (result['research_highlights'] as List<dynamic>? ?? []);
    final sources = (result['sources'] as List<dynamic>? ?? []);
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
                  child: SelectableText(
                    report.isEmpty
                        ? 'No full report was returned for this research.'
                        : report,
                    style: const TextStyle(height: 1.75, fontSize: 14),
                  ),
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
                          final query =
                              item['query']?.toString() ?? 'Untitled research';
                          final date =
                              item['created_at']?.toString() ??
                              'Date unavailable';
                          final style =
                              item['report_style']?.toString() ??
                              'Saved report';
                          final highlights =
                              (item['highlights'] as List<dynamic>? ??
                                      item['research_highlights']
                                          as List<dynamic>? ??
                                      [])
                                  .cast<dynamic>();
                          final report = item['report']?.toString() ?? '';
                          final sources =
                              (item['sources'] as List<dynamic>? ?? [])
                                  .cast<dynamic>();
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
