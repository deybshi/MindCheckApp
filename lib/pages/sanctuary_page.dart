part of '../main.dart';

// ─────────────────────────────────────────────────────────────────────────────
// WELLNESS GUIDANCE & COPING SANCTUARY - STITCH DESIGN
// ─────────────────────────────────────────────────────────────────────────────

class SanctuaryPage extends StatefulWidget {
  const SanctuaryPage({super.key, required this.db});
  final Db db;

  @override
  State<SanctuaryPage> createState() => _SanctuaryPageState();
}

class _SanctuaryPageState extends State<SanctuaryPage> {
  String _activeCategory = 'all';
  bool _calmDim = false;
  bool _groundingCompleted = false;

  final Map<String, bool> _routines = {
    'morning_hydration': false,
    'midday_pause': false,
    'digital_sunset': false,
  };

  @override
  void initState() {
    super.initState();
    _loadTodayRoutines();
  }

  Future<void> _loadTodayRoutines() async {
    try {
      final doc = await widget.db.routines.doc(dayKey(DateTime.now())).get();
      final data = doc.data();
      if (data != null && mounted) {
        setState(() {
          _groundingCompleted = data['groundingCompleted'] == true;
          _routines['morning_hydration'] = data['morning_hydration'] == true;
          _routines['midday_pause'] = data['midday_pause'] == true;
          _routines['digital_sunset'] = data['digital_sunset'] == true;
        });
      }
    } catch (_) {}
  }

  Future<void> _toggleRoutine(String key) async {
    final next = !(_routines[key] ?? false);
    setState(() => _routines[key] = next);
    try {
      await widget.db.toggleRoutineItem(key, next);
    } catch (_) {}
  }

