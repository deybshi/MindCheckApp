part of '../main.dart';

// ─────────────────────────────────────────────────────────────────────────────
// APP + AUTH + SHELL (STITCH DESIGN SYSTEM)
// ─────────────────────────────────────────────────────────────────────────────

class MindCheckApp extends StatefulWidget {
  const MindCheckApp({super.key});

  @override
  State<MindCheckApp> createState() => _MindCheckAppState();
}

class _MindCheckAppState extends State<MindCheckApp> {
  late final Future<void> _initialization = _initializeFirebase();

  Future<void> _initializeFirebase() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await Future<void>.delayed(const Duration(milliseconds: 900));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MindCheck Wellness App',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: C.background,
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: C.primary,
              brightness: Brightness.light,
            ).copyWith(
              primary: C.primary,
              onPrimary: C.onPrimary,
              secondary: C.secondary,
              surface: C.surface,
              onSurface: C.onSurface,
              error: C.error,
            ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
      ),
      home: FutureBuilder<void>(
        future: _initialization,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return StartupErrorScreen(error: snapshot.error!);
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const StartupSplashScreen();
          }
          return const AuthGate();
        },
      ),
    );
  }
}

class StartupSplashScreen extends StatelessWidget {
  const StartupSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF173B2D),
      body: Center(
        child: Image(
          image: AssetImage('assets/splash_screen.jpg'),
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
          semanticLabel: 'MindCheck splash screen',
        ),
      ),
    );
  }
}

