import 'package:flutter/material.dart';


import 'services/api_service.dart';

void main() {
  runApp(const ResearchAgentApp());
}

const Color backgroundColor = Color(0xFF0B1020);
const Color panelColor = Color(0xFF141C30);
const Color accentColor = Color(0xFF748BFF);
const Color secondaryColor = Color(0xFF9B7BFF);
const Color mutedColor = Color(0xFF929DB5);

class ResearchAgentApp extends StatelessWidget {
  const ResearchAgentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Research Agent',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accentColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1A233A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const ResearchHome(),
    );
  }
}

class ResearchHome extends StatefulWidget {
  const ResearchHome({super.key});

  @override
  State<ResearchHome> createState() => _ResearchHomeState();
}

class _ResearchHomeState extends State<ResearchHome> {
  int selectedPage = 0;

  final List<String> pageTitles = [
    'Dashboard',
    'Research Studio',
    'Workflow',
    'Research Results',
    'Research History',
    'Settings',
  ];

  void navigate(int index) {
    setState(() => selectedPage = index);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= 850;

        return Scaffold(
          body: Row(
            children: [
              if (desktop) _buildSidebar(),
              Expanded(
                child: Column(
                  children: [
                    _buildTopBar(),
                    Expanded(child: _buildPage()),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: desktop
              ? null
              : NavigationBar(
                  backgroundColor: panelColor,
                  selectedIndex: selectedPage,
                  onDestinationSelected: navigate,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.search),
                      label: 'Research',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.history),
                      label: 'History',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.settings_outlined),
                      label: 'Settings',
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 245,
      decoration: const BoxDecoration(
        color: Color(0xFF10182B),
        border: Border(
          right: BorderSide(color: Color(0xFF26314B)),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 30, 16, 35),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [accentColor, secondaryColor],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'RESEARCH',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.4,
                              ),
                            ),
                            Text(
                              'AI AGENT',
                              style: TextStyle(
                                fontSize: 10,
                                color: mutedColor,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 22),
                    child: Text(
                      'WORKSPACE',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _navItem(0, Icons.dashboard_outlined, 'Dashboard'),
                  _navItem(1, Icons.travel_explore, 'Research Studio'),
                  _navItem(2, Icons.account_tree_outlined, 'Workflow'),
                  _navItem(3, Icons.article_outlined, 'Research Results'),
                  const SizedBox(height: 25),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 22),
                    child: Text(
                      'MANAGEMENT',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _navItem(4, Icons.history, 'Research History'),
                  _navItem(5, Icons.settings_outlined, 'Settings'),
                  const SizedBox(height: 16),
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A2741),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.cloud_done_outlined,
                          color: Color(0xFF65D6B0),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Research engine',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Connected through API',
                          style: TextStyle(color: mutedColor, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final active = selectedPage == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => navigate(index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          decoration: BoxDecoration(
            color: active
                ? accentColor.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: active ? accentColor : mutedColor,
              ),
              const SizedBox(width: 13),
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : mutedColor,
                  fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(color: Color(0xFF202B43)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              pageTitles[selectedPage],
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(Icons.circle, color: Color(0xFF65D6B0), size: 9),
          const SizedBox(width: 8),
          const Text(
            'API Connected',
            style: TextStyle(color: mutedColor, fontSize: 12),
          ),
          const SizedBox(width: 20),
          const CircleAvatar(
            radius: 17,
            backgroundColor: Color(0xFF283657),
            child: Icon(Icons.person_outline, size: 19),
          ),
        ],
      ),
    );
  }

  Widget _buildPage() {
    switch (selectedPage) {
      case 0:
        return DashboardPage(onResearch: () => navigate(1));
      case 1:
        return ResearchStudioPage(
          onComplete: () => navigate(3),
        );
      case 2:
        return const WorkflowPage();
      case 3:
        return const ResultsPage();
      case 4:
        return const HistoryPage();
      case 5:
        return const SettingsPage();
      default:
        return DashboardPage(onResearch: () => navigate(1));
    }
  }
}

class PageContainer extends StatelessWidget {
  final Widget child;

  const PageContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1250),
          child: child,
        ),
      ),
    );
  }
}

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF28334D)),
      ),
      child: child,
    );
  }
}

class DashboardPage extends StatelessWidget {
  final VoidCallback onResearch;

  const DashboardPage({super.key, required this.onResearch});

  @override
  Widget build(BuildContext context) {
    return PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome to your research workspace',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Explore information, evaluate sources and generate structured reports.',
            style: TextStyle(color: mutedColor),
          ),
          const SizedBox(height: 28),
          Panel(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Start a new research',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Turn your research question into an evidence-based report.',
                  style: TextStyle(color: mutedColor),
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: onResearch,
                  icon: const Icon(Icons.add),
                  label: const Text('Create research'),
                  style: FilledButton.styleFrom(
                    backgroundColor: accentColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Research pipeline',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 15),
          const Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              InfoCard(
                icon: Icons.travel_explore,
                title: 'Web Search',
                subtitle: 'Tavily search',
              ),
              InfoCard(
                icon: Icons.fact_check_outlined,
                title: 'Evaluation',
                subtitle: 'Relevance checking',
              ),
              InfoCard(
                icon: Icons.auto_awesome,
                title: 'AI Analysis',
                subtitle: 'Gemini processing',
              ),
              InfoCard(
                icon: Icons.description_outlined,
                title: 'Final Report',
                subtitle: 'Structured output',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accentColor, size: 25),
            const SizedBox(height: 18),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 5),
            Text(subtitle, style: const TextStyle(color: mutedColor)),
          ],
        ),
      ),
    );
  }
}

class ResearchStudioPage extends StatefulWidget {
  final VoidCallback onComplete;

