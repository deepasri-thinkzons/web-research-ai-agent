import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Flow: observe session -> load/create profile -> request DOB if missing -> show app.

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
          return const GoogleLoginPage();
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

class _ProfileMetric extends StatelessWidget {
  final String label;
  final int value;
  const _ProfileMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    width: 145,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    decoration: BoxDecoration(
      color: const Color(0xFFF0EDFF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      children: [
        Text(
          '$value',
          style: const TextStyle(
            color: Color(0xFF7656E8),
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF77758F),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class ProfilePage extends StatefulWidget {
  final int researchCount;
  final int insightsGenerated;
  final int sourcesReviewed;

  const ProfilePage({
    super.key,
    this.researchCount = 0,
    this.insightsGenerated = 0,
    this.sourcesReviewed = 0,
  });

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
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'SESSION ANALYTICS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          _ProfileMetric(
                            label: 'Research runs',
                            value: widget.researchCount,
                          ),
                          _ProfileMetric(
                            label: 'Insights generated',
                            value: widget.insightsGenerated,
                          ),
                          _ProfileMetric(
                            label: 'Sources reviewed',
                            value: widget.sourcesReviewed,
                          ),
                        ],
                      ),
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
