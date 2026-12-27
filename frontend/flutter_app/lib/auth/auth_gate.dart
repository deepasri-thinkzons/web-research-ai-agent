import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/api_service.dart';

const Color _authInk = Color(0xFF17152F);
const Color _authPurple = Color(0xFF7656E8);
const Color _authMist = Color(0xFFF5F7FC);

class AuthGate extends StatelessWidget {
  final Widget child;

  const AuthGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final client = Supabase.instance.client;

    return StreamBuilder<AuthState>(
      stream: client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = client.auth.currentSession;

        if (session == null) {
          return const PublicEntryPage();
        }

        return FutureBuilder<Map<String, dynamic>?>(
          key: ValueKey(session.user.id),
          future: _loadProfile(session.user),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (profileSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Unable to load your profile.\n${profileSnapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            }

            final profile = profileSnapshot.data;
            if (profile == null ||
                profile['date_of_birth'] == null ||
                profile['date_of_birth'].toString().isEmpty) {
              return const DobSetupPage();
            }

            return child;
          },
        );
      },
    );
  }
}

class PublicEntryPage extends StatefulWidget {
  const PublicEntryPage({super.key});

  @override
  State<PublicEntryPage> createState() => _PublicEntryPageState();
}

class _PublicEntryPageState extends State<PublicEntryPage> {
  bool signingIn = false;