  Future<void> _markGroundingComplete() async {
    setState(() => _groundingCompleted = true);
    try {
      await widget.db.toggleRoutineItem('groundingCompleted', true);
      if (mounted)
        showSnack(context, 'Grounding anchor completed & logged to sanctuary.');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final int completedCount = _routines.values.where((v) => v).length;

    return PageScroll(
      children: [
        // ─────────────────────────────────────────────────────────────────
        // 1. COPING SANCTUARY HERO CARD
        // ─────────────────────────────────────────────────────────────────
        SoftCard(
          padding: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: C.primaryFixed,
                            borderRadius: BorderRadius.circular(rFull),
                          ),
                          child: const Icon(
                            Icons.spa,
                            color: C.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Coping Sanctuary',
                                style: T.h2(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: C.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'Clinically-Backed Self-Care Toolkit',
                                      style: T.labelSm(C.primary),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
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
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => setState(() => _calmDim = !_calmDim),
                    borderRadius: BorderRadius.circular(rFull),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _calmDim ? C.primary : C.surfaceContainer,
                        borderRadius: BorderRadius.circular(rFull),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.nights_stay,
                            size: 14,
                            color: _calmDim ? C.white : C.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Calm Dim',
                            style: T.labelSm(
                              _calmDim ? C.white : C.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Gently reset your nervous system with proactive behavioral toolkits, cognitive reframing protocols, and somatic soothing exercises.',
                style: T.bodySm(),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: C.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(rMd),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_user,
                          size: 14,
                          color: C.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Private, confidential & self-paced',
                          style: T.labelSm(),
                        ),
                      ],
                    ),
                    Text(
                      'Always Available',
                      style: T
                          .labelSm(C.primary)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ─────────────────────────────────────────────────────────────────
        // 2. CATEGORY FILTER PILLS
        // ─────────────────────────────────────────────────────────────────
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildCategoryChip('all', '🌿 All Guides'),
              _buildCategoryChip('anxiety', '⚡ Anxiety & Panic'),
              _buildCategoryChip('depression', '🌧️ Depression & Mood'),
              _buildCategoryChip('academic', '📚 Academic Stress'),
              _buildCategoryChip('sleep', '💤 Sleep & Burnout'),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // ─────────────────────────────────────────────────────────────────
        // 3. IMMEDIATE GROUNDING ANCHOR (5-4-3-2-1 SOMATIC)
        // ─────────────────────────────────────────────────────────────────
        if (_activeCategory == 'all' || _activeCategory == 'anxiety') ...[
          SoftCard(
            padding: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: C.surfaceContainer,
                            borderRadius: BorderRadius.circular(rSm),
                          ),
                          child: const Icon(
                            Icons.air,
                            size: 17,
                            color: C.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Immediate Grounding Anchor',
                            style: T.h3(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    BadgePill(
                      text: '5-4-3-2-1 Somatic',
                      bg: C.surfaceContainerHigh,
                      fg: C.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'When tension or panic escalates, re-anchor your sensory awareness into the physical present moment:',
                  style: T.bodySm(),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: C.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(rMd),
                  ),
                  child: Column(
                    children: [
                      _buildSomaticStep(
                        5,
                        'Look around:',
                        '5 things you can see',
                      ),
                      const Divider(color: C.outlineVariant, height: 16),
                      _buildSomaticStep(
                        4,
                        'Touch & Feel:',
                        '4 physical textures',
                      ),
                      const Divider(color: C.outlineVariant, height: 16),
                      _buildSomaticStep(
                        3,
                        'Listen gently:',
                        '3 distant sounds',
                      ),
                      const Divider(color: C.outlineVariant, height: 16),
                      _buildSomaticStep(
                        2,
                        'Inhale smell:',
                        '2 distinct aromas',
                      ),
                      const Divider(color: C.outlineVariant, height: 16),
                      _buildSomaticStep(
                        1,
                        'Taste/Affirm:',
                        '1 pleasant taste or self-affirmation',
                      ),
                      const SizedBox(height: 12),
                      PillButton(
                        label: _groundingCompleted
                            ? 'Grounding Completed ✓'
                            : 'Mark Grounding Exercise Complete',
                        icon: _groundingCompleted
                            ? Icons.check_circle
                            : Icons.check,
                        color: _groundingCompleted ? C.secondary : C.primary,
                        height: 46,
                        onTap: _groundingCompleted
                            ? null
                            : _markGroundingComplete,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],

        // ─────────────────────────────────────────────────────────────────
        // 4. EVIDENCE-BASED COPING STRATEGIES
        // ─────────────────────────────────────────────────────────────────
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 6,
          children: [
            Text('Evidence-Based Coping Strategies', style: T.h3()),
            BadgePill(
              text: '3 Clinically Proven',
              bg: C.surfaceContainer,
              fg: C.primary,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Strategy 1: CBT Protocol
        if (_activeCategory == 'all' || _activeCategory == 'anxiety') ...[
          SoftCard(
            padding: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: C.surfaceContainer,
                            borderRadius: BorderRadius.circular(rSm),
                          ),
                          child: const Icon(
                            Icons.psychology,
                            size: 17,
                            color: C.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'De-Catastrophizing & Reframing',
                            style: T.h3(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    BadgePill(
                      text: 'CBT Protocol',
                      bg: C.surfaceContainerHigh,
                      fg: C.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Interrupt the doom loop when fear magnifies worst-case scenarios into perceived certainties.',
                  style: T.bodySm(),
                ),
                const SizedBox(height: 10),
                _buildStrategyStep(
                  icon: Icons.priority_high,
                  title: '1. Spot the Spiral:',
                  desc:
                      'Catch thought distortions like "I will fail and ruin my future" as hypotheses, not facts.',
                ),
                const SizedBox(height: 6),
                _buildStrategyStep(
                  icon: Icons.balance,
                  title: '2. Evidence Audit:',
                  desc:
                      'What evidence actually supports this? What concrete evidence opposes it?',
                ),
                const SizedBox(height: 6),
                _buildStrategyStep(
                  icon: Icons.published_with_changes,
                  title: '3. The Balanced Truth:',
                  desc:
                      '"Even if this test is hard, my preparation and worth remain intact."',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Strategy 2: Behavioral Activation
        if (_activeCategory == 'all' || _activeCategory == 'depression') ...[
          SoftCard(
            padding: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: C.secondaryFixed,
                            borderRadius: BorderRadius.circular(rSm),
                          ),
                          child: const Icon(
                            Icons.eco,
                            size: 17,
                            color: C.secondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Behavioral Activation & Micro-Wins',
                            style: T.h3(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    BadgePill(
                      text: 'Depression & Energy',
                      bg: C.secondaryFixed,
                      fg: C.onSecondaryContainer,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'When lethargy feels overwhelming, action must precede motivation. Lower the threshold to begin:',
                  style: T.bodySm(),
                ),
                const SizedBox(height: 10),
                _buildStrategyStep(
                  icon: Icons.timer,
                  title: 'The 5-Minute Permission Rule:',
                  desc:
                      'Commit to just 5 minutes of simple tidying or opening one article. You can stop guilt-free.',
                ),
                const SizedBox(height: 6),
                _buildStrategyStep(
                  icon: Icons.wb_sunny,
                  title: 'Circadian Sunlight & Motion:',
                  desc:
                      'Stand outside for 8 minutes to stimulate dopamine regulation and cortisol alignment.',
                ),
                const SizedBox(height: 6),
                _buildStrategyStep(
                  icon: Icons.group,
                  title: 'Anti-Isolation Ping:',
                  desc:
                      'Send one low-friction text: "Thinking of you, study session this week?"',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Strategy 3: Stress Cycle Completion
        if (_activeCategory == 'all' ||
            _activeCategory == 'academic' ||
            _activeCategory == 'sleep') ...[
          SoftCard(
            padding: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: C.surfaceContainer,
                            borderRadius: BorderRadius.circular(rSm),
                          ),
                          child: const Icon(
                            Icons.replay,
                            size: 17,
                            color: C.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Stress Cycle Completion Toolkit',
                            style: T.h3(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    BadgePill(
                      text: 'Academic Burnout',
                      bg: C.surfaceContainerHigh,
                      fg: C.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Dealing with stressors is not the same as flushing out the physiological stress hormones trapped in your body:',
                  style: T.bodySm(),
                ),
                const SizedBox(height: 10),
                _buildStrategyStep(
                  icon: Icons.directions_walk,
                  title: 'Physical Discharge:',
                  desc:
                      'A 15-minute brisk walk signals to your primal nervous system that danger has passed.',
                ),
                const SizedBox(height: 6),
                _buildStrategyStep(
                  icon: Icons.edit_note,
                  title: 'Brain Dump Journaling:',
                  desc:
                      'Spend 3 minutes pouring chaotic worries onto paper, clearing working memory bandwidth.',
                ),
                const SizedBox(height: 6),
                _buildStrategyStep(
                  icon: Icons.bedtime,
                  title: 'Sacred Sleep Boundary:',
                  desc:
                      'Shut laptop 45 minutes before sleep. Memory consolidation outperforms all-nighters by 40%.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],

        // ─────────────────────────────────────────────────────────────────
        // 5. DAILY RESILIENCE ROUTINES
        // ─────────────────────────────────────────────────────────────────
        SoftCard(
          padding: 16,
          color: C.surfaceContainerLow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: C.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(rSm),
                        ),
                        child: const Icon(
                          Icons.checklist,
                          size: 18,
                          color: C.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('Daily Resilience Routines', style: T.h3()),
                    ],
                  ),
                  Text(
                    '$completedCount of 3 Done',
                    style: T
                        .labelSm(C.primary)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildRoutineRow(
                'morning_hydration',
                Icons.wb_sunny_outlined,
                'Morning Intention & Hydration',
                '500ml water + 3 gentle deep breaths',
              ),
              const SizedBox(height: 8),
              _buildRoutineRow(
                'midday_pause',
                Icons.pause_circle_outline,
                'Midday Uncoupling Pause',
                'Step away from study screens for 10m',
              ),
              const SizedBox(height: 8),
              _buildRoutineRow(
                'digital_sunset',
                Icons.nightlight_outlined,
                'Digital Sunset Protocol',
                'Blue light off 1hr prior to sleep',
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // ─────────────────────────────────────────────────────────────────
        // 6. CRISIS & IMMEDIATE SUPPORT
        // ─────────────────────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: C.errorContainer,
            borderRadius: BorderRadius.circular(r2Xl),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.emergency, color: C.error, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Crisis & Immediate Support',
                    style: T.h3(C.onErrorContainer),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'You are never alone. If you or someone you know is in acute distress or having thoughts of self-harm, confidential human support is available 24/7 at zero cost.',
                style: T.bodySm(C.onErrorContainer),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: C.surfaceContainerLowest,
                        foregroundColor: C.error,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(rMd),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),
                      ),
                      icon: const Icon(Icons.call, size: 16),
                      label: const Text(
                        'Call / Text 988',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: () => showSnack(
                        context,
                        'Connecting to 988 Suicide & Crisis Lifeline...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: C.surfaceContainerLowest,
                        foregroundColor: C.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(rMd),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),
                      ),
                      icon: const Icon(Icons.support_agent, size: 16),
                      label: const Text(
                        'Campus Counselor',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: () => showSnack(
                        context,
                        'Opening Campus Counselor support channel...',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChip(String id, String label) {
    final active = _activeCategory == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _activeCategory = id),
          borderRadius: BorderRadius.circular(rFull),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: active ? C.primary : C.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(rFull),
              border: Border.all(color: active ? C.primary : C.outlineVariant),
              boxShadow: cardShadow,
            ),
            child: Text(
              label,
              style: T
                  .labelSm(active ? C.white : C.onSurface)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSomaticStep(int number, String label, String desc) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: C.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$number',
                    style: T
                        .labelSm(C.white)
                        .copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: T
                      .labelSm(C.onSurface)
                      .copyWith(fontWeight: FontWeight.w700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            desc,
            style: T.bodySm(C.onSurfaceVariant),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  Widget _buildStrategyStep({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: C.surfaceContainerLow,
        borderRadius: BorderRadius.circular(rMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: C.primary),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: T.bodySm(C.onSurface),
                children: [
                  TextSpan(
                    text: '$title ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: desc),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoutineRow(
    String key,
    IconData icon,
    String title,
    String subtitle,
  ) {
    final checked = _routines[key] == true;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _toggleRoutine(key),
        borderRadius: BorderRadius.circular(rMd),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: C.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(rMd),
          ),
          child: Row(
            children: [
              Icon(icon, color: C.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: T
                          .labelSm(C.onSurface)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(subtitle, style: T.labelSm(C.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(
                checked ? Icons.check_circle : Icons.radio_button_unchecked,
                color: checked ? C.primary : C.outlineVariant,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
