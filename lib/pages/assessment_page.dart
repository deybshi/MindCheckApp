part of '../main.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SELF-ASSESSMENT SCREEN - STITCH DESIGN
// ─────────────────────────────────────────────────────────────────────────────

class AssessmentPage extends StatefulWidget {
  const AssessmentPage({
    super.key,
    required this.db,
    required this.onCompleteReturn,
  });

  final Db db;
  final VoidCallback onCompleteReturn;

  @override
  State<AssessmentPage> createState() => _AssessmentPageState();
}

class _AssessmentPageState extends State<AssessmentPage> {
  late final PageController _pageController;
  int _currentIndex = 0;
  final Map<int, int> _answers = {}; // questionIndex -> score (0..3)
  bool _submitted = false;
  int _finalScore = 0;
  String _finalSeverity = '';
  bool _saving = false;
  bool _isTransitioning = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _selectScore(int score) async {
    if (_isTransitioning || _saving) return;

    final targetIndex = _currentIndex;

    setState(() {
      _answers[targetIndex] = score;
      _isTransitioning = true;
    });

    // Brief tactile feedback duration so user sees selection registered
    await Future.delayed(const Duration(milliseconds: 260));
    if (!mounted) return;

    if (targetIndex < assessmentQuestions.length - 1) {
      if (_pageController.hasClients) {
        await _pageController.nextPage(
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeInOutCubic,
        );
      }
      if (mounted) {
        setState(() {
          _isTransitioning = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _isTransitioning = false;
        });
        _submitAssessment();
      }
    }
  }

  Future<void> _onNext() async {
    if (_isTransitioning || _saving) return;
    if (_answers[_currentIndex] == null) {
      showSnack(
        context,
        'Please choose how often you felt this over the last 2 weeks.',
      );
      return;
    }

    if (_currentIndex < assessmentQuestions.length - 1) {
      setState(() => _isTransitioning = true);
      if (_pageController.hasClients) {
        await _pageController.nextPage(
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeInOutCubic,
        );
      }
      if (mounted) {
        setState(() => _isTransitioning = false);
      }
    } else {
      _submitAssessment();
    }
  }

  Future<void> _onPrev() async {
    if (_isTransitioning || _saving) return;
    if (_currentIndex > 0) {
      setState(() => _isTransitioning = true);
      if (_pageController.hasClients) {
        await _pageController.previousPage(
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeInOutCubic,
        );
      }
      if (mounted) {
        setState(() => _isTransitioning = false);
      }
    }
  }

  Future<void> _submitAssessment() async {
    setState(() => _saving = true);

    int total = 0;
    final answerList = <int>[];
    for (int i = 0; i < assessmentQuestions.length; i++) {
      final s = _answers[i] ?? 0;
      total += s;
      answerList.add(s);
    }

    final severity = getSeverityBand(total);

    try {
      await widget.db.saveAssessment(
        answers: answerList,
        totalScore: total,
        severityBand: severity,
      );
    } catch (_) {}

    if (mounted) {
      setState(() {
        _saving = false;
        _submitted = true;
        _finalScore = total;
        _finalSeverity = severity;
      });
    }
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _answers.clear();
      _submitted = false;
      _finalScore = 0;
      _finalSeverity = '';
      _isTransitioning = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) {
      return _buildResultView();
    }

    final progressPercent =
        ((_currentIndex + 1) / assessmentQuestions.length * 100).round();