  const ResearchStudioPage({super.key, required this.onComplete});

  @override
  State<ResearchStudioPage> createState() => _ResearchStudioPageState();
}

class _ResearchStudioPageState extends State<ResearchStudioPage> {
  final TextEditingController queryController = TextEditingController();

  String reportStyle = 'Combined';
  bool loading = false;
  String? errorMessage;

  Future<void> startResearch() async {
    final query = queryController.text.trim();

    if (query.length < 3) {
      setState(() => errorMessage = 'Enter a research question first.');
      return;
    }

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.runResearch(
        query: query,
        reportStyle: reportStyle,
      );

      if (!mounted) return;

      ResearchResultStore.result = result;
      widget.onComplete();
    } catch (error) {
      if (!mounted) return;
      setState(() => errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Research Studio',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Define your research question and configure the report.',
            style: TextStyle(color: mutedColor),
          ),
          const SizedBox(height: 25),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Research question',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: queryController,
                  minLines: 5,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    hintText:
                        'Example: Applications of artificial intelligence in robotics education...',
                    contentPadding: EdgeInsets.all(18),
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Report format',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: reportStyle,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 12,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Detailed',
                      child: Text('Detailed'),
                    ),
                    DropdownMenuItem(
                      value: 'Conclusive',
                      child: Text('Conclusive'),
                    ),
                    DropdownMenuItem(
                      value: 'Analytical',
                      child: Text('Analytical'),
                    ),
                    DropdownMenuItem(
                      value: 'Combined',
                      child: Text('Combined'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => reportStyle = value);
                    }
                  },
                ),
                const SizedBox(height: 24),
                if (errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      errorMessage!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: loading ? null : startResearch,
                    icon: loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.search),
                    label: Text(
                      loading ? 'Research in progress...' : 'Start research',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: accentColor,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                    ),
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

class ResearchResultStore {
  static Map<String, dynamic>? result;
}

class WorkflowPage extends StatelessWidget {
  const WorkflowPage({super.key});

  @override
  Widget build(BuildContext context) {
    const steps = [
      ('01', 'Web Search', 'Collect relevant information using Tavily.'),
      ('02', 'Relevance Evaluation', 'Evaluate search results and relevance.'),
      ('03', 'Research Highlights', 'Generate five question-specific highlights.'),
      ('04', 'Report Synthesis', 'Create the selected report format.'),
      ('05', 'History Storage', 'Save the research result in Supabase.'),
    ];

    return PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Research Workflow',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Understand how your research request is processed.',
            style: TextStyle(color: mutedColor),
          ),
          const SizedBox(height: 25),
          ...steps.map(
            (step) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Panel(
                child: Row(
                  children: [
                    Text(
                      step.$1,
                      style: const TextStyle(
                        color: accentColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 22),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            step.$2,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            step.$3,
                            style: const TextStyle(color: mutedColor),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios,
                        color: mutedColor, size: 15),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final result = ResearchResultStore.result;

    if (result == null) {
      return const PageContainer(
        child: Panel(
          child: Text(
            'No research results yet. Start a new research from Research Studio.',
            style: TextStyle(color: mutedColor),
          ),
        ),
      );
    }

    final highlights =
        (result['research_highlights'] as List<dynamic>? ?? []);
    final report = result['report']?.toString() ?? '';
    final sources = (result['sources'] as List<dynamic>? ?? []);

    return PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Research Results',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'RESEARCH QUESTION',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 11,
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                SelectableText(
                  result['query']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Report style: ${result['report_style'] ?? 'Combined'}',
                  style: const TextStyle(color: mutedColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Research Highlights',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ...highlights.asMap().entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Panel(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${entry.key + 1}'.padLeft(2, '0'),
                      style: const TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(child: Text(entry.value.toString())),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Full Research Report',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Panel(
            child: SelectableText(
              report,
              style: const TextStyle(height: 1.7, fontSize: 14),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Sources',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: sources.isEmpty
                  ? [const Text('No sources returned.')]
                  : sources.map((source) {
                      final item = source is Map ? source : {};
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SelectableText(
                          item['url']?.toString() ??
                              item['title']?.toString() ??
                              source.toString(),
                          style: const TextStyle(color: accentColor),
                        ),
                      );
                    }).toList(),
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
  late Future<List<dynamic>> historyFuture;

  @override
  void initState() {
    super.initState();
    historyFuture = ApiService.getHistory();
  }

  void refreshHistory() {
    setState(() => historyFuture = ApiService.getHistory());
  }

  @override
  Widget build(BuildContext context) {
    return PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Research History',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: refreshHistory,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Your previously generated research reports.',
            style: TextStyle(color: mutedColor),
          ),
          const SizedBox(height: 22),
          FutureBuilder<List<dynamic>>(
            future: historyFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Panel(
                  child: Text(
                    'Unable to load history: ${snapshot.error}',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                );
              }

              final items = snapshot.data ?? [];

              if (items.isEmpty) {
                return const Panel(
                  child: Text(
                    'No research history found.',
                    style: TextStyle(color: mutedColor),
                  ),
                );
              }

              return Column(
                children: items.map((item) {
                  final query = item['query']?.toString() ?? 'Untitled';
                  final date = item['created_at']?.toString() ?? '';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            query,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            date,
                            style: const TextStyle(
                              color: mutedColor,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 22),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Backend Connection',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 15),
                Text(
                  'FastAPI endpoint',
                  style: TextStyle(color: mutedColor),
                ),
                SizedBox(height: 8),
                SelectableText(
                  'http://127.0.0.1:8000',
                  style: TextStyle(color: accentColor),
                ),
                SizedBox(height: 15),
                Text(
                  'The API address is currently configured in api_service.dart.',
                  style: TextStyle(color: mutedColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}







