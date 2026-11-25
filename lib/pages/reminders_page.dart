part of '../main.dart';

// ─────────────────────────────────────────────────────────────────────────────
// REMINDERS & ACTIVITY FEED - STITCH DESIGN
// ─────────────────────────────────────────────────────────────────────────────

class RemindersPage extends StatefulWidget {
  const RemindersPage({
    super.key,
    required this.db,
    required this.onOpenAssessments,
    required this.onOpenSanctuary,
  });

  final Db db;
  final VoidCallback onOpenAssessments;
  final VoidCallback onOpenSanctuary;

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  String _activeFilter = 'all';

  // Fallback defaults if not yet created in Firestore
  bool _dailyEvening = true;
  bool _weeklyReflection = true;

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    try {
      final snap = await widget.db.reminders.get();
      for (final doc in snap.docs) {
        if (doc.id == 'daily_evening') {
          _dailyEvening = doc.data()['active'] != false;
        } else if (doc.id == 'weekly_reflection') {
          _weeklyReflection = doc.data()['active'] != false;
        }
      }
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _toggleDailyEvening(bool val) async {
    setState(() => _dailyEvening = val);
    try {
      await widget.db.reminders.doc('daily_evening').set({
        'title': 'Daily Evening Check-in',
        'time': '8:30 PM',
        'schedule': 'Mon – Sun (Daily)',
        'active': val,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> _toggleWeeklyReflection(bool val) async {
    setState(() => _weeklyReflection = val);
    try {
      await widget.db.reminders.doc('weekly_reflection').set({
        'title': 'Weekly Wellness Reflection',
        'time': 'Sundays, 10:00 AM',
        'schedule': '15 min journal',
        'active': val,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> _markAllRead() async {
    try {
      final snap = await widget.db.notifications
          .where('unread', isEqualTo: true)
          .get();
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in snap.docs) {
        batch.update(doc.reference, {'unread': false});
      }
      await batch.commit();
      if (mounted) showSnack(context, 'All notifications marked as read.');
    } catch (_) {}
  }

  void _showAddReminderSheet() {
    final titleCtrl = TextEditingController(text: 'Afternoon Breath Pause');
    final timeCtrl = TextEditingController(text: '3:00 PM');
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
            child: SingleChildScrollView(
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
                  Text('Set New Check-in Reminder', style: T.h2()),
                  const SizedBox(height: 4),
                  Text(
                    'A gentle cue for your mind and body',
                    style: T.bodySm(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: 'Reminder Title',
                      labelStyle: T.labelSm(),
                      filled: true,
                      fillColor: C.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(rMd),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: timeCtrl,
                    decoration: InputDecoration(
                      labelText: 'Time / Cadence',
                      labelStyle: T.labelSm(),
                      filled: true,
                      fillColor: C.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(rMd),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PillButton(
                    label: 'Add Reminder',
                    icon: Icons.check,
                    busy: saving,
                    onTap: () async {
                      final title = titleCtrl.text.trim();
                      final time = timeCtrl.text.trim();
                      if (title.isEmpty || time.isEmpty) return;
                      setSheetState(() => saving = true);
                      try {
                        await widget.db.reminders.add({
                          'title': title,
                          'time': time,
                          'schedule': 'Custom',
                          'active': true,
                          'createdAt': FieldValue.serverTimestamp(),
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted)
                          showSnack(context, 'New reminder scheduled.');
                      } catch (_) {
                        setSheetState(() => saving = false);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            // 1. PAGE HEADER SUMMARY
            // ─────────────────────────────────────────────────────────────────
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  'AWARENESS & CARE CADENCE',
                  style: T
                      .labelSm(C.primary)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                BadgePill(
                  text: 'Sync active',
                  dotColor: C.primary,
                  bg: C.surfaceContainerLowest,
                  fg: C.onSurfaceVariant,
                  borderColor: C.outlineVariant,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Reminders & Activity Feed',
              style: T.newsreaderTitle(C.onSurface, 28),
            ),
            const SizedBox(height: 4),
            Text(
              'Stay connected with your mindful habits at a gentle, self-paced cadence.',
              style: T.bodySm(),
            ),
            const SizedBox(height: 18),

            // ─────────────────────────────────────────────────────────────────
            // 2. WARM MINDFULNESS STREAK GRAPHIC CARD
            // ─────────────────────────────────────────────────────────────────
            SoftCard(
              padding: 18,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.spa, color: C.primary, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Gentle Consistency',
                              style: T
                                  .labelSm(C.primary)
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$streak-Day Wellness Rhythm',
                          style: T.h2(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Small reflections create profound groundedness over time.',
                          style: T.bodySm(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Circular Progress Ring Graphic
                  SizedBox(
                    width: ResponsiveMetrics.dimension(context, 76),
                    height: ResponsiveMetrics.dimension(context, 76),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: ResponsiveMetrics.dimension(context, 76),
                          height: ResponsiveMetrics.dimension(context, 76),
                          child: CircularProgressIndicator(
                            value: (streak.clamp(1, 7)) / 7.0,
                            strokeWidth: 6,
                            backgroundColor: C.outlineVariant,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              C.primary,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$streak',
                              style: T.h2().copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1,
                              ),
                            ),
                            Text(
                              'DAYS',
                              style: T.labelSm().copyWith(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ─────────────────────────────────────────────────────────────────
            // 3. SCHEDULED ROUTINE / REMINDER CONTROLS CARD
            // ─────────────────────────────────────────────────────────────────
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 6,
              children: [
                Row(
                  children: [
                    const Icon(Icons.alarm_on, color: C.primary, size: 20),
                    const SizedBox(width: 6),
                    Text('Scheduled Routine', style: T.h3()),
                  ],
                ),
                BadgePill(
                  text:
                      '${(_dailyEvening ? 1 : 0) + (_weeklyReflection ? 1 : 0)} Enabled',
                  bg: C.surfaceContainer,
                  fg: C.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 10),
            SoftCard(
              padding: 16,
              child: Column(
                children: [
                  // Item 1: Daily Evening Check-in
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: C.surfaceContainer,
                          borderRadius: BorderRadius.circular(rMd),
                        ),
                        child: const Icon(
                          Icons.nightlight_round,
                          color: C.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Daily Evening Check-in',
                                    style: T.labelLg().copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                if (_dailyEvening)
                                  BadgePill(
                                    text: 'Active',
                                    bg: C.surfaceContainer,
                                    fg: C.primary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                  ),
                              ],
                            ),
                            Text(
                              '8:30 PM • Mon – Sun (Daily)',
                              style: T.bodySm(),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _dailyEvening,
                        activeTrackColor: C.primary,
                        onChanged: _toggleDailyEvening,
                      ),
                    ],
                  ),
                  const Divider(color: C.outlineVariant, height: 20),
                  // Item 2: Weekly Wellness Reflection
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDEEDE4),
                          borderRadius: BorderRadius.circular(rMd),
                        ),
                        child: const Icon(
                          Icons.self_improvement,
                          color: Color(0xFF23493B),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Weekly Wellness Reflection',
                                    style: T.labelLg().copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                if (_weeklyReflection)
                                  BadgePill(
                                    text: 'Active',
                                    bg: const Color(0xFFDEEDE4),
                                    fg: const Color(0xFF183E33),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                  ),
                              ],
                            ),
                            Text(
                              'Sundays, 10:00 AM • 15 min journal',
                              style: T.bodySm(),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _weeklyReflection,
                        activeTrackColor: C.primary,
                        onChanged: _toggleWeeklyReflection,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedPillButton(
                    label: 'Set New Check-in Reminder',
                    icon: Icons.add_circle_outline,
                    expand: true,
                    onTap: _showAddReminderSheet,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ─────────────────────────────────────────────────────────────────
            // 4. ACTIVITY & AWARENESS FEED
            // ─────────────────────────────────────────────────────────────────
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 4,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.notifications_active,
                      color: C.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text('Activity & Awareness', style: T.h3()),
                  ],
                ),
                TextButton.icon(
                  onPressed: _markAllRead,
                  icon: const Icon(Icons.done_all, size: 16, color: C.primary),
                  label: Text(
                    'Mark all as read',
                    style: T
                        .labelSm(C.primary)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildFilterChip('all', 'All'),
                  _buildFilterChip('reminders', 'Reminders'),
                  _buildFilterChip('milestones', 'Milestones'),
                  _buildFilterChip('guidance', 'Guidance'),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Live stream of notifications from Firestore
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: widget.db.notifications
                  .orderBy('createdAt', descending: true)
                  .limit(20)
                  .snapshots(),
              builder: (context, notifSnap) {
                final docs = notifSnap.data?.docs ?? [];

                // Filter docs based on selected filter chip
                final filtered = docs.where((d) {
                  if (_activeFilter == 'all') return true;
                  final cat = d.data()['category'] as String?;
                  return cat == _activeFilter;
                }).toList();

                if (filtered.isEmpty) {
                  return SoftCard(
                    padding: 20,
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.notifications_none,
                            size: 32,
                            color: C.outline,
                          ),
                          const SizedBox(height: 8),
                          Text('All caught up!', style: T.h3()),
                          Text(
                            'No new alerts in this section right now.',
                            style: T.bodySm(),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  children: filtered.map((d) {
                    final data = d.data();
                    final title = data['title'] as String? ?? 'Notification';
                    final body = data['body'] as String? ?? '';
                    final timeAgo = data['timeAgo'] as String? ?? 'Recent';
                    final badge = data['badge'] as String? ?? 'Alert';
                    final action = data['action'] as String? ?? 'View';
                    final unread = data['unread'] == true;
                    final category = data['category'] as String? ?? '';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SoftCard(
                        padding: 14,
                        onTap: () {
                          // Handle item tap
                          if (category == 'reminders') {
                            widget.onOpenAssessments();
                          } else if (category == 'guidance') {
                            widget.onOpenSanctuary();
                          }
                          // Mark as read
                          d.reference.update({'unread': false});
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: _getCategoryColor(
                                          category,
                                        ).withAlpha(25),
                                        borderRadius: BorderRadius.circular(
                                          rMd,
                                        ),
                                      ),
                                      child: Icon(
                                        _getCategoryIcon(category),
                                        color: _getCategoryColor(category),
                                        size: 19,
                                      ),
                                    ),
                                    if (unread)
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: C.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: T.labelLg().copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        body,
                                        style: T.bodySm(),
                                        maxLines: 4,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    timeAgo,
                                    style: T
                                        .labelSm(C.primary)
                                        .copyWith(fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      action,
                                      style: T
                                          .labelSm(C.primary)
                                          .copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.arrow_forward,
                                      size: 14,
                                      color: C.primary,
                                    ),
                                  ],
                                ),
                                BadgePill(
                                  text: badge,
                                  bg: C.surfaceContainerLow,
                                  fg: C.onSurfaceVariant,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 14),

            // Privacy Reassurance Callout
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(rMd),
                border: Border.all(color: C.outlineVariant),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: C.surfaceContainer,
                      borderRadius: BorderRadius.circular(rSm),
                    ),
                    child: const Icon(
                      Icons.verified_user,
                      color: C.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your privacy is protected',
                          style: T
                              .labelSm(C.onSurface)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Notifications never show sensitive clinical data on your lock screen.',
                          style: T.labelSm(C.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterChip(String id, String label) {
    final active = _activeFilter == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _activeFilter = id),
          borderRadius: BorderRadius.circular(rFull),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: active ? C.primary : C.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(rFull),
              border: Border.all(color: active ? C.primary : C.outlineVariant),
              boxShadow: cardShadow,
            ),
            child: Text(
              label,
              style: T
                  .labelSm(active ? C.white : C.onSurfaceVariant)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String cat) {
    switch (cat) {
      case 'milestones':
        return Icons.workspace_premium;
      case 'guidance':
        return Icons.air;
      case 'reminders':
      default:
        return Icons.notifications_active;
    }
  }

  Color _getCategoryColor(String cat) {
    switch (cat) {
      case 'milestones':
        return const Color(0xFF245540);
      case 'guidance':
        return const Color(0xFF3C4F46);
      case 'reminders':
      default:
        return const Color(0xFF23493B);
    }
  }
}