class StartupErrorScreen extends StatelessWidget {
  const StartupErrorScreen({required this.error, super.key});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('MindCheck could not start', style: T.h2()),
              const SizedBox(height: 8),
              Text(
                'Firebase initialization failed: $error',
                textAlign: TextAlign.center,
                style: T.bodySm(C.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.hasError) {
          return const AuthPage(
            message: 'Couldn’t verify sign-in. Please try again.',
          );
        }
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: C.background,
            body: Center(child: CircularProgressIndicator(color: C.primary)),
          );
        }
        final user = snap.data;
        if (user == null || user.isAnonymous) {
          return const AuthPage();
        }

        final userDb = Db(user.uid);

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: userDb.userDoc.snapshots(),
          builder: (context, profileSnap) {
            if (profileSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: C.background,
                body: Center(
                  child: CircularProgressIndicator(color: C.primary),
                ),
              );
            }

            final resolvedName = resolveUserDisplayName(
              profileData: profileSnap.data?.data(),
              authDisplayName: user.displayName,
              email: user.email,
            );

            return Shell(db: userDb, userName: resolvedName);
          },
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WELCOME & SIGN-IN (SCREEN 1 - STITCH DESIGN)
// ─────────────────────────────────────────────────────────────────────────────

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, this.message, this.showSignOut = false});

  final String? message;
  final bool showSignOut;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _isSignUp = false;
  bool _busy = false;
  bool _obscurePassword = true;
  bool _rememberMe = true;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String _authError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'The email or password is incorrect.';
      case 'email-already-in-use':
        return 'An account already exists for this email. Sign in instead.';
      case 'weak-password':
        return 'Choose a stronger password (at least 6 characters).';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final auth = FirebaseAuth.instance;
      if (_isSignUp) {
        final cred = await auth.createUserWithEmailAndPassword(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
        final uid = cred.user!.uid;
        final db = Db(uid);
        final preferredName = _nameCtrl.text.trim();
        await db.userDoc.set({
          if (preferredName.isNotEmpty) 'name': preferredName,
          'email': _emailCtrl.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        // Update Auth display name as well
        if (preferredName.isNotEmpty) {
          try {
            await cred.user!.updateDisplayName(preferredName);
          } catch (_) {}
        }

        // Seed initial demo notifications and reminders
        await db.seedInitialDataIfNeeded();
      } else {
        final cred = await auth.signInWithEmailAndPassword(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
        final db = Db(cred.user!.uid);
        await db.seedInitialDataIfNeeded();
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _error = _authError(error));
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Could not authenticate. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      showSnack(context, 'Please enter your email address first.');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) showSnack(context, 'Password reset link sent to $email.');
    } catch (_) {
      if (mounted) showSnack(context, 'Couldn’t send reset email right now.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final msg = _error ?? widget.message;

    return Scaffold(
      backgroundColor: C.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compactWidth = constraints.maxWidth < 360;
            final horizontalPadding = compactWidth ? 16.0 : 20.0;
            final cardPadding = compactWidth ? 18.0 : 24.0;
            final logoSize = (constraints.maxWidth * 0.36)
                .clamp(104.0, 128.0)
                .toDouble();

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 24,
                ),
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    children: [
                      // ─────────────────────────────────────────────────────────
                      // GENTLE EMPATHY EMBLEM & HEADER
                      // ─────────────────────────────────────────────────────────
                      Container(
                        width: logoSize,
                        height: logoSize,
                        decoration: BoxDecoration(
                          color: C.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(rLg),
                          border: Border.all(color: C.outlineVariant),
                          boxShadow: cardShadow,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: const Image(
                          image: AssetImage('assets/LOGO.jpg'),
                          fit: BoxFit.contain,
                          semanticLabel: 'MindCheck logo',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'GENTLE MENTAL HEALTH CARE',
                        style: T
                            .labelSm(C.secondary)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Welcome to MindCheck',
                        style: T.newsreaderTitle(C.onSurface, 30),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Your safe space for emotional clarity and mindful balance.',
                        style: T.bodySm(C.onSurfaceVariant),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // ─────────────────────────────────────────────────────────
                      // TAB SWITCHER ([Sign In] vs [Create Account])
                      // ─────────────────────────────────────────────────────────
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: C.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(rFull),
                          border: Border.all(color: C.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(() {
                                  _isSignUp = false;
                                  _error = null;
                                }),
                                borderRadius: BorderRadius.circular(rFull),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: !_isSignUp
                                        ? C.primary
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(rFull),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (!compactWidth) ...[
                                        Icon(
                                          Icons.lock_open,
                                          size: 16,
                                          color: !_isSignUp
                                              ? C.white
                                              : C.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      Text(
                                        'Sign In',
                                        style: T.labelMd(
                                          !isSignUp()
                                              ? C.white
                                              : C.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(() {
                                  _isSignUp = true;
                                  _error = null;
                                }),
                                borderRadius: BorderRadius.circular(rFull),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _isSignUp
                                        ? C.primary
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(rFull),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (!compactWidth) ...[
                                        Icon(
                                          Icons.person_add,
                                          size: 16,
                                          color: _isSignUp
                                              ? C.white
                                              : C.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      Flexible(
                                        child: Text(
                                          'Create Account',
                                          style: T.labelMd(
                                            isSignUp()
                                                ? C.white
                                                : C.onSurfaceVariant,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ─────────────────────────────────────────────────────────
                      // INTERACTIVE FORM CONTAINER
                      // ─────────────────────────────────────────────────────────
                      SoftCard(
                        padding: cardPadding,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (msg != null) ...[
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: C.errorContainer,
                                    borderRadius: BorderRadius.circular(rMd),
                                  ),
                                  child: Text(
                                    msg,
                                    style: T.labelSm(C.onErrorContainer),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Preferred Name field (if Sign Up)
                              if (_isSignUp) ...[
                                Text(
                                  'Preferred Name *',
                                  style: T.labelSm(C.onSurfaceVariant),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _nameCtrl,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: _inputDecoration(
                                    hint: 'How may we address you?',
                                    prefixIcon: Icons.sentiment_satisfied_alt,
                                  ),
                                  validator: (val) =>
                                      val == null || val.trim().isEmpty
                                      ? 'Enter your preferred name'
                                      : null,
                                ),
                                const SizedBox(height: 16),
                              ],

                              // Email Field
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Email Address',
                                    style: T.labelSm(C.onSurfaceVariant),
                                  ),
                                  Text(
                                    'Encrypted',
                                    style: T
                                        .labelSm(C.secondary)
                                        .copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                decoration: _inputDecoration(
                                  hint: 'you@sanctuary.me',
                                  prefixIcon: Icons.mail_outline,
                                ),
                                validator: (val) =>
                                    val == null || !val.contains('@')
                                    ? 'Enter a valid email'
                                    : null,
                              ),
                              const SizedBox(height: 16),

                              // Password Field
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Password',
                                    style: T.labelSm(C.onSurfaceVariant),
                                  ),
                                  if (_isSignUp)
                                    Text(
                                      'Min 6 characters',
                                      style: T.labelSm(C.outline),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _passwordCtrl,
                                obscureText: _obscurePassword,
                                decoration: _inputDecoration(
                                  hint: '••••••••••••',
                                  prefixIcon: Icons.vpn_key_outlined,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: C.outline,
                                      size: 18,
                                    ),
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                  ),
                                ),
                                validator: (val) =>
                                    val == null || val.length < 6
                                    ? 'Password must be at least 6 characters'
                                    : null,
                              ),
                              const SizedBox(height: 12),

                              // Remember Me & Forgot Password Row
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => setState(
                                        () => _rememberMe = !_rememberMe,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            _rememberMe
                                                ? Icons.check_box
                                                : Icons.check_box_outline_blank,
                                            size: 18,
                                            color: _rememberMe
                                                ? C.primary
                                                : C.outline,
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              'Remember me',
                                              style: T.labelSm(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (!_isSignUp)
                                    Expanded(
                                      child: TextButton(
                                        style: TextButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          minimumSize: const Size(0, 48),
                                        ),
                                        onPressed: _forgotPassword,
                                        child: Text(
                                          'Forgot Password?',
                                          style: T
                                              .labelSm(C.primary)
                                              .copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.end,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Primary Action Button
                              PillButton(
                                label: _isSignUp
                                    ? 'Create Safe Profile'
                                    : 'Continue to MindCheck',
                                icon: Icons.arrow_forward,
                                busy: _busy,
                                onTap: _submit,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ─────────────────────────────────────────────────────────
                      // DIVIDER
                      // ─────────────────────────────────────────────────────────
                      Row(
                        children: [
                          const Expanded(
                            child: Divider(color: C.outlineVariant),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'OR SIGN IN SEAMLESSLY',
                              style: T
                                  .labelSm(C.outline)
                                  .copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          const Expanded(
                            child: Divider(color: C.outlineVariant),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ─────────────────────────────────────────────────────────
                      // SOCIAL QUICK LOGIN BUTTONS
                      // ─────────────────────────────────────────────────────────
                      OutlinedPillButton(
                        label: 'Continue with Google',
                        icon: Icons.g_mobiledata,
                        expand: true,
                        onTap: () => showSnack(
                          context,
                          'Google Sign-in: Please sign in with your student email above.',
                        ),
                      ),
                      const SizedBox(height: 18),

                      // ─────────────────────────────────────────────────────────
                      // PRIVACY PROMISE REASSURANCE PILL
                      // ─────────────────────────────────────────────────────────
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: C.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(rMd),
                          border: Border.all(color: C.outlineVariant),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.verified_user,
                              size: 18,
                              color: C.primary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                '100% confidential & clinically validated self-care tools.',
                                style: T.labelSm(C.onSurfaceVariant),
                                textAlign: TextAlign.center,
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
          },
        ),
      ),
    );
  }

  bool isSignUp() => _isSignUp;

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: T.bodySm(C.outline),
      filled: true,
      fillColor: C.surfaceContainerLow,
      prefixIcon: Icon(prefixIcon, color: C.outline, size: 20),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(rLg),
        borderSide: const BorderSide(color: C.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(rLg),
        borderSide: const BorderSide(color: C.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(rLg),
        borderSide: const BorderSide(color: C.primary, width: 1.5),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// APP SHELL WITH FLOATING BOTTOM NAVIGATION (STITCH DESIGN)
// ─────────────────────────────────────────────────────────────────────────────

class Shell extends StatefulWidget {
  const Shell({super.key, required this.db, required this.userName});
  final Db db;
  final String userName;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tabIndex = 0;
  late Db db;

  @override
  void initState() {
    super.initState();
    db = widget.db;
    db.seedInitialDataIfNeeded();
  }

  @override
  void didUpdateWidget(Shell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.db.currentUid != oldWidget.db.currentUid) {
      db = widget.db;
      db.seedInitialDataIfNeeded();
    }
  }

  void _switchTab(int index) {
    setState(() => _tabIndex = index);
  }

  String _getHeaderTitle() {
    switch (_tabIndex) {
      case 0:
        return 'MindCheck';
      case 1:
        return 'Active Assessment';
      case 2:
        return 'Wellness Sanctuary';
      case 3:
        return 'Reminders';
      case 4:
        return 'User Profile & Settings';
      default:
        return 'MindCheck';
    }
  }

  String? _getHeaderSubtitle() {
    switch (_tabIndex) {
      case 0:
        return 'Mental Wellbeing';
      case 1:
        return 'Clinically Validated';
      case 2:
        return 'Coping Toolkit';
      case 3:
        return 'Sync Active';
      case 4:
        return 'Student Sanctuary';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.userName;

    return Scaffold(
      backgroundColor: C.background,
      body: Stack(
        children: [
          // ─────────────────────────────────────────────────────────────
          // MAIN PAGES IN INDEXED STACK
          // ─────────────────────────────────────────────────────────────
          Column(
            children: [
              AppHeader(
                title: _getHeaderTitle(),
                subtitle: _getHeaderSubtitle(),
                userName: name,
                showBack: _tabIndex == 1,
                onBack: () => _switchTab(0),
                onNotificationTap: () => _switchTab(3),
                onProfileTap: () => _switchTab(4),
              ),
              Expanded(
                child: IndexedStack(
                  index: _tabIndex,
                  children: [
                    TodayPage(
                      db: db,
                      name: name,
                      onOpenAssessments: () => _switchTab(1),
                      onOpenSanctuary: () => _switchTab(2),
                      onOpenReminders: () => _switchTab(3),
                    ),
                    AssessmentPage(
                      db: db,
                      onCompleteReturn: () => _switchTab(0),
                    ),
                    SanctuaryPage(db: db),
                    RemindersPage(
                      db: db,
                      onOpenAssessments: () => _switchTab(1),
                      onOpenSanctuary: () => _switchTab(2),
                    ),
                    ProfilePage(
                      db: db,
                      name: name,
                      onSignOut: () => FirebaseAuth.instance.signOut(),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ─────────────────────────────────────────────────────────────
          // FLOATING ROUNDED PILL BOTTOM NAV (STITCH DESIGN)
          // ─────────────────────────────────────────────────────────────
          Positioned(
            bottom: MediaQuery.viewPaddingOf(context).bottom + 8,
            left: 12,
            right: 12,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(rFull),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      height: 64,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: C.surfaceContainerLowest.withAlpha(240),
                        borderRadius: BorderRadius.circular(rFull),
                        border: Border.all(color: C.outlineVariant),
                        boxShadow: floatingNavShadow,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildNavTab(0, Icons.grid_view, 'Home'),
                          _buildNavTab(
                            1,
                            Icons.assignment_turned_in,
                            'Screeners',
                          ),
                          _buildNavTab(2, Icons.spa, 'Sanctuary'),
                          _buildNavTab(3, Icons.notifications, 'Reminders'),
                          _buildNavTab(4, Icons.person, 'Profile'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavTab(int index, IconData icon, String label) {
    final active = _tabIndex == index;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _switchTab(index),
          borderRadius: BorderRadius.circular(rFull),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: active ? C.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(rFull),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: active ? C.white : C.onSurfaceVariant,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: T
                      .labelSm(active ? C.white : C.onSurfaceVariant)
                      .copyWith(
                        fontSize: 10,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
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