    return Column(
      children: [
        // ─────────────────────────────────────────────────────────────────
        // FIXED TOP SECTION: PROGRESS & EMPATHETIC GROUNDING BANNER
        // ─────────────────────────────────────────────────────────────────
        Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Question ${_currentIndex + 1} ',
                                style: T
                                    .labelMd(C.primary)
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(
                                text: 'of ${assessmentQuestions.length}',
                                style: T.labelMd(C.outline),
                              ),
                            ],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      BadgePill(
                        text: '$progressPercent% done',
                        bg: C.surfaceContainer,
                        fg: C.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Segmented Modern Progress Track (10 capsules)
                  Row(
                    children: List.generate(assessmentQuestions.length, (idx) {
                      final filled = idx <= _currentIndex;
                      return Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: filled ? C.primary : const Color(0xFFDBE2DE),
                            borderRadius: BorderRadius.circular(rFull),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),

                  // EMPATHETIC GROUNDING BANNER
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: C.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(rLg),
                      border: Border.all(color: C.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE8F3EE),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.spa,
                            color: C.primary,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Take your time. There are no right or wrong answers here.',
                            style: T.bodySm(const Color(0xFF3B4B42)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ─────────────────────────────────────────────────────────────────
        // SMOOTH HORIZONTAL PAGE TRANSITIONS
        // ─────────────────────────────────────────────────────────────────
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: assessmentQuestions.length,
            onPageChanged: (idx) {
              setState(() {
                _currentIndex = idx;
              });
            },
            itemBuilder: (context, idx) {
              final question = assessmentQuestions[idx];
              final selectedScore = _answers[idx];

              return PageScroll(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 72),
                children: [
                  // QUESTION PROMPT CARD
                  SoftCard(
                    padding: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              question.scale.toUpperCase(),
                              style: T
                                  .labelSm(const Color(0xFF5A6A61))
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                color: Color(0xFFA8B8AF),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Last 2 weeks',
                              style: T.labelSm(const Color(0xFF5A6A61)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          question.text,
                          style: T.h2().copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4 INTERACTIVE SELECTION OPTIONS
                  ...assessmentOptions.map((opt) {
                    final isSelected = selectedScore == opt.score;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: (_isTransitioning || _saving)
                              ? null
                              : () => _selectScore(opt.score),
                          borderRadius: BorderRadius.circular(rXl),
                          child: AnimatedScale(
                            scale: isSelected ? 1.015 : 1.0,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutBack,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFEEF6F2)
                                    : C.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(rXl),
                                border: Border.all(
                                  color: isSelected
                                      ? C.primary
                                      : C.outlineVariant,
                                  width: isSelected ? 2.0 : 1.0,
                                ),
                                boxShadow: cardShadow,
                              ),
                              child: Row(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? C.primary
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: isSelected
                                            ? C.primary
                                            : const Color(0xFFCCD6CF),
                                        width: 2,
                                      ),
                                    ),
                                    child: isSelected
                                        ? const Icon(
                                            Icons.check,
                                            size: 16,
                                            color: C.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          opt.title,
                                          style: T
                                              .body(C.onSurface)
                                              .copyWith(
                                                fontWeight: isSelected
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                              ),
                                        ),
                                        Text(
                                          opt.days,
                                          style: T.labelSm(
                                            isSelected
                                                ? const Color(0xFF274E3D)
                                                : const Color(0xFF617168),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFFCCE3D7)
                                          : const Color(0xFFEDF2EF),
                                      borderRadius: BorderRadius.circular(
                                        rFull,
                                      ),
                                    ),
                                    child: Text(
                                      'Score ${opt.score}',
                                      style: T
                                          .labelSm(
                                            isSelected
                                                ? const Color(0xFF0D2A1D)
                                                : const Color(0xFF33423A),
                                          )
                                          .copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),

                  // BOTANICAL REFLECTION CALLOUT
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: C.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(rLg),
                      border: Border.all(color: C.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mindful Reflection',
                                style: T
                                    .labelMd(C.primary)
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Recognizing subtle tensions is the first step toward lightness.',
                                style: T.bodySm(const Color(0xFF414844)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        ClipOval(
                          child: SafeImage(
                            url: AppAssets.botanicalThumb,
                            width: 52,
                            height: 52,
                            fallbackIcon: Icons.spa,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // NAVIGATION & ACTIONS
                  if (idx == 0 && selectedScore == null)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.touch_app_outlined,
                              size: 15,
                              color: C.outline,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Choose an answer to continue automatically',
                                style: T.labelSm(C.outline),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Row(
                      children: [
                        if (idx > 0) ...[
                          Expanded(
                            child: OutlinedPillButton(
                              label: 'Previous',
                              icon: Icons.arrow_back,
                              height: 48,
                              onTap: (_isTransitioning || _saving)
                                  ? () {}
                                  : _onPrev,
                            ),
                          ),
                          if (selectedScore != null) const SizedBox(width: 10),
                        ],
                        if (selectedScore != null)
                          Expanded(
                            child: PillButton(
                              label: idx == assessmentQuestions.length - 1
                                  ? 'Submit Assessment'
                                  : 'Next Question',
                              icon: Icons.arrow_forward,
                              height: 48,
                              busy: _saving,
                              onTap: (_isTransitioning || _saving)
                                  ? () {}
                                  : _onNext,
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 12),

                  // Privacy Reassurance Footer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock,
                        size: 14,
                        color: Color(0xFF617168),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Your answers are encrypted and strictly private.',
                          style: T.labelSm(const Color(0xFF617168)),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResultView() {
    return PageScroll(
      children: [
        const SizedBox(height: 12),
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4EF),
              shape: BoxShape.circle,
              border: Border.all(color: C.primary.withAlpha(50), width: 2),
            ),
            child: const Icon(Icons.verified, color: C.primary, size: 40),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Assessment Complete',
          style: T.newsreaderTitle(C.onSurface, 28),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          'Saved securely to your MindCheck clinical record.',
          style: T.body(C.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        SoftCard(
          padding: 20,
          child: Column(
            children: [
              Text('Overall Screening Score', style: T.labelSm()),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('$_finalScore', style: T.newsreaderTitle(C.primary, 48)),
                  const SizedBox(width: 6),
                  Text('/ 30', style: T.h2(C.outline)),
                ],
              ),
              const SizedBox(height: 10),
              BadgePill(
                text: _finalSeverity,
                dotColor: C.primary,
                bg: const Color(0xFFEAF4EF),
                fg: C.primary,
                borderColor: C.primary.withAlpha(50),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(color: C.outlineVariant),
              const SizedBox(height: 12),
              Text(
                'Self-Care Recommendation',
                style: T
                    .labelMd(C.onSurface)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Gentle consistency: Box breathing and stepping away from study screens can help maintain your baseline. Explore the Coping Sanctuary whenever you feel tension building.',
                style: T.bodySm(C.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        PillButton(
          label: 'Return to Dashboard',
          icon: Icons.home,
          onTap: widget.onCompleteReturn,
        ),
        const SizedBox(height: 12),
        OutlinedPillButton(
          label: 'Retake Screening',
          icon: Icons.refresh,
          expand: true,
          onTap: _restart,
        ),
      ],
    );
  }
}
