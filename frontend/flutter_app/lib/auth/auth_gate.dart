import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
                                const Text(
                                  'From a big\nquestion to a\nclear answer.',
                                  style: TextStyle(
                                    color: _authInk,
                                    fontSize: 56,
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
                              width: narrow ? double.infinity : 390,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(26),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF241E4B),
                                    Color(0xFF513A91),
                                    Color(0xFF13878B),
                                  ],
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x267656E8),
                                    blurRadius: 36,
                                    offset: Offset(0, 18),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.auto_awesome_rounded,
                                        color: Color(0xFF80F0E1),
                                        size: 18,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'RESEARCH SNAPSHOT',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 28),
                                  const Text(
                                    'Your question,\nanswered with evidence.',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      height: 1.2,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  for (final item in [
                                    ('01', 'Relevant web sources'),
                                    ('02', 'Five focused findings'),
                                    ('03', 'A report made for you'),
                                  ])
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 13,
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            item.$1,
                                            style: const TextStyle(
                                              color: Color(0xFF80F0E1),
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            item.$2,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  const SizedBox(height: 10),
                                  Container(height: 1, color: Colors.white24),
                                  const SizedBox(height: 15),
                                  const Text(
                                    'SEARCH  →  REVIEW  →  SYNTHESIZE  →  REPORT',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: .8,
                                    ),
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
                        const SizedBox(height: 28),
                        Center(
                          child: TextButton.icon(
                            onPressed: () => setState(() => signingIn = true),
                            icon: const Icon(Icons.login_rounded),
                            label: const Text(
                              'Ready to start? Continue with Google',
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

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final user = Supabase.instance.client.auth.currentUser!;
    final data = await Supabase.instance.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();

    if (data['date_of_birth'] != null) {
      dob = DateTime.tryParse(data['date_of_birth']);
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

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Card(
                margin: const EdgeInsets.all(24),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 42,
                        backgroundImage: avatar is String
                            ? NetworkImage(avatar)
                            : null,
                        child: avatar == null
                            ? const Icon(Icons.person, size: 40)
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        name.toString(),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(user.email ?? ''),
                      const SizedBox(height: 22),
                      Text(
                        dob == null
                            ? 'Date of birth not set'
                            : 'Date of birth: ${dob!.day}/${dob!.month}/${dob!.year}',
                      ),
                      TextButton.icon(
                        onPressed: editDob,
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit date of birth'),
                      ),
                      TextButton.icon(
                        onPressed: widget.onMyResearch,
                        icon: const Icon(Icons.folder_open_rounded),
                        label: const Text('My research'),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonal(
                        onPressed: () async {
                          await Supabase.instance.client.auth.signOut();
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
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
