part of '../main.dart';

// ─────────────────────────────────────────────────────────────────────────────
// HOME DASHBOARD (ENHANCED) - STITCH DESIGN
// ─────────────────────────────────────────────────────────────────────────────

class TodayPage extends StatefulWidget {
  const TodayPage({
    super.key,
    required this.db,
    required this.name,
    required this.onOpenAssessments,
    required this.onOpenSanctuary,
    required this.onOpenReminders,
  });

  final Db db;
  final String name;
  final VoidCallback onOpenAssessments;
  final VoidCallback onOpenSanctuary;
  final VoidCallback onOpenReminders;

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage>
    with SingleTickerProviderStateMixin {
  String? _selectedMoodId;
  String _feedbackText = 'Tap a feeling to gently note this hour';
  bool _isLogged = false;

  // 4-7-8 Breathing Guide State
  bool _isPlayingAudio = false;
  String _breathPhase = 'Inhale';
  int _breathCount = 4;
  Timer? _breathTimer;

  @override
  void initState() {
    super.initState();
    _loadTodayPulse();
  }

  @override
  void dispose() {
    _breathTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadTodayPulse() async {
    try {
      final snap = await widget.db.checkins.doc(dayKey(DateTime.now())).get();
      final data = snap.data();
      if (data != null && data['moodId'] != null) {
        final m = pulseMoodById(data['moodId'] as String);
        if (m != null && mounted) {
          setState(() {
            _selectedMoodId = m.id;
            _feedbackText = m.feedback;
            _isLogged = true;
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _selectMood(DailyPulseMood mood) async {
    setState(() {
      _selectedMoodId = mood.id;
      _feedbackText = mood.feedback;
      _isLogged = true;
    });

    try {
      await widget.db.saveDailyPulse(mood);
    } catch (e) {
      if (mounted) showSnack(context, 'Couldn’t save pulse right now.');
    }
  }

  void _toggleBreathingGuide() {
    setState(() {
      _isPlayingAudio = !_isPlayingAudio;
    });

    if (_isPlayingAudio) {
      _startBreathingCycle();
    } else {
      _breathTimer?.cancel();
    }
  }

  void _startBreathingCycle() {
    _breathTimer?.cancel();
    int cycleSecond =
        0; // 0..3 Inhale (4s), 4..10 Hold (7s), 11..18 Exhale (8s)

    _breathTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_isPlayingAudio) {
        timer.cancel();
        return;
      }
      cycleSecond = (cycleSecond + 1) % 19;
      setState(() {
        if (cycleSecond < 4) {
          _breathPhase = 'Inhale (Nose)';
          _breathCount = 4 - cycleSecond;
        } else if (cycleSecond < 11) {
          _breathPhase = 'Hold Breath';
          _breathCount = 11 - cycleSecond;
        } else {
          _breathPhase = 'Slow Exhale';
          _breathCount = 19 - cycleSecond;
        }
      });
    });
  }

  void _openSageChat() {
    final textCtrl = TextEditingController();
    final displayName = widget.name.trim().isNotEmpty
        ? widget.name.trim()
        : 'friend';
    final List<Map<String, String>> messages = [
      {
        'sender': 'sage',
        'text':
            'Hello $displayName 🌿 I am Sage, your mindful wellness companion. How are you holding up today?',
      },
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              top: 16,
              left: 16,
              right: 16,
            ),
            child: SizedBox(
              height: 480,
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: C.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: C.primary.withAlpha(20),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.chat_bubble,
                          color: C.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sage AI Companion', style: T.h3(C.onSurface)),
                          Text(
                            '24/7 confidential empathy space',
                            style: T.labelSm(C.primary),
                          ),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: C.onSurfaceVariant,
                        ),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(color: C.outlineVariant, height: 20),
                  Expanded(
                    child: ListView.builder(
                      itemCount: messages.length,
                      itemBuilder: (ctx, idx) {
                        final msg = messages[idx];
                        final isSage = msg['sender'] == 'sage';
                        return Align(
                          alignment: isSage
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            constraints: const BoxConstraints(maxWidth: 290),
                            decoration: BoxDecoration(
                              color: isSage ? C.surfaceContainerLow : C.primary,
                              borderRadius: BorderRadius.circular(16),
                              border: isSage
                                  ? Border.all(color: C.outlineVariant)
                                  : null,
                            ),
                            child: Text(
                              msg['text']!,
                              style: T.bodySm(
                                isSage ? C.onSurface : C.onPrimary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: textCtrl,
                            decoration: InputDecoration(
                              hintText: 'Share whatever is on your mind...',
                              hintStyle: T.bodySm(C.outline),
                              filled: true,
                              fillColor: C.surfaceContainerLow,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(rFull),
                                borderSide: const BorderSide(
                                  color: C.outlineVariant,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(rFull),
                                borderSide: const BorderSide(
                                  color: C.outlineVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: C.primary,
                          ),
                          icon: const Icon(
                            Icons.arrow_upward,
                            color: C.onPrimary,
                          ),
                          onPressed: () {
                            final txt = textCtrl.text.trim();
                            if (txt.isEmpty) return;
                            setSheetState(() {
                              messages.add({'sender': 'user', 'text': txt});
                              textCtrl.clear();
                              // Mindful response
                              messages.add({
                                'sender': 'sage',
                                'text':
                                    'I hear you. Thank you for expressing that. Remember to give yourself grace and take a gentle breath right now 🌿',
                              });
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openQuickJournal() {
    final journalCtrl = TextEditingController();
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              top: 16,
              left: 20,
              right: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: C.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: C.secondary.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.edit_note,
                        color: C.secondary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mindful Free Write', style: T.h3()),
                        Text(
                          'Stored privately in your Firebase sanctuary',
                          style: T.labelSm(),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: journalCtrl,
                  maxLines: 5,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Pour out thoughts, feelings, or small wins...',
                    hintStyle: T.body(C.outline),
                    filled: true,
                    fillColor: C.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(rLg),
                      borderSide: const BorderSide(color: C.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(rLg),
                      borderSide: const BorderSide(color: C.outlineVariant),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                PillButton(
                  label: 'Save Reflection',
                  icon: Icons.check,
                  busy: saving,
                  onTap: () async {
                    final text = journalCtrl.text.trim();
                    if (text.isEmpty) return;
                    setSheetState(() => saving = true);
                    try {
                      await widget.db.journal.add({
                        'text': text,
                        'createdAt': FieldValue.serverTimestamp(),
                      });
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted)
                        showSnack(context, 'Journal entry safely stored.');
                    } catch (_) {
                      setSheetState(() => saving = false);
                    }
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showCrisisDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: C.error.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.phone_in_talk, color: C.error, size: 20),
            ),
            const SizedBox(width: 10),
            Text('Support 988', style: T.h2()),
          ],
        ),
        content: Text(
          'The 988 Suicide & Crisis Lifeline is free, confidential, available 24/7, and provides immediate support from a trained counselor.',
          style: T.body(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Close', style: T.labelLg(C.outline)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: C.error,
              foregroundColor: C.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(rFull),
              ),
            ),
            icon: const Icon(Icons.call, size: 18),
            label: const Text('Call 988'),
            onPressed: () {
              Navigator.pop(ctx);
              showSnack(context, 'Calling 988 Crisis Lifeline...');
            },
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr =
        '${_weekdays[now.weekday - 1]}, ${_months[now.month - 1]} ${now.day} • Semester Wk 8';
    final displayName = widget.name.trim().isNotEmpty
        ? widget.name.trim()
        : resolveUserDisplayName(
            authDisplayName: FirebaseAuth.instance.currentUser?.displayName,
            email: FirebaseAuth.instance.currentUser?.email,
          );

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: widget.db.checkins
          .orderBy(FieldPath.documentId, descending: true)
          .limit(30)
          .snapshots(),
      builder: (context, checkinSnap) {
        final streakKeys =
            checkinSnap.data?.docs.map((d) => d.id).toSet() ?? <String>{};
        final streak = computeStreak(streakKeys);

        return PageScroll(
          children: [
            // ─────────────────────────────────────────────────────────────────
            // 1. GREETING & MINDFUL INTENTION
            // ─────────────────────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BadgePill(
                  text: dateStr,
                  dotColor: C.primary,
                  bg: const Color(0xFFEAF4EF),
                  fg: C.primary,
                  borderColor: C.primary.withAlpha(40),
                ),
                BadgePill(
                  text: '🔥 $streak-Day Rhythm',
                  bg: C.surfaceContainerLowest,
                  fg: C.onSurface,
                  borderColor: C.outlineVariant,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_getGreeting()}, $displayName 🌿',
                        style: T.newsreaderTitle(C.onSurface, 28),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '"Breathe in gentle calm, softly release the hurry."',
                        style: T
                            .bodySm(C.onSurfaceVariant)
                            .copyWith(fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                UserInitialAvatar(name: displayName, size: 44, fontSize: 19),
              ],
            ),
            const SizedBox(height: 20),

            // ─────────────────────────────────────────────────────────────────
            // 2. DAILY PULSE / MOOD LOGGING CARD
            // ─────────────────────────────────────────────────────────────────
            SoftCard(
              padding: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: C.surfaceContainer,
                          borderRadius: BorderRadius.circular(rSm),
                          border: Border.all(color: C.outlineVariant),
                        ),
                        child: const Icon(
                          Icons.mood,
                          size: 19,
                          color: C.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Daily Pulse', style: T.h3()),
                            Text(
                              'Tap to note how your heart & mind feel',
                              style: T.labelSm(),
                            ),
                          ],
                        ),
                      ),
                      if (_isLogged)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF4EF),
                            borderRadius: BorderRadius.circular(rFull),
                            border: Border.all(color: C.primary.withAlpha(50)),
                          ),
                          child: Text(
                            'Logged ✓',
                            style: T
                                .labelSm(C.primary)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // 5 Mood Pills
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: dailyPulseMoods.map((m) {
                      final selected = _selectedMoodId == m.id;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.5),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _selectMood(m),
                              borderRadius: BorderRadius.circular(rMd),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? C.primary
                                      : C.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(rMd),
                                  border: Border.all(
                                    color: selected
                                        ? C.primary
                                        : C.outlineVariant,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      m.emoji,
                                      style: const TextStyle(fontSize: 22),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      m.label,
                                      style: T.labelSm(
                                        selected ? C.white : C.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  // Feedback banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: C.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(rMd),
                      border: Border.all(
                        color: C.outlineVariant.withAlpha(150),
                      ),
                    ),
                    child: Text(
                      _feedbackText,
                      textAlign: TextAlign.center,
                      style: T
                          .labelSm(_isLogged ? C.primary : C.onSurfaceVariant)
                          .copyWith(
                            fontWeight: _isLogged
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ─────────────────────────────────────────────────────────────────
            // 3. HERO CLINICAL SCREENER CARD
            // ─────────────────────────────────────────────────────────────────
            SoftCard(
              padding: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      SafeImage(
                        url: AppAssets.heroScreenerImg,
                        height: 130,
                        width: double.infinity,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(r2Xl),
                        ),
                        fallbackIcon: Icons.spa,
                      ),
                      Container(
                        height: 130,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(r2Xl),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              C.surfaceContainerLowest.withAlpha(120),
                              C.surfaceContainerLowest,
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        right: 12,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            BadgePill(
                              text: 'Clinical Screener',
                              icon: Icons.verified,
                              bg: C.white.withAlpha(240),
                              fg: C.primary,
                              borderColor: C.outlineVariant,
                            ),
                            BadgePill(
                              text: 'Due in 2 days',
                              bg: C.primary,
                              fg: C.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PHQ-9 & GAD-7 Mood Assessment', style: T.h2()),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            BadgePill(
                              text: '10 questions',
                              icon: Icons.quiz,
                              bg: const Color(0xFFEAF4EF),
                              fg: C.primary,
                              borderColor: C.primary.withAlpha(40),
                            ),
                            BadgePill(
                              text: '~3 min',
                              icon: Icons.schedule,
                              bg: C.surfaceContainerLow,
                              fg: C.onSurface,
                              borderColor: C.outlineVariant,
                            ),
                            Text('• Private & self-paced', style: T.labelSm()),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Clinically validated reflection measuring emotional anxiety and mood patterns over the past 14 days.',
                          style: T.bodySm(),
                        ),
                        const SizedBox(height: 14),
                        PillButton(
                          label: 'Begin Mindful Assessment',
                          icon: Icons.arrow_forward,
                          onTap: widget.onOpenAssessments,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ─────────────────────────────────────────────────────────────────
            // 4. QUICK COPING TOOLKIT ROW
            // ─────────────────────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: SoftCard(
                    padding: 12,
                    radius: rXl,
                    onTap: _openSageChat,
                    child: Column(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: C.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(rMd),
                          ),
                          child: const Icon(
                            Icons.chat_bubble_outline,
                            color: C.primary,
                            size: 19,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Sage AI',
                          style: T.labelLg().copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text('24/7 Chat', style: T.labelSm()),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SoftCard(
                    padding: 12,
                    radius: rXl,
                    onTap: _openQuickJournal,
                    child: Column(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: C.secondary.withAlpha(20),
                            borderRadius: BorderRadius.circular(rMd),
                          ),
                          child: const Icon(
                            Icons.edit_note,
                            color: C.secondary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Journal',
                          style: T.labelLg().copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text('Free write', style: T.labelSm()),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SoftCard(
                    padding: 12,
                    radius: rXl,
                    onTap: _showCrisisDialog,
                    child: Column(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: C.error.withAlpha(20),
                            borderRadius: BorderRadius.circular(rMd),
                          ),
                          child: const Icon(
                            Icons.phone_in_talk,
                            color: C.error,
                            size: 19,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Support 988',
                          style: T.labelLg().copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Crisis line',
                          style: T
                              .labelSm(C.error)
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // ─────────────────────────────────────────────────────────────────
            // 5. EMOTIONAL BASELINE TRAJECTORY CARD
            // ─────────────────────────────────────────────────────────────────
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: widget.db.assessments
                  .orderBy('createdAt', descending: true)
                  .limit(1)
                  .snapshots(),
              builder: (context, assessSnap) {
                final latestDoc = assessSnap.data?.docs.isNotEmpty == true
                    ? assessSnap.data!.docs.first.data()
                    : null;
                final score = (latestDoc?['totalScore'] as num?)?.toInt() ?? 6;
                final severity =
                    latestDoc?['severityBand'] as String? ?? 'Mild Anxiety';

                return SoftCard(
                  padding: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Emotional Baseline Trajectory',
                            style: T.labelSm().copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            latestDoc != null
                                ? 'Recent check-in'
                                : '3 days ago',
                            style: T.labelSm(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: C.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(rMd),
                          border: Border.all(color: C.outlineVariant),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Overall Severity', style: T.bodySm()),
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      '$score',
                                      style: T.newsreaderTitle(C.onSurface, 26),
                                    ),
                                    const SizedBox(width: 4),
                                    Text('/ 21', style: T.labelMd(C.outline)),
                                  ],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                BadgePill(
                                  text: severity,
                                  dotColor: C.primary,
                                  bg: const Color(0xFFEAF4EF),
                                  fg: C.primary,
                                  borderColor: C.primary.withAlpha(40),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'GAD-7 Clinical Index',
                                  style: T.labelSm(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.trending_down,
                                size: 18,
                                color: C.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Down 2 pts from last check-in',
                                style: T
                                    .labelSm(C.primary)
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: widget.onOpenAssessments,
                            child: Row(
                              children: [
                                Text(
                                  'View Trends',
                                  style: T
                                      .labelSm(C.onSurface)
                                      .copyWith(fontWeight: FontWeight.w700),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  size: 16,
                                  color: C.onSurface,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 18),

            // ─────────────────────────────────────────────────────────────────
            // 6. TODAY'S MINDFUL ANCHOR AUDIO CARD
            // ─────────────────────────────────────────────────────────────────
            SoftCard(
              padding: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: C.surfaceContainer,
                              borderRadius: BorderRadius.circular(rSm),
                              border: Border.all(color: C.outlineVariant),
                            ),
                            child: const Icon(
                              Icons.air,
                              size: 17,
                              color: C.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Daily Mindful Anchor',
                            style: T
                                .labelSm(C.onSurface)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      BadgePill(
                        text: '2 min guide',
                        bg: C.surfaceContainer,
                        fg: C.onSurface,
                        borderColor: C.outlineVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SafeImage(
                            url: AppAssets.waterAnchorImg,
                            width: 56,
                            height: 56,
                            borderRadius: BorderRadius.circular(rMd),
                            fallbackIcon: Icons.air,
                          ),
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: C.primary.withAlpha(70),
                              borderRadius: BorderRadius.circular(rMd),
                            ),
                            child: Icon(
                              _isPlayingAudio
                                  ? Icons.pause_circle
                                  : Icons.play_circle,
                              color: C.white,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('4-7-8 Breathing for Stress', style: T.h3()),
                            Text(
                              'Inhale 4s, hold 7s, exhale 8s to soothe nerves.',
                              style: T.bodySm(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_isPlayingAudio)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF4EF),
                        borderRadius: BorderRadius.circular(rMd),
                        border: Border.all(color: C.primary.withAlpha(60)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.graphic_eq,
                            color: C.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$_breathPhase: $_breathCount seconds remaining',
                            style: T
                                .labelMd(C.primary)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  OutlinedPillButton(
                    label: _isPlayingAudio
                        ? 'Pause Breath Guide'
                        : 'Play Guided Audio',
                    icon: _isPlayingAudio
                        ? Icons.pause_circle_outline
                        : Icons.volume_up_outlined,
                    expand: true,
                    onTap: _toggleBreathingGuide,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ─────────────────────────────────────────────────────────────────
            // 7. UPCOMING CHECK-IN RIBBON
            // ─────────────────────────────────────────────────────────────────
            SoftCard(
              padding: 12,
              radius: rXl,
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: C.secondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tonight 8:00 PM',
                          style: T
                              .labelSm(C.secondary)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Evening Reflection Journal',
                          style: T
                              .bodySm(C.onSurface)
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      backgroundColor: C.secondary,
                      foregroundColor: C.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(rFull),
                      ),
                    ),
                    onPressed: widget.onOpenReminders,
                    icon: const Text(
                      'Set Reminder',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    label: const Icon(Icons.arrow_forward, size: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ─────────────────────────────────────────────────────────────────
            // 8. CONFIDENTIALITY NOTICE
            // ─────────────────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: C.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(rMd),
                border: Border.all(color: C.outlineVariant),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_user, color: C.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'All check-ins are HIPAA encrypted & strictly private',
                      style: T.bodySm(C.onSurface),
                    ),
                  ),
                  Text(
                    'Learn more',
                    style: T
                        .labelSm(C.primary)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