  @override
  Widget build(BuildContext context) => signingIn
      ? const GoogleLoginPage()
      : Scaffold(
          backgroundColor: _authMist,
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE8FBFA),
                  Color(0xFFF4F0FF),
                  Color(0xFFF8FAFF),
                ],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1160),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              '◈  RESEARCHLY',
                              style: TextStyle(
                                color: _authInk,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.4,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () => setState(() => signingIn = true),
                              child: const Text('Sign in'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 54),
                        LayoutBuilder(
                          builder: (context, box) {
                            final narrow = box.maxWidth < 760;
                            final copy = Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .72),
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: const Text(
                                    'YOUR PERSONAL AI RESEARCH STUDIO',
                                    style: TextStyle(
                                      color: _authPurple,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  'From a big\nquestion to a\nclear answer.',
                                  style: TextStyle(
                                    color: _authInk,
                                    fontSize: narrow ? 42 : 56,
                                    height: 1.02,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -2.4,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                const SizedBox(
                                  width: 520,
                                  child: Text(
                                    'Search the web, make sense of the evidence, and create a report that helps you move forward.',
                                    style: TextStyle(
                                      color: Color(0xFF68657E),
                                      fontSize: 17,
                                      height: 1.65,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 25),
                                FilledButton.icon(
                                  onPressed: () =>
                                      setState(() => signingIn = true),
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                  label: const Text('Get started with Google'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _authPurple,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 22,
                                      vertical: 17,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Free to explore · Your research stays in your account',
                                  style: TextStyle(
                                    color: Color(0xFF89869C),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            );
                            final preview = Container(
                              width: narrow ? double.infinity : 410,
                              padding: const EdgeInsets.all(23),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF1B193C),
                                    Color(0xFF37276F),
                                    Color(0xFF087C83),
                                  ],
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x357656E8),
                                    blurRadius: 44,
                                    offset: Offset(0, 22),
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
                                          color: Colors.white.withValues(
                                            alpha: .12,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            11,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.auto_awesome_rounded,
                                          color: Color(0xFF80F0E1),
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      const Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'RESEARCHLY STUDIO',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 9,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 1.3,
                                              ),
                                            ),
                                            SizedBox(height: 3),
                                            Text(
                                              'A clearer view of the topic',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF80F0E1)
                                              .withValues(alpha: .13),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: const Text(
                                          'READY',
                                          style: TextStyle(
                                            color: Color(0xFF80F0E1),
                                            fontSize: 8,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: .8,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 22),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: .08,
                                      ),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: .12,
                                        ),
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'RESEARCH QUESTION',
                                          style: TextStyle(
                                            color: Color(0xFFBEB6ED),
                                            fontSize: 8,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.1,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        const Text(
                                          'How is clean energy reshaping modern cities?',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            height: 1.4,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 13),
                                        Row(
                                          children: [
                                            for (final label in [
                                              'Detailed',
                                              'Evidence-led',
                                            ])
                                              Container(
                                                margin: const EdgeInsets.only(
                                                  right: 7,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 9,
                                                      vertical: 5,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withValues(alpha: .1),
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  label,
                                                  style: const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 8,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF9F8FF),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.insights_rounded,
                                              color: _authPurple,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 7),
                                            const Expanded(
                                              child: Text(
                                                'KEY FINDING',
                                                style: TextStyle(
                                                  color: _authPurple,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w900,
                                                  letterSpacing: .9,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              width: 7,
                                              height: 7,
                                              decoration: const BoxDecoration(
                                                color: Color(0xFF37B99C),
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        const Text(
                                          'Local clean power is making urban energy systems more resilient.',
                                          style: TextStyle(
                                            color: _authInk,
                                            fontSize: 12,
                                            height: 1.45,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            for (final width in [
                                              0.92,
                                              0.73,
                                              0.84,
                                              0.55,
                                            ])
                                              Expanded(
                                                child: Container(
                                                  height: 5,
                                                  margin: const EdgeInsets.only(
                                                    right: 5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFFDDD8F4,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          9,
                                                        ),
                                                  ),
                                                  child: Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: FractionallySizedBox(
                                                      widthFactor: width,
                                                      child: Container(
                                                        decoration: BoxDecoration(
                                                          gradient:
                                                              const LinearGradient(
                                                                colors: [
                                                                  _authPurple,
                                                                  Color(
                                                                    0xFF16B8AF,
                                                                  ),
                                                                ],
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                9,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        const Row(
                                          children: [
                                            Icon(
                                              Icons.link_rounded,
                                              size: 12,
                                              color: Color(0xFF848099),
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'Evidence connected to 5 web sources',
                                              style: TextStyle(
                                                color: Color(0xFF77758F),
                                                fontSize: 9,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.verified_rounded,
                                        color: Color(0xFF80F0E1),
                                        size: 14,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'SEARCH  ·  REVIEW  ·  SYNTHESIZE  ·  REPORT',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 8,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: .7,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                            return narrow
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      copy,
                                      const SizedBox(height: 32),
                                      preview,
                                    ],
                                  )
                                : Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(child: copy),
                                      const SizedBox(width: 42),
                                      preview,
                                    ],
                                  );
                          },
                        ),
                        const SizedBox(height: 66),
                        const Text(
                          'A better starting point for thoughtful work',
                          style: TextStyle(
                            color: _authInk,
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Built for people who need to understand a topic and explain what they found.',
                          style: TextStyle(
                            color: Color(0xFF77758F),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 18),
                        LayoutBuilder(
                          builder: (context, box) {
                            final cols = box.maxWidth < 650 ? 1 : 3;
                            final cards = [
                              (
                                Icons.school_rounded,
                                'Who it is for',
                                'Students, analysts, teams, and curious people who need a grounded first draft with traceable web sources.',
                              ),
                              (
                                Icons.account_tree_rounded,
                                'How it works',
                                'Ask a question. Gather web evidence. Check relevance. Synthesize findings into one of five report styles.',
                              ),
                              (
                                Icons.hub_rounded,
                                'System architecture',
                                'Flutter app → FastAPI → Tavily search + Gemini analysis → Supabase sign-in and per-user research history.',
                              ),
                            ];
                            return Wrap(
                              spacing: 14,
                              runSpacing: 14,
                              children: cards
                                  .map(
                                    (item) => SizedBox(
                                      width: cols == 1
                                          ? box.maxWidth
                                          : (box.maxWidth - 28) / 3,
                                      child: Card(
                                        color: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFFE7E8F1),
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(22),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Icon(item.$1, color: _authPurple),
                                              const SizedBox(height: 14),
                                              Text(
                                                item.$2,
                                                style: const TextStyle(
                                                  color: _authInk,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              const SizedBox(height: 9),
                                              Text(
                                                item.$3,
                                                style: const TextStyle(
                                                  color: Color(0xFF77758F),
                                                  height: 1.55,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            );
                          },
                        ),
                        const SizedBox(height: 40),
                        const _AudienceRoleSection(),
                        const SizedBox(height: 70),
                        const Center(
                          child: Text(
                            'A simple path from curiosity to clarity',
                            style: TextStyle(
                              color: _authInk,
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -.7,
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        const Center(
                          child: Text(
                            'Each step adds context, so your final report has a clear foundation.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF77758F),
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),
                        const _AnimatedWorkflow(),
                        const SizedBox(height: 70),
                        const _ArchitectureDiagram(),
                        const SizedBox(height: 30),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 26,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF201A46),
                                Color(0xFF49358D),
                                Color(0xFF087F86),
                              ],
                            ),
                          ),
                          child: LayoutBuilder(
                            builder: (context, box) {
                              final compact = box.maxWidth < 560;
                              final text = const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Your next good question starts here.',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Build a research habit that turns curiosity into useful work.',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              );
                              final button = FilledButton.icon(
                                onPressed: () =>
                                    setState(() => signingIn = true),
                                icon: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                ),
                                label: const Text('Start researching'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: _authPurple,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 17,
                                    vertical: 14,
                                  ),
                                ),
                              );
                              return compact
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        text,
                                        const SizedBox(height: 18),
                                        button,
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        Expanded(child: text),
                                        const SizedBox(width: 16),
                                        button,
                                      ],
                                    );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Center(
                          child: Text(
                            'Researchly  ·  A calmer way to do your research',
                            style: TextStyle(
                              color: Color(0xFF9895A9),
                              fontSize: 10,
                              letterSpacing: .3,
                            ),
                          ),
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

Future<Map<String, dynamic>?> _loadProfile(User user) async {
  final client = Supabase.instance.client;
  final existing = await client
      .from('profiles')
      .select()
      .eq('id', user.id)
      .maybeSingle();

  if (existing != null) return existing;

  final metadata = user.userMetadata ?? {};
  final name = metadata['full_name'] ?? metadata['name'] ?? '';

  return await client
      .from('profiles')
      .insert({
        'id': user.id,
        'full_name': name,
        'email': user.email,
        'avatar_url': metadata['avatar_url'] ?? metadata['picture'],
      })
      .select()
      .single();
}

class _AudienceRoleSection extends StatelessWidget {
  const _AudienceRoleSection();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'A research partner for the way you think',
        style: TextStyle(
          color: _authInk,
          fontSize: 25,
          fontWeight: FontWeight.w900,
          letterSpacing: -.7,
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        'Hover over a role to see where Researchly fits into your day.',
        style: TextStyle(color: Color(0xFF77758F), height: 1.5),
      ),
      const SizedBox(height: 23),
      LayoutBuilder(
        builder: (context, box) {
          final columns = box.maxWidth < 600
              ? 1
              : box.maxWidth < 920
              ? 2
              : 4;
          final roles = [
            (
              Icons.school_rounded,
              'Students',
              'Move from scattered reading to a clear, cited-by-source draft.',
              'Build a stronger starting point for essays, presentations, and new subjects.',
            ),
            (
              Icons.cast_for_education_rounded,
              'Educators',
              'Turn a topic into structured material for a class or lesson.',
              'Compare explanations and bring current web evidence into your prep.',
            ),
            (
              Icons.insights_rounded,
              'Analysts',
              'Scan a landscape and surface the evidence behind a decision.',
              'Organize findings, compare viewpoints, and make open questions visible.',
            ),
            (
              Icons.rocket_launch_rounded,
              'Teams & founders',
              'Get oriented quickly when a new opportunity or market appears.',
              'Explore competitors, technologies, and customer context in a shareable format.',
            ),
          ];
          return Wrap(
            spacing: 13,
            runSpacing: 13,
            children: roles
                .map(
                  (role) => SizedBox(
                    width: columns == 1
                        ? box.maxWidth
                        : (box.maxWidth - (columns - 1) * 13) / columns,
                    child: _RoleHoverCard(
                      icon: role.$1,
                      title: role.$2,
                      summary: role.$3,
                      detail: role.$4,
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    ],
  );
}

class _RoleHoverCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String summary;
  final String detail;
  const _RoleHoverCard({
    required this.icon,
    required this.title,
    required this.summary,
    required this.detail,
  });

  @override
  State<_RoleHoverCard> createState() => _RoleHoverCardState();
}

class _RoleHoverCardState extends State<_RoleHoverCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _open = true),
    onExit: (_) => setState(() => _open = false),
    child: GestureDetector(
      onTap: () => setState(() => _open = !_open),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        transform: Matrix4.translationValues(0, _open ? -5 : 0, 0),
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: _open ? const Color(0xFFBDB0F0) : const Color(0xFFE7E8F1),
          ),
          boxShadow: [
            BoxShadow(
              color: _open ? const Color(0x247656E8) : const Color(0x080E1230),
              blurRadius: _open ? 24 : 12,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE8FBFA), Color(0xFFF0EDFF)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(widget.icon, color: _authPurple),
                ),
                const SizedBox(height: 15),
                Text(
                  widget.title,
                  style: const TextStyle(
                    color: _authInk,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  widget.summary,
                  style: const TextStyle(
                    color: Color(0xFF77758F),
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      _open ? 'YOUR USE CASE' : 'HOVER TO EXPLORE',
                      style: TextStyle(
                        color: _open ? _authPurple : const Color(0xFFAAA5C0),
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .8,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      _open
                          ? Icons.north_east_rounded
                          : Icons.arrow_outward_rounded,
                      color: _open ? _authPurple : const Color(0xFFAAA5C0),
                      size: 14,
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              left: 6,
              right: 6,
              top: -14,
              child: IgnorePointer(
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 220),
                  offset: _open ? Offset.zero : const Offset(0, .2),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: _open ? 1 : 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF241E4B),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x3317152F),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Text(
                        widget.detail,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AnimatedWorkflow extends StatefulWidget {
  const _AnimatedWorkflow();
  @override
  State<_AnimatedWorkflow> createState() => _AnimatedWorkflowState();
}

class _AnimatedWorkflowState extends State<_AnimatedWorkflow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 6500),
  )..repeat();
  static const _steps = [
    (
      Icons.edit_note_rounded,
      'Question',
      'Shape a focused question and define what you need to learn.',
    ),
    (
      Icons.travel_explore_rounded,
      'Discover',
      'Search for relevant web pages and useful source material.',
    ),
    (
      Icons.fact_check_rounded,
      'Verify',
      'Check whether the evidence speaks to the question.',
    ),
    (
      Icons.auto_awesome_rounded,
      'Synthesize',
      'Connect findings and point out gaps or trade-offs.',
    ),
    (
      Icons.article_rounded,
      'Report',
      'Present the result in the report structure you selected.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) {
      final active = (_controller.value * _steps.length).floor().clamp(
        0,
        _steps.length - 1,
      );
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Row(
              children: [
                const Text(
                  'LIVE WALKTHROUGH',
                  style: TextStyle(
                    color: _authPurple,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                Text(
                  'STEP ${active + 1} OF ${_steps.length}',
                  style: const TextStyle(
                    color: Color(0xFFAAA5C0),
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .7,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _controller.value,
              minHeight: 4,
              backgroundColor: const Color(0xFFE6E3F3),
              valueColor: const AlwaysStoppedAnimation(_authPurple),
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth < 630
                  ? 1
                  : box.maxWidth < 900
                  ? 3
                  : 5;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(_steps.length, (i) {
                  final step = _steps[i];
                  final passed = i < active;
                  final selected = i == active;
                  return SizedBox(
                    width: columns == 1
                        ? box.maxWidth
                        : (box.maxWidth - (columns - 1) * 10) / columns,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF241E4B)
                            : Colors.white.withValues(alpha: .82),
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF8E78DF)
                              : const Color(0xFFE6E3F3),
                        ),
                        boxShadow: selected
                            ? const [
                                BoxShadow(
                                  color: Color(0x267656E8),
                                  blurRadius: 20,
                                  offset: Offset(0, 8),
                                ),
                              ]
                            : const [],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                step.$1,
                                color: selected
                                    ? const Color(0xFF80F0E1)
                                    : passed
                                    ? _authPurple
                                    : const Color(0xFFAAA5C0),
                                size: 19,
                              ),
                              const Spacer(),
                              Icon(
                                passed
                                    ? Icons.check_circle_rounded
                                    : selected
                                    ? Icons.more_horiz_rounded
                                    : Icons.circle_outlined,
                                color: selected
                                    ? const Color(0xFF80F0E1)
                                    : const Color(0xFFCBC8D8),
                                size: 14,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            step.$2,
                            style: TextStyle(
                              color: selected ? Colors.white : _authInk,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            step.$3,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white70
                                  : const Color(0xFF77758F),
                              fontSize: 10,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      );
    },
  );
}

class _ArchitectureDiagram extends StatelessWidget {
  const _ArchitectureDiagram();
  static const _layers = [
    (
      Icons.devices_rounded,
      'Experience',
      'Flutter web & mobile',
      'The responsive interface where a person asks, explores, and reads.',
    ),
    (
      Icons.route_rounded,
      'Orchestration',
      'FastAPI + LangGraph',
      'The API validates requests and coordinates each research stage.',
    ),
    (
      Icons.travel_explore_rounded,
      'Intelligence',
      'Tavily + Gemini',
      'Search gathers evidence; Gemini checks relevance and synthesizes.',
    ),
    (
      Icons.storage_rounded,
      'Identity & memory',
      'Supabase Auth + Postgres',
      'OAuth identifies the person; row-level policies guard private work.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'A system you can understand',
        style: TextStyle(
          color: _authInk,
          fontSize: 25,
          fontWeight: FontWeight.w900,
          letterSpacing: -.7,
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        'Four layers connect the question to its evidence and keep account data in the right place.',
        style: TextStyle(color: Color(0xFF77758F), height: 1.5),
      ),
      const SizedBox(height: 23),
      LayoutBuilder(
        builder: (context, box) {
          final columns = box.maxWidth < 660 ? 1 : 2;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: List.generate(_layers.length, (i) {
              final layer = _layers[i];
              return SizedBox(
                width: columns == 1 ? box.maxWidth : (box.maxWidth - 16) / 2,
                child: _ArchitectureNode(
                  number: '0${i + 1}',
                  icon: layer.$1,
                  title: layer.$2,
                  tech: layer.$3,
                  description: layer.$4,
                ),
              );
            }),
          );
        },
      ),
      const SizedBox(height: 20),
      const _SystemFlowPanel(),
      const SizedBox(height: 18),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .68),
          border: Border.all(color: const Color(0xFFE5E2F1)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            Icon(Icons.lock_outline_rounded, color: _authPurple, size: 18),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'New research starts private. Existing history is included in Explore; future reports appear there only after their author publishes them.',
                style: TextStyle(
                  color: _authInk,
                  fontSize: 11,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ArchitectureNode extends StatefulWidget {
  final String number;
  final IconData icon;
  final String title;
  final String tech;
  final String description;
  const _ArchitectureNode({
    required this.number,
    required this.icon,
    required this.title,
    required this.tech,
    required this.description,
  });
  @override
  State<_ArchitectureNode> createState() => _ArchitectureNodeState();
}

class _ArchitectureNodeState extends State<_ArchitectureNode> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      transform: Matrix4.identity()
        ..setEntry(3, 2, .001)
        ..rotateX(_hovered ? -.05 : .035)
        ..rotateY(_hovered ? .06 : -.025)
        ..translate(0.0, _hovered ? -5.0 : 0.0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _hovered ? const Color(0xFFBEB2E8) : const Color(0xFFE7E8F1),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF221946)
                .withValues(alpha: _hovered ? .13 : .055),
            blurRadius: _hovered ? 24 : 13,
            offset: Offset(0, _hovered ? 13 : 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 47,
            height: 47,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE8FBFA), Color(0xFFF0EDFF)],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(widget.icon, color: _authPurple),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.number,
                      style: const TextStyle(
                        color: Color(0xFFAAA5C0),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: _authInk,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  widget.tech,
                  style: const TextStyle(
                    color: _authPurple,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.description,
                  style: const TextStyle(
                    color: Color(0xFF77758F),
                    fontSize: 10,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            _hovered ? Icons.open_in_full_rounded : Icons.arrow_forward_rounded,
            color: const Color(0xFFB0ABC0),
            size: 15,
          ),
        ],
      ),
    ),
  );
}

class _SystemFlowPanel extends StatelessWidget {
  const _SystemFlowPanel();
  static const _dataNodes = [
    (Icons.person_outline_rounded, 'Question + style'),
    (Icons.devices_rounded, 'Flutter client'),
    (Icons.verified_user_outlined, 'Auth token'),
    (Icons.hub_rounded, 'FastAPI / LangGraph'),
    (Icons.travel_explore_rounded, 'Tavily evidence'),
    (Icons.auto_awesome_rounded, 'Gemini synthesis'),
  ];

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFFFBFAFF),
      borderRadius: BorderRadius.circular(21),
      border: Border.all(color: const Color(0xFFE2DEF2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DATA FLOW',
          style: TextStyle(
            color: _authPurple,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'What moves through the system',
          style: TextStyle(
            color: _authInk,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, box) {
            final columns = box.maxWidth < 580 ? 2 : 3;
            return Wrap(
              spacing: 7,
              runSpacing: 7,
              children: List.generate(_dataNodes.length, (index) {
                final node = _dataNodes[index];
                return SizedBox(
                  width: (box.maxWidth - (columns - 1) * 7) / columns,
                  child: Row(
                    children: [
                      Container(
                        width: 27,
                        height: 27,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFEAFF),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(node.$1, color: _authPurple, size: 14),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          node.$2,
                          style: const TextStyle(
                            color: _authInk,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (index < _dataNodes.length - 1 && columns > 3)
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: Color(0xFFB7B0D3),
                          size: 13,
                        ),
                    ],
                  ),
                );
              }),
            );
          },
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF241E4B),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.alt_route_rounded,
                    color: Color(0xFF80F0E1),
                    size: 16,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'CONTROL FLOW · LANGGRAPH',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .9,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              const Text(
                'Search → relevance gate',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'If evidence is weak, refine the query and return to search (up to 3 attempts). If it is relevant, extract five highlights and synthesize the selected report style.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 13),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  _FlowOutcome(
                    icon: Icons.replay_rounded,
                    title: 'NO · refine + search again',
                    color: Color(0xFFF0B36D),
                  ),
                  _FlowOutcome(
                    icon: Icons.check_circle_outline_rounded,
                    title: 'YES · highlights → report',
                    color: Color(0xFF80F0E1),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF8F6),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Row(
            children: [
              Icon(Icons.storage_rounded, color: Color(0xFF079B9B), size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Persistence: save the report with its owner ID in Supabase → return it to Flutter. New reports stay private until published; existing history is migrated into Explore.',
                  style: TextStyle(
                    color: _authInk,
                    fontSize: 10,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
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

class _FlowOutcome extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  const _FlowOutcome({
    required this.icon,
    required this.title,
    required this.color,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: .38)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 13),
        const SizedBox(width: 5),
        Text(
          title,
          style: TextStyle(
            color: color,
            fontSize: 8,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}

class GoogleLoginPage extends StatefulWidget {
  const GoogleLoginPage({super.key});

  @override
  State<GoogleLoginPage> createState() => _GoogleLoginPageState();
}

class _GoogleLoginPageState extends State<GoogleLoginPage> {
  bool loading = false;
  String? error;

  Future<void> signIn() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? Uri.base.toString() : null,
        scopes: 'openid email profile',
      );
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _authMist,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE8FBFA), Color(0xFFF4F0FF), Color(0xFFF8FAFF)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: LayoutBuilder(
                builder: (context, c) {
                  final wide = c.maxWidth > 700;
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: const Color(0xFFE7E8F1)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1717152F),
                          blurRadius: 45,
                          offset: Offset(0, 20),
                        ),
                      ],
                    ),
                    child: Flex(
                      direction: wide ? Axis.horizontal : Axis.vertical,
                      children: [
                        if (wide)
                          Expanded(
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 500),
                              padding: const EdgeInsets.all(38),
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.horizontal(
                                  left: Radius.circular(28),
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF201A46),
                                    Color(0xFF49358D),
                                    Color(0xFF087F86),
                                  ],
                                ),
                              ),
                              child: const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.travel_explore_rounded,
                                    color: Color(0xFF19C8C5),
                                    size: 44,
                                  ),
                                  SizedBox(height: 30),
                                  Text(
                                    'Curiosity deserves\nbetter answers.',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 36,
                                      height: 1.12,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -1,
                                    ),
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'Research smarter. Follow the evidence. Turn what you discover into clear, useful reports.',
                                    style: TextStyle(
                                      color: Color(0xFFE6E3FF),
                                      fontSize: 15,
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.all(wide ? 42 : 30),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!wide)
                                  const Center(
                                    child: Icon(
                                      Icons.travel_explore_rounded,
                                      color: _authPurple,
                                      size: 48,
                                    ),
                                  ),
                                const Text(
                                  'WELCOME BACK',
                                  style: TextStyle(
                                    color: _authPurple,
                                    fontSize: 10,
                                    letterSpacing: 1.8,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Your next big insight starts here.',
                                  style: TextStyle(
                                    color: _authInk,
                                    fontSize: 28,
                                    height: 1.15,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -.8,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Sign in to continue to your personal AI research studio.',
                                  style: TextStyle(
                                    color: Color(0xFF77758F),
                                    height: 1.55,
                                  ),
                                ),
                                const SizedBox(height: 28),
                                SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: FilledButton.icon(
                                    onPressed: loading ? null : signIn,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _authPurple,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    icon: loading
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.g_mobiledata_rounded,
                                            size: 28,
                                          ),
                                    label: Text(
                                      loading
                                          ? 'Connecting securely...'
                                          : 'Continue with Google',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                if (error != null) ...[
                                  const SizedBox(height: 15),
                                  Text(
                                    error!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 20),
                                const Center(
                                  child: Text(
                                    'Secure sign-in powered by Google & Supabase',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xFF9694A8),
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DobSetupPage extends StatefulWidget {
  const DobSetupPage({super.key});

  @override
  State<DobSetupPage> createState() => _DobSetupPageState();
}

class _DobSetupPageState extends State<DobSetupPage> {
  DateTime? dob;
  bool saving = false;
  String? error;

  Future<void> chooseDob() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (selected != null) setState(() => dob = selected);
  }

  Future<void> save() async {
    if (dob == null) {
      setState(() => error = 'Please select your date of birth.');
      return;
    }

    setState(() {
      saving = true;
      error = null;
    });

    try {
      final user = Supabase.instance.client.auth.currentUser!;
      await Supabase.instance.client.from('profiles').upsert({
        'id': user.id,
        'full_name':
            user.userMetadata?['full_name'] ?? user.userMetadata?['name'] ?? '',
        'email': user.email,
        'avatar_url':
            user.userMetadata?['avatar_url'] ?? user.userMetadata?['picture'],
        'date_of_birth': dob!.toIso8601String().substring(0, 10),
      });

      // Emit an auth-state update so AuthGate reloads the saved profile.
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(data: {'profile_complete': true}),
      );
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBFC),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Complete your profile',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text('Please add your date of birth to continue.'),
                const SizedBox(height: 22),
                OutlinedButton.icon(
                  onPressed: chooseDob,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    dob == null
                        ? 'Select date of birth'
                        : '${dob!.day}/${dob!.month}/${dob!.year}',
                  ),
                ),
                if (error != null)
                  Text(error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: saving ? null : save,
                  child: Text(saving ? 'Saving...' : 'Save and continue'),
                ),
                TextButton(
                  onPressed: () => Supabase.instance.client.auth.signOut(),
                  child: const Text('Sign out'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  final VoidCallback? onMyResearch;
  const ProfilePage({super.key, this.onMyResearch});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  DateTime? dob;
  bool loading = true;
  List<dynamic> research = const [];
  int researchTotal = 0;
  String? historyError;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final user = Supabase.instance.client.auth.currentUser!;
    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();
      if (data['date_of_birth'] != null) {
        dob = DateTime.tryParse(data['date_of_birth']);
      }
    } catch (_) {
      // Profile analytics can still render from Google metadata.
    }
    try {
      final history = await ApiService.getHistory(limit: 50);
      research = history.items;
      researchTotal = history.total;
    } catch (error) {
      historyError = error.toString();
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> editDob() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: dob ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );

    if (selected == null) return;

    final user = Supabase.instance.client.auth.currentUser!;
    await Supabase.instance.client
        .from('profiles')
        .update({'date_of_birth': selected.toIso8601String().substring(0, 10)})
        .eq('id', user.id);

    if (mounted) setState(() => dob = selected);
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser!;
    final metadata = user.userMetadata ?? {};
    final name = metadata['full_name'] ?? metadata['name'] ?? 'User';
    final avatar = metadata['avatar_url'] ?? metadata['picture'];

    final categories = <String, int>{
      'AI & technology': 0,
      'Business & markets': 0,
      'Health & science': 0,
      'Climate & society': 0,
      'Education & culture': 0,
      'Other topics': 0,
    };
    for (final record in research) {
      final query = record is Map
          ? (record['query']?.toString() ?? '').toLowerCase()
          : '';
      final category = _topicFor(query);
      categories[category] = (categories[category] ?? 0) + 1;
    }
    final sortedTopics = categories.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topTopic = sortedTopics.isEmpty
        ? 'Not yet classified'
        : sortedTopics.first.key;

    return Scaffold(
      backgroundColor: _authMist,
      appBar: AppBar(
        title: const Text('My profile'),
        backgroundColor: _authMist,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: _authPurple))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF211B49),
                              Color(0xFF50398E),
                              Color(0xFF087D83),
                            ],
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x267656E8),
                              blurRadius: 30,
                              offset: Offset(0, 14),
                            ),
                          ],
                        ),
                        child: LayoutBuilder(
                          builder: (context, box) {
                            final compact = box.maxWidth < 560;
                            final details = Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  user.email ?? '',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 13),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'YOUR PRIVATE RESEARCH STUDIO',
                                    style: TextStyle(
                                      color: Color(0xFF9BF4E8),
                                      fontSize: 8,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ],
                            );
                            final avatarView = CircleAvatar(
                              radius: 36,
                              backgroundColor: Colors.white24,
                              backgroundImage: avatar is String
                                  ? NetworkImage(avatar)
                                  : null,
                              child: avatar is String
                                  ? null
                                  : const Icon(
                                      Icons.person_rounded,
                                      color: Colors.white,
                                      size: 35,
                                    ),
                            );
                            return compact
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      avatarView,
                                      const SizedBox(height: 17),
                                      details,
                                    ],
                                  )
                                : Row(
                                    children: [
                                      avatarView,
                                      const SizedBox(width: 18),
                                      Expanded(child: details),
                                      OutlinedButton.icon(
                                        onPressed: widget.onMyResearch,
                                        icon: const Icon(
                                          Icons.folder_open_rounded,
                                        ),
                                        label: const Text('My research'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(
                                            color: Colors.white54,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                          },
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Your research at a glance',
                        style: TextStyle(
                          color: _authInk,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, box) {
                          final compact = box.maxWidth < 650;
                          final metrics = [
                            (
                              '$researchTotal',
                              'Saved research',
                              Icons.folder_copy_rounded,
                              _authPurple,
                            ),
                            (
                              '${sortedTopics.length}',
                              'Topics explored',
                              Icons.category_rounded,
                              const Color(0xFF13A99F),
                            ),
                            (
                              topTopic,
                              'Most explored',
                              Icons.auto_graph_rounded,
                              const Color(0xFFDC8D38),
                            ),
                          ];
                          return Wrap(
                            spacing: 11,
                            runSpacing: 11,
                            children: metrics
                                .map(
                                  (m) => SizedBox(
                                    width: compact
                                        ? box.maxWidth
                                        : (box.maxWidth - 22) / 3,
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(17),
                                        border: Border.all(
                                          color: const Color(0xFFE8E6F1),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 38,
                                            height: 38,
                                            decoration: BoxDecoration(
                                              color: m.$4.withValues(alpha: .1),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              m.$3,
                                              color: m.$4,
                                              size: 18,
                                            ),
                                          ),
                                          const SizedBox(width: 11),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  m.$1,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: _authInk,
                                                    fontSize: m.$1.length > 16
                                                        ? 13
                                                        : 19,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                                Text(
                                                  m.$2,
                                                  style: const TextStyle(
                                                    color: Color(0xFF89869C),
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 25),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Topics you’ve explored',
                              style: TextStyle(
                                color: _authInk,
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: widget.onMyResearch,
                            child: const Text('Open my research →'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (historyError != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            'Analytics could not load: $historyError',
                            style: const TextStyle(
                              color: Color(0xFF77758F),
                              fontSize: 12,
                            ),
                          ),
                        )
                      else if (sortedTopics.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'Your topic map will appear after your first research session.',
                            style: TextStyle(
                              color: Color(0xFF77758F),
                              fontSize: 12,
                            ),
                          ),
                        )
                      else
                        LayoutBuilder(
                          builder: (context, box) {
                            final columns = box.maxWidth < 650 ? 1 : 2;
                            final maxCount = sortedTopics.first.value;
                            return Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: sortedTopics
                                  .map(
                                    (topic) => SizedBox(
                                      width: columns == 1
                                          ? box.maxWidth
                                          : (box.maxWidth - 12) / 2,
                                      child: _ProfileTopicCard(
                                        topic: topic.key,
                                        count: topic.value,
                                        maximum: maxCount,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            );
                          },
                        ),
                      if (research.isNotEmpty) ...[
                        const SizedBox(height: 25),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Recent research',
                                style: TextStyle(
                                  color: _authInk,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: widget.onMyResearch,
                              child: const Text('View all →'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        for (final item in research.take(3))
                          Builder(
                            builder: (context) {
                              final record = item is Map
                                  ? item
                                  : const <String, dynamic>{};
                              final title =
                                  record['query']?.toString() ??
                                  'Research report';
                              final style =
                                  record['report_style']?.toString() ??
                                  'Research';
                              return Container(
                                margin: const EdgeInsets.only(bottom: 9),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: const Color(0xFFE8E6F1),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF0EDFF),
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: const Icon(
                                        Icons.article_outlined,
                                        color: _authPurple,
                                        size: 17,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: _authInk,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            style,
                                            style: const TextStyle(
                                              color: Color(0xFF89869C),
                                              fontSize: 9,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      record['is_public'] == true
                                          ? Icons.public_rounded
                                          : Icons.lock_outline_rounded,
                                      color: record['is_public'] == true
                                          ? const Color(0xFF079B9B)
                                          : const Color(0xFFAAA5C0),
                                      size: 14,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(17),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(color: const Color(0xFFE8E6F1)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.cake_outlined, color: _authPurple),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                dob == null
                                    ? 'Date of birth not set'
                                    : 'Date of birth: ${dob!.day}/${dob!.month}/${dob!.year}',
                                style: const TextStyle(
                                  color: _authInk,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: editDob,
                              icon: const Icon(Icons.edit_rounded, size: 15),
                              label: const Text('Edit'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: FilledButton.tonalIcon(
                          onPressed: () async {
                            await Supabase.instance.client.auth.signOut();
                            if (context.mounted) Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Sign out'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  String _topicFor(String query) {
    bool contains(List<String> words) => words.any(
      (word) => RegExp(r'\b' + RegExp.escape(word) + r'\b').hasMatch(query),
    );
    if (contains([
      'ai',
      'artificial intelligence',
      'software',
      'technology',
      'robot',
      'digital',
      'cyber',
      'computing',
      'machine learning',
    ]))
      return 'AI & technology';
    if (contains([
      'business',
      'market',
      'company',
      'startup',
      'finance',
      'economy',
      'brand',
      'commerce',
      'industry',
    ]))
      return 'Business & markets';
    if (contains([
      'health',
      'medical',
      'medicine',
      'disease',
      'clinical',
      'biology',
      'science',
      'mental',
    ]))
      return 'Health & science';
    if (contains([
      'climate',
      'environment',
      'energy',
      'society',
      'social',
      'policy',
      'sustainability',
      'urban',
    ]))
      return 'Climate & society';
    if (contains([
      'education',
      'student',
      'school',
      'learning',
      'culture',
      'history',
      'language',
      'teaching',
    ]))
      return 'Education & culture';
    return 'Other topics';
  }
}

class _ProfileTopicCard extends StatelessWidget {
  final String topic;
  final int count;
  final int maximum;
  const _ProfileTopicCard({
    required this.topic,
    required this.count,
    required this.maximum,
  });
  @override
  Widget build(BuildContext context) {
    final icon = switch (topic) {
      'AI & technology' => Icons.memory_rounded,
      'Business & markets' => Icons.trending_up_rounded,
      'Health & science' => Icons.biotech_rounded,
      'Climate & society' => Icons.public_rounded,
      'Education & culture' => Icons.menu_book_rounded,
      _ => Icons.lightbulb_outline_rounded,
    };
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E6F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: _authPurple, size: 17),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  topic,
                  style: const TextStyle(
                    color: _authInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '$count ${count == 1 ? 'report' : 'reports'}',
                style: const TextStyle(
                  color: Color(0xFF89869C),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: LinearProgressIndicator(
              value: count / maximum,
              minHeight: 6,
              backgroundColor: const Color(0xFFF0EDFF),
              valueColor: const AlwaysStoppedAnimation(_authPurple),
            ),
          ),
        ],
      ),
    );
  }
}
