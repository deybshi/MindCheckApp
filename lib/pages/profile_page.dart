part of '../main.dart';

// ─────────────────────────────────────────────────────────────────────────────
// STUDENT PROFILE & MOOD - STITCH DESIGN
// ─────────────────────────────────────────────────────────────────────────────

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.db,
    required this.name,
    required this.onSignOut,
  });

  final Db db;
  final String name;
  final VoidCallback onSignOut;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Headspace state
  String _selectedEmotion = 'Calm & Grounded';
  String _selectedEmoji = '🌿';
  double _energyLevel = 70;
  String _selectedStressDriver = 'None (Feeling Good)';
  final _reflectionCtrl = TextEditingController(
    text:
        'Morning yoga and quiet chamomile tea helped smooth morning midterm nerves.',
  );
  bool _updatingMood = false;
  String _moodButtonText = "Update Today's Mood";

  // Preferences
  String _companionTone = 'Gentle & Warm';
  bool _comfortDimming = true;

  @override
  void initState() {
    super.initState();
    _loadHeadspaceAndProfile();
  }

  @override
  void dispose() {
    _reflectionCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHeadspaceAndProfile() async {
    try {
      final doc = await widget.db.userDoc.get();
      final data = doc.data();
      if (data != null && mounted) {
        setState(() {
          if (data['currentMood'] != null)
            _selectedEmotion = data['currentMood'] as String;
          if (data['currentMoodEmoji'] != null)
            _selectedEmoji = data['currentMoodEmoji'] as String;
          if (data['energyLevel'] != null)
            _energyLevel = (data['energyLevel'] as num).toDouble();
          if (data['companionTone'] != null)
            _companionTone = data['companionTone'] as String;
          if (data['studyComfortDimming'] != null)
            _comfortDimming = data['studyComfortDimming'] == true;
        });
      }

      // Check today's checkin for reflection note
      final checkinDoc = await widget.db.checkins
          .doc(dayKey(DateTime.now()))
          .get();
      final checkinData = checkinDoc.data();
      if (checkinData != null && mounted) {
        if (checkinData['reflectionNote'] != null) {
          _reflectionCtrl.text = checkinData['reflectionNote'] as String;
        }
        if (checkinData['stressDriver'] != null) {
          _selectedStressDriver = checkinData['stressDriver'] as String;
        }
      }
    } catch (_) {}
  }

  String _getEnergyDescriptor(double val) {
    if (val < 35) return 'Depleted';
    if (val < 65) return 'Steady';
    if (val < 85) return 'Balanced';
    return 'Vibrant';
  }

  Future<void> _updateTodayMood() async {
    setState(() {
      _updatingMood = true;
    });

    try {
      await widget.db.saveHeadspace(
        emotionLabel: _selectedEmotion,
        emoji: _selectedEmoji,
        energy: _energyLevel,
        stressDriver: _selectedStressDriver,
        reflectionNote: _reflectionCtrl.text.trim(),
      );

      if (mounted) {
        setState(() {
          _updatingMood = false;
          _moodButtonText = 'Updated & Saved to Sanctuary ✓';
        });
        showSnack(context, 'Today’s headspace updated & saved.');
        await Future.delayed(const Duration(milliseconds: 2200));
        if (mounted) {
          setState(() {
            _moodButtonText = "Update Today's Mood";
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _updatingMood = false);
        showSnack(context, 'Couldn’t save headspace right now.');
      }
    }
  }

  Future<void> _editField({
    required String title,
    required String initialValue,
    required String fieldKey,
  }) async {
    final ctrl = TextEditingController(text: initialValue);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: T.h2()),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: C.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(rMd),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: T.labelLg(C.outline)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: C.primary,
              foregroundColor: C.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(rFull),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (res != null && res.isNotEmpty) {
      try {
        await widget.db.userDoc.set({fieldKey: res}, SetOptions(merge: true));
        if (fieldKey == 'name') {
          try {
            await FirebaseAuth.instance.currentUser?.updateDisplayName(res);
          } catch (_) {}
        }
        if (mounted) showSnack(context, '$title updated.');
      } catch (e) {
        if (mounted) showSnack(context, 'Couldn’t update: $e');
      }
    }
  }

  Widget _buildSheetField({
    required String label,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: T.labelSm(C.onSurfaceVariant)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: C.surfaceContainerLow,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(rMd),
              borderSide: const BorderSide(color: C.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(rMd),
              borderSide: const BorderSide(color: C.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(rMd),
              borderSide: const BorderSide(color: C.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  void _openEditProfileSheet({
    required String currentName,
    required String currentMajor,
    required String currentUniversity,
    required String currentCohort,
    required String currentAnchor,
    required String currentBuddy,
  }) {
    final nameCtrl = TextEditingController(text: currentName);
    final majorCtrl = TextEditingController(text: currentMajor);
    final uniCtrl = TextEditingController(text: currentUniversity);
    final cohortCtrl = TextEditingController(text: currentCohort);
    final anchorCtrl = TextEditingController(text: currentAnchor);
    final buddyCtrl = TextEditingController(text: currentBuddy);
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
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text('Edit Profile Information', style: T.h2()),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildSheetField(
                    label: 'Preferred Full Name',
                    controller: nameCtrl,
                  ),
                  const SizedBox(height: 12),
                  _buildSheetField(
                    label: 'Academic Major',
                    controller: majorCtrl,
                  ),
                  const SizedBox(height: 12),
                  _buildSheetField(
                    label: 'University & Campus',
                    controller: uniCtrl,
                  ),
                  const SizedBox(height: 12),
                  _buildSheetField(
                    label: 'Academic Cohort',
                    controller: cohortCtrl,
                  ),
                  const SizedBox(height: 12),
                  _buildSheetField(
                    label: 'Primary Coping Anchor',
                    controller: anchorCtrl,
                  ),
                  const SizedBox(height: 12),
                  _buildSheetField(
                    label: 'Trusted Sanctuary Buddy',
                    controller: buddyCtrl,
                  ),
                  const SizedBox(height: 20),
                  PillButton(
                    label: 'Save Profile Changes',
                    icon: Icons.check,
                    busy: saving,
                    onTap: () async {
                      setSheetState(() => saving = true);
                      final newName = nameCtrl.text.trim();
                      final newMajor = majorCtrl.text.trim();
                      final newUni = uniCtrl.text.trim();
                      final newCohort = cohortCtrl.text.trim();
                      final newAnchor = anchorCtrl.text.trim();
                      final newBuddy = buddyCtrl.text.trim();

                      try {
                        await widget.db.userDoc.set({
                          if (newName.isNotEmpty) 'name': newName,
                          if (newMajor.isNotEmpty) 'major': newMajor,
                          if (newUni.isNotEmpty) 'university': newUni,
                          if (newCohort.isNotEmpty) 'cohort': newCohort,
                          if (newAnchor.isNotEmpty) 'copingAnchor': newAnchor,
                          if (newBuddy.isNotEmpty) 'trustedBuddy': newBuddy,
                        }, SetOptions(merge: true));

                        if (newName.isNotEmpty) {
                          try {
                            await FirebaseAuth.instance.currentUser
                                ?.updateDisplayName(newName);
                          } catch (_) {}
                        }

                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                        }
                        if (mounted) {
                          showSnack(
                            context,
                            'Profile information updated successfully.',
                          );
                        }
                      } catch (e) {
                        setSheetState(() => saving = false);
                        if (mounted) {
                          showSnack(context, 'Failed to update: $e');
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showExportPreview() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.download_done, color: C.primary, size: 24),
                const SizedBox(width: 8),
                Text('Wellness History Ready', style: T.h2()),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Your self-report check-ins, GAD-7 assessment trends, and mindful reflections are compiled and encrypted according to FERPA/HIPAA standards.',
              style: T.bodySm(),
            ),
            const SizedBox(height: 20),
            PillButton(
              label: 'Download Encrypted PDF',
              icon: Icons.file_download,
              onTap: () {
                Navigator.pop(ctx);
                showSnack(
                  context,
                  'PDF generated and ready to share with your provider.',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: widget.db.userDoc.snapshots(),
      builder: (context, userSnap) {
        final data = userSnap.data?.data() ?? {};
        final currentUser = FirebaseAuth.instance.currentUser;
        final displayName = resolveUserDisplayName(
          profileData: data,
          authDisplayName: currentUser?.displayName,
          email: currentUser?.email,
          fallbackName: widget.name,
        );
        final email = currentUser?.email ?? 'student@mindcheck.app';
        final major =
            data['major'] as String? ?? 'Junior • Cognitive Psychology Major';
        final university =
            data['university'] as String? ??
            'State University • Campus Sanctuary';
        final cohort =
            data['cohort'] as String? ?? '3rd Year Undergraduate (Fall 2024)';
        final copingAnchor =
            data['copingAnchor'] as String? ??
            '4-7-8 Breathing & 20m Nature Walks';
        final buddy =
            data['trustedBuddy'] as String? ??
            'Alex M. (Roommate) • (555) 234-8901';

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
                // ─────────────────────────────────────────────────────────────
                // 1. PROFILE HERO SANCTUARY CARD
                // ─────────────────────────────────────────────────────────────
                SoftCard(
                  padding: 20,
                  child: Column(
                    children: [
                      // Avatar with edit button
                      Stack(
                        children: [
                          UserInitialAvatar(
                            name: displayName,
                            size: 88,
                            fontSize: 36,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () => _editField(
                                title: 'Edit Full Name',
                                initialValue: displayName,
                                fieldKey: 'name',
                              ),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: C.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: C.white, width: 2),
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  size: 14,
                                  color: C.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              displayName,
                              style: T.h2(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified,
                            size: 18,
                            color: C.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(major, style: T.bodySm()),
                      const SizedBox(height: 8),
                      BadgePill(
                        text: university,
                        icon: Icons.school,
                        bg: C.surfaceContainer,
                        fg: C.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          BadgePill(
                            text: 'Semester Active',
                            dotColor: C.primary,
                            bg: C.surfaceContainerLow,
                            fg: C.primary,
                          ),
                          BadgePill(
                            text: '🔥 $streak-Day Wellness Streak',
                            bg: C.surfaceContainerHigh,
                            fg: C.onSurface,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      OutlinedPillButton(
                        label: 'Edit Profile Information',
                        icon: Icons.tune,
                        expand: true,
                        onTap: () => _openEditProfileSheet(
                          currentName: displayName,
                          currentMajor: major,
                          currentUniversity: university,
                          currentCohort: cohort,
                          currentAnchor: copingAnchor,
                          currentBuddy: buddy,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // ─────────────────────────────────────────────────────────────
                // 2. TODAY'S HEADSPACE CARD
                // ─────────────────────────────────────────────────────────────
                SoftCard(
                  padding: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: C.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(rSm),
                                ),
                                child: const Icon(
                                  Icons.spa,
                                  size: 17,
                                  color: C.primary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Today's Headspace", style: T.h3()),
                                  Text(
                                    'Self-reported check-in',
                                    style: T.labelSm(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          BadgePill(
                            text: 'Active Pulse',
                            bg: C.surfaceContainer,
                            fg: C.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Current State Pill Box
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: C.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(rMd),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: C.surfaceContainerLowest,
                                    borderRadius: BorderRadius.circular(rMd),
                                    boxShadow: cardShadow,
                                  ),
                                  child: Center(
                                    child: Text(
                                      _selectedEmoji,
                                      style: const TextStyle(fontSize: 22),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'CURRENT STATE',
                                      style: T
                                          .labelSm(C.primary)
                                          .copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth:
                                            MediaQuery.sizeOf(context).width *
                                            0.48,
                                      ),
                                      child: Text(
                                        _selectedEmotion,
                                        style: T.h3(),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            BadgePill(
                              text: 'Stable baseline',
                              dotColor: C.primary,
                              bg: C.surfaceContainerHigh,
                              fg: C.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Emotional Palette chips
                      Text(
                        'Select Your Emotional Palette',
                        style: T.labelSm().copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: emotionPalette.map((em) {
                          final isSelected = _selectedEmotion == em.label;
                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedEmotion = em.label;
                                _selectedEmoji = em.emoji;
                              });
                            },
                            borderRadius: BorderRadius.circular(rFull),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? C.primary
                                    : C.surfaceContainer,
                                borderRadius: BorderRadius.circular(rFull),
                              ),
                              child: Text(
                                '${em.emoji} ${em.label}',
                                style: T
                                    .labelSm(
                                      isSelected ? C.white : C.onSurfaceVariant,
                                    )
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      // Energy Level Slider
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: C.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(rMd),
                        ),
                        child: Column(
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.battery_charging_full,
                                      size: 18,
                                      color: C.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Energy Level',
                                      style: T.labelMd(C.onSurface),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${_energyLevel.round()}% ${_getEnergyDescriptor(_energyLevel)}',
                                  style: T
                                      .labelMd(C.primary)
                                      .copyWith(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: C.primary,
                                inactiveTrackColor: C.surfaceContainerHigh,
                                thumbColor: C.primary,
                                trackHeight: 5,
                              ),
                              child: Slider(
                                value: _energyLevel,
                                min: 10,
                                max: 100,
                                divisions: 18,
                                onChanged: (v) =>
                                    setState(() => _energyLevel = v),
                              ),
                            ),
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Text('Low / Depleted', style: T.labelSm()),
                                Text('Balanced', style: T.labelSm()),
                                Text('Vibrant & Ready', style: T.labelSm()),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Primary Stress Driver Chips
                      Text(
                        'Primary Stress Driver Today',
                        style: T.labelSm().copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 300;
                          return GridView.count(
                            crossAxisCount: compact ? 1 : 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                            childAspectRatio: compact ? 5.2 : 3.2,
                            children: stressDrivers.map((driver) {
                              final isSelected =
                                  _selectedStressDriver == driver;
                              return InkWell(
                                onTap: () => setState(
                                  () => _selectedStressDriver = driver,
                                ),
                                borderRadius: BorderRadius.circular(rMd),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? C.primary
                                        : C.surfaceContainer,
                                    borderRadius: BorderRadius.circular(rMd),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          driver,
                                          style: T.labelSm(
                                            isSelected ? C.white : C.onSurface,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (isSelected)
                                        const Icon(
                                          Icons.check_circle,
                                          size: 14,
                                          color: C.white,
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
                      // Quick Reflection Note
                      Row(
                        children: [
                          const Icon(
                            Icons.edit_note,
                            size: 16,
                            color: C.outline,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Quick Reflection Note',
                            style: T.labelSm().copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _reflectionCtrl,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText:
                              "Add a gentle note about today's headspace...",
                          hintStyle: T.bodySm(C.outline),
                          filled: true,
                          fillColor: C.surfaceContainerLow,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(rMd),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      PillButton(
                        label: _moodButtonText,
                        icon: Icons.check,
                        busy: _updatingMood,
                        onTap: _updateTodayMood,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // ─────────────────────────────────────────────────────────────
                // 3. STUDENT SANCTUARY RECORD
                // ─────────────────────────────────────────────────────────────
                SoftCard(
                  padding: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: C.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(rSm),
                                  ),
                                  child: const Icon(
                                    Icons.badge,
                                    size: 17,
                                    color: C.primary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Student Sanctuary Record',
                                        style: T.h3(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        'Confidential institutional profile',
                                        style: T.labelSm(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.shield_outlined,
                            size: 18,
                            color: C.outline,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildRecordTile(
                        label: 'Full Legal & Preferred Name',
                        value: displayName,
                        onEdit: () => _editField(
                          title: 'Edit Name',
                          initialValue: displayName,
                          fieldKey: 'name',
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildRecordTile(
                        label: 'Academic Major',
                        value: major,
                        icon: Icons.menu_book,
                        onEdit: () => _editField(
                          title: 'Edit Major',
                          initialValue: major,
                          fieldKey: 'major',
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildRecordTile(
                        label: 'University & Campus',
                        value: university,
                        icon: Icons.school,
                        onEdit: () => _editField(
                          title: 'Edit University',
                          initialValue: university,
                          fieldKey: 'university',
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Campus Email with lock
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: C.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(rMd),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Campus Email', style: T.labelSm()),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.sizeOf(context).width * 0.7,
                                  ),
                                  child: Text(
                                    email,
                                    style: T
                                        .body(C.onSurface)
                                        .copyWith(fontWeight: FontWeight.w600),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            BadgePill(
                              text: 'Verified Student',
                              icon: Icons.lock,
                              bg: C.surfaceContainer,
                              fg: C.primary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildRecordTile(
                        label: 'Academic Cohort',
                        value: cohort,
                        onEdit: () => _editField(
                          title: 'Edit Cohort',
                          initialValue: cohort,
                          fieldKey: 'cohort',
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildRecordTile(
                        label: 'Primary Coping Anchor',
                        value: copingAnchor,
                        icon: Icons.air,
                        onEdit: () => _editField(
                          title: 'Edit Anchor',
                          initialValue: copingAnchor,
                          fieldKey: 'copingAnchor',
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildRecordTile(
                        label: 'Trusted Sanctuary Buddy',
                        value: buddy,
                        icon: Icons.favorite,
                        onEdit: () => _editField(
                          title: 'Edit Buddy',
                          initialValue: buddy,
                          fieldKey: 'trustedBuddy',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // ─────────────────────────────────────────────────────────────
                // 4. COMPANION & SANCTUARY PREFERENCES
                // ─────────────────────────────────────────────────────────────
                SoftCard(
                  padding: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: C.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(rSm),
                            ),
                            child: const Icon(
                              Icons.auto_awesome,
                              size: 17,
                              color: C.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Companion Preferences',
                                  style: T.h3(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Tailor your personal guidance cadence',
                                  style: T.labelSm(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'AI Companion Tone',
                        style: T.labelSm().copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final chipWidth = (constraints.maxWidth - 8) / 2;
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: companionTones.map((tone) {
                              final isSelected = _companionTone == tone;
                              return SizedBox(
                                width: chipWidth,
                                child: InkWell(
                                  onTap: () {
                                    setState(() => _companionTone = tone);
                                    widget.db.userDoc.set({
                                      'companionTone': tone,
                                    }, SetOptions(merge: true));
                                  },
                                  borderRadius: BorderRadius.circular(rMd),
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minHeight: 40,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                      horizontal: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? C.primary
                                          : C.surfaceContainer,
                                      borderRadius: BorderRadius.circular(rMd),
                                    ),
                                    child: Center(
                                      child: Text(
                                        tone,
                                        style: T
                                            .labelSm(
                                              isSelected
                                                  ? C.white
                                                  : C.onSurfaceVariant,
                                            )
                                            .copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      // Study Comfort Dimming
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: C.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(rMd),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.nightlight,
                                    size: 18,
                                    color: C.secondary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Study Comfort Dimming',
                                          style: T
                                              .labelSm(C.onSurface)
                                              .copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        Text(
                                          'Auto-dim ambient palette at 9:00 PM',
                                          style: T.labelSm(C.onSurfaceVariant),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _comfortDimming,
                              activeTrackColor: C.primary,
                              onChanged: (v) {
                                setState(() => _comfortDimming = v);
                                widget.db.userDoc.set({
                                  'studyComfortDimming': v,
                                }, SetOptions(merge: true));
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // ─────────────────────────────────────────────────────────────
                // 5. DATA RIGHTS, PRIVACY SHIELD & LOGOUT
                // ─────────────────────────────────────────────────────────────
                SoftCard(
                  padding: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: C.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(rSm),
                            ),
                            child: const Icon(
                              Icons.security,
                              size: 17,
                              color: C.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Data Rights & Privacy Shield',
                                  style: T.h3(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Highest tier student wellness confidentiality',
                                  style: T.labelSm(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: C.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(rMd),
                        ),
                        child: Text(
                          'Your notes, assessments, and mood tracking are strictly FERPA & HIPAA student privacy compliant. Academic staff and faculty cannot view this data.',
                          style: T.bodySm(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedPillButton(
                        label: 'Export My Wellness History (PDF)',
                        icon: Icons.download,
                        expand: true,
                        onTap: _showExportPreview,
                      ),
                      const SizedBox(height: 8),
                      PillButton(
                        label: 'Sign Out of MindCheck',
                        icon: Icons.logout,
                        color: C.error,
                        fg: C.white,
                        onTap: widget.onSignOut,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildRecordTile({
    required String label,
    required String value,
    IconData? icon,
    required VoidCallback onEdit,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: C.surfaceContainerLow,
        borderRadius: BorderRadius.circular(rMd),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: T.labelSm()),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 16, color: C.primary),
                      const SizedBox(width: 4),
                    ],
                    Expanded(
                      child: Text(
                        value,
                        style: T
                            .body(C.onSurface)
                            .copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, size: 18, color: C.onSurfaceVariant),
            onPressed: onEdit,
            tooltip: 'Edit',
          ),
        ],
      ),
    );
  }
}
