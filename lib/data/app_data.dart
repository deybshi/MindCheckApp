part of '../main.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DATA MODELS & FIREBASE SERVICE
// ─────────────────────────────────────────────────────────────────────────────

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];
const _weekdays = [
  'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
];

String two(int n) => n.toString().padLeft(2, '0');
String dayKey(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';

String formatFriendlyDate(DateTime d) {
  final wd = _weekdays[d.weekday - 1];
  final m = _months[d.month - 1];
  return '$wd, $m ${d.day}';
}

int computeStreak(Set<String> keys) {
  var d = DateTime.now();
  if (!keys.contains(dayKey(d))) {
    d = DateTime(d.year, d.month, d.day - 1);
  }
  var count = 0;
  while (keys.contains(dayKey(d))) {
    count++;
    d = DateTime(d.year, d.month, d.day - 1);
  }
  return count == 0 && keys.isNotEmpty ? 1 : count;
}

// ─────────────────────────────────────────────────────────────────────────────
// DAILY PULSE (STITCH DASHBOARD)
// ─────────────────────────────────────────────────────────────────────────────

class DailyPulseMood {
  const DailyPulseMood({
    required this.id,
    required this.label,
    required this.emoji,
    required this.feedback,
    required this.score,
  });

  final String id;
  final String label;
  final String emoji;
  final String feedback;
  final int score;
}

const dailyPulseMoods = [
  DailyPulseMood(
    id: 'peaceful',
    label: 'Serene',
    emoji: '😌',
    feedback: 'Logged: Serene 😌 — Savoring this restful quietness.',
    score: 5,
  ),
  DailyPulseMood(
    id: 'calm',
    label: 'Calm',
    emoji: '🌿',
    feedback: 'Logged: Calm 🌿 — Grounded and steady right now.',
    score: 4,
  ),
  DailyPulseMood(
    id: 'neutral',
    label: 'Steady',
    emoji: '😐',
    feedback: 'Logged: Steady 😐 — Meeting this moment just as it is.',
    score: 3,
  ),
  DailyPulseMood(
    id: 'anxious',
    label: 'Anxious',
    emoji: '😟',
    feedback: 'Logged: Anxious 😟 — Breathe softly, you are safe here.',
    score: 2,
  ),
  DailyPulseMood(
    id: 'overwhelmed',
    label: 'Tired',
    emoji: '😣',
    feedback: 'Logged: Tired 😣 — Take a gentle pause, one step at a time.',
    score: 1,
  ),
];

DailyPulseMood? pulseMoodById(String? id) {
  for (final m in dailyPulseMoods) {
    if (m.id == id) return m;
  }
  return null;
}

DailyPulseMood? moodById(String? id) => pulseMoodById(id);
const moods = dailyPulseMoods;

// ─────────────────────────────────────────────────────────────────────────────
// PROFILE & HEADSPACE
// ─────────────────────────────────────────────────────────────────────────────

class HeadspaceEmotion {
  const HeadspaceEmotion(this.label, this.emoji);
  final String label;
  final String emoji;
}

const emotionPalette = [
  HeadspaceEmotion('Peaceful', '🕊️'),
  HeadspaceEmotion('Calm & Grounded', '🌿'),
  HeadspaceEmotion('Neutral', '⛅'),
  HeadspaceEmotion('Mild Anxiety', '🍂'),
  HeadspaceEmotion('Overwhelmed', '🌊'),
  HeadspaceEmotion('Exhausted', '🕯️'),
  HeadspaceEmotion('Inspired', '✨'),
];

const stressDrivers = [
  'Midterms / Finals Prep',
  'Sleep Deficit',
  'Social Overwhelm',
  'None (Feeling Good)',
];

const companionTones = [
  'Gentle & Warm',
  'Action-Oriented',
  'Quiet Listener',
];

// ─────────────────────────────────────────────────────────────────────────────
// CLINICAL SELF-ASSESSMENT QUESTIONS (PHQ-9 & GAD-7 Validated 10 Questions)
// ─────────────────────────────────────────────────────────────────────────────

class ScreenerQuestion {
  const ScreenerQuestion({
    required this.index,
    required this.scale,
    required this.text,
  });

  final int index;
  final String scale;
  final String text;
}

const assessmentQuestions = [
  ScreenerQuestion(
    index: 1,
    scale: 'GAD-7 Scale',
    text: 'Over the last 2 weeks, how often have you felt nervous, anxious, or on edge?',
  ),
  ScreenerQuestion(
    index: 2,
    scale: 'GAD-7 Scale',
    text: 'Over the last 2 weeks, how often have you not been able to stop or control worrying?',
  ),
  ScreenerQuestion(
    index: 3,
    scale: 'GAD-7 Scale',
    text: 'Over the last 2 weeks, how often have you had trouble relaxing?',
  ),
  ScreenerQuestion(
    index: 4,
    scale: 'GAD-7 Scale',
    text: 'Over the last 2 weeks, how often have you felt so restless that it is hard to sit still?',
  ),
  ScreenerQuestion(
    index: 5,
    scale: 'GAD-7 Scale',
    text: 'Over the last 2 weeks, how often have you felt afraid as if something awful might happen?',
  ),
  ScreenerQuestion(
    index: 6,
    scale: 'PHQ-9 Scale',
    text: 'Over the last 2 weeks, how often have you had little interest or pleasure in doing things?',
  ),
  ScreenerQuestion(
    index: 7,
    scale: 'PHQ-9 Scale',
    text: 'Over the last 2 weeks, how often have you felt down, depressed, or hopeless?',
  ),
  ScreenerQuestion(
    index: 8,
    scale: 'PHQ-9 Scale',
    text: 'Over the last 2 weeks, how often have you had trouble falling asleep, staying asleep, or sleeping too much?',
  ),
  ScreenerQuestion(
    index: 9,
    scale: 'PHQ-9 Scale',
    text: 'Over the last 2 weeks, how often have you felt tired or had little energy?',
  ),
  ScreenerQuestion(
    index: 10,
    scale: 'PHQ-9 Scale',
    text: 'Over the last 2 weeks, how often have you felt overwhelmed by school, work, or daily expectations?',
  ),
];

class AssessmentOption {
  const AssessmentOption({
    required this.score,
    required this.title,
    required this.days,
  });

  final int score;
  final String title;
  final String days;
}

const assessmentOptions = [
  AssessmentOption(score: 0, title: 'Not at all', days: '0 days'),
  AssessmentOption(score: 1, title: 'Several days', days: '1 to 6 days'),
  AssessmentOption(score: 2, title: 'More than half the days', days: '7 to 11 days'),
  AssessmentOption(score: 3, title: 'Nearly every day', days: '12 to 14 days'),
];

String getSeverityBand(int totalScore) {
  if (totalScore <= 4) return 'Minimal Anxiety';
  if (totalScore <= 9) return 'Mild Anxiety';
  if (totalScore <= 14) return 'Moderate Anxiety';
  return 'Elevated Symptoms';
}

// ─────────────────────────────────────────────────────────────────────────────
// ASSET / IMAGE URL CONSTANTS (From Stitch Project)
// ─────────────────────────────────────────────────────────────────────────────

class AppAssets {
  static const logoUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrDwKc0GedGKuVJRxA8e9aIYQ2xlEmfJQeas0xLDMceWgqWFZz4bt48v5GE9eEdlmPOYtRG9kZgANSRQXmtDcu_-dbLiOwOAv5IYkWpYodGh332cp1D8c-ZzW4VkLK8LGFMSJYZllkXNKoaBBZCDGd3sZKvzXc2canhuY_XUCGfJRBmCcNDVMOQmAOMMrJuAEZgymzWajm10uO1kJAVXbCY49ePW4s5VPgrVh7jsugQ';

  static const defaultAvatarUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuA1RgKFYPYCaKXvLk_xVAfHyIphtcwhkRyhVoh-XdYEdZle4z2ql0GnlMIPNT6cm_6P0QTY203nVJvZXoIS7tlER2P4Cz-ZrqY5tNogCwLhM7dcLFtdon5i4yZqzy8_a_wFJTSLKlktwar9r7ZVX6huYmu_y97T4oLUeexempSnk106khlH_d8d20Z6q2f-JFsm8d4geq70KlhsWbgf7xgSWkSZbFo2F9_CIUwgYw';

  static const heroScreenerImg =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAmUrIVPExR2zOaN5vMP5LZJgVTMYOf_gNhsMNlevsRRG9xEnFK2rBhTtGfFS-pM6JOFV5izBxpoNORvZ0hbBSogGiKPp7UUzckRHyyPABs-pZP8Sb1evQTR2SNNVhUTcHIPYBkDLEorpz8IfrkHeP1f1iiJXz2CNJabsNJU4lZ6_WufEjlwxvHbol4-XXXdxnqyOaV2H9DEn5KAnVOJmfZUNKaJE0Lp6HjwZedpA';

  static const waterAnchorImg =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDC_C75S-7NkEjLNKXzFQQrSjEfZCzsxhTGEFLKp2XvLKsc3I8Oxv5UI5HZT92tG-FjE8nrTN_DvSQBVlY4QyQvsCzjnUVebcE3WmExLXf4E3D4-n6xC-8RbcmeFTg_wqFc4BTibrOiYpSunVUr75bXUl_uQL4ohqSi621xQ2pLJN2IyvDgD7F3lMH3bpnGUvr33vsShBasTh-Ktvl5lawALVHiMS3KthjbhblZYA';

  static const botanicalThumb =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBaUeCruLV39N-QrMODRy9KLAG1bAX10Z3pstOJX5Sn1L1ZJ4rIA8T2SfjGpHdS2aXzEpXrHq48Jk7UW90HzV3DlMQAx5OlrVeSv3d9lhm9metpxyRi-HnE2kJpZ84TRpZbkHWSnzyXfxA00piEpdo2iPyku63GLEanUSE2JKaj9s6OKIm8_hwpPsr1jgPaGnEVUafNmgfgSDJ9Zt9xJiGV2PcwEKGk03_LkG9_0w';

  static const profileStudentPortrait =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCL8H2El4lJ-naBu7qGmGA7PkXZeLb3vnMHkNwarYoiRAQR0ZMdH3tHNw8yAiM1v1UPZZx1nZfs-sRhxteZiTqWxlSLc-LvzVNxXa0vztjfrX12oW21ayMStQkY-ZyoEauQdfgVQQ3sPDrRwuYYTgJbrRf_bc9QZOY8AaDuGIti16tOU7Chi6NtZNS-vjKyFy0ATjiJdkanjRIjwedzCsD7yS87qUC06N-HHuooZw';
}

// ─────────────────────────────────────────────────────────────────────────────
// FIREBASE DATABASE LAYER
// ─────────────────────────────────────────────────────────────────────────────

String extractRegisteredName(Map<String, dynamic>? data) {
  if (data == null) return '';
  for (final key in [
    'name',
    'displayName',
    'fullName',
    'full_name',
    'preferredName',
    'studentName',
  ]) {
    final val = data[key];
    if (val is String && val.trim().isNotEmpty) {
      return val.trim();
    }
  }

  final firstName = data['firstName'] ?? data['first_name'];
  final lastName = data['lastName'] ?? data['last_name'];
  final first = firstName is String ? firstName.trim() : '';
  final last = lastName is String ? lastName.trim() : '';
  if (first.isNotEmpty || last.isNotEmpty) {
    return [first, last].where((part) => part.isNotEmpty).join(' ');
  }

  for (final key in ['userName', 'username']) {
    final val = data[key];
    if (val is String && val.trim().isNotEmpty) {
      return val.trim();
    }
  }

  return '';
}

String resolveUserDisplayName({
  Map<String, dynamic>? profileData,
  String? authDisplayName,
  String? email,
  String? fallbackName,
}) {
  final profileName = extractRegisteredName(profileData);
  if (profileName.isNotEmpty) return profileName;

  final authName = authDisplayName?.trim() ?? '';
  if (authName.isNotEmpty) return authName;

  final fallback = fallbackName?.trim() ?? '';
  if (fallback.isNotEmpty) return fallback;

  final emailName = (email ?? '').split('@').first.split('+').first;
  final words = emailName
      .replaceAll(RegExp(r'[^A-Za-z0-9]+'), ' ')
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty);
  if (words.isNotEmpty) {
    return words
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  return 'there';
}

class Db {
  Db(this.uid);
  final String uid;

  factory Db.current() {
    final user = FirebaseAuth.instance.currentUser;
    return Db(user?.uid ?? 'guest');
  }

  String get currentUid {
    final current = FirebaseAuth.instance.currentUser?.uid;
    if (current != null && current.isNotEmpty) return current;
    return uid;
  }

  DocumentReference<Map<String, dynamic>> get userDoc =>
      FirebaseFirestore.instance.collection('users').doc(currentUid);

  CollectionReference<Map<String, dynamic>> get checkins =>
      userDoc.collection('checkins');

  CollectionReference<Map<String, dynamic>> get assessments =>
      userDoc.collection('assessments');

  CollectionReference<Map<String, dynamic>> get reminders =>
      userDoc.collection('reminders');

  CollectionReference<Map<String, dynamic>> get notifications =>
      userDoc.collection('notifications');

  CollectionReference<Map<String, dynamic>> get routines =>
      userDoc.collection('routines');

  CollectionReference<Map<String, dynamic>> get journal =>
      userDoc.collection('journal');

  /// Seed initial friendly demo items for newly created users
  Future<void> seedInitialDataIfNeeded() async {
    try {
      final doc = await userDoc.get();
      if (!doc.exists) return;
      final data = doc.data() ?? {};
      if (data['seeded'] == true) return;

      // Ensure profile fields
      await userDoc.set({
        'university': data['university'] ?? 'State University • Campus Sanctuary',
        'major': data['major'] ?? 'Cognitive Psychology Major',
        'cohort': data['cohort'] ?? '3rd Year Undergraduate (Fall 2024)',
        'copingAnchor': data['copingAnchor'] ?? '4-7-8 Breathing & 20m Nature Walks',
        'trustedBuddy': data['trustedBuddy'] ?? 'Alex M. (Roommate) • (555) 234-8901',
        'companionTone': data['companionTone'] ?? 'Gentle & Warm',
        'studyComfortDimming': data['studyComfortDimming'] ?? true,
        'clinicalCadence': data['clinicalCadence'] ?? 'Every other Thursday • 4:00 PM',
        'seeded': true,
      }, SetOptions(merge: true));

      // Seed initial reminders
      final remSnap = await reminders.limit(1).get();
      if (remSnap.docs.isEmpty) {
        await reminders.doc('daily_evening').set({
          'title': 'Daily Evening Check-in',
          'time': '8:30 PM',
          'schedule': 'Mon – Sun (Daily)',
          'active': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
        await reminders.doc('weekly_reflection').set({
          'title': 'Weekly Wellness Reflection',
          'time': 'Sundays, 10:00 AM',
          'schedule': '15 min journal',
          'active': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      // Seed initial notifications
      final notifSnap = await notifications.limit(1).get();
      if (notifSnap.docs.isEmpty) {
        await notifications.doc('notif_1').set({
          'title': 'Emotional Milestone Reached 🎉',
          'body': 'You have logged check-ins for 5 consecutive days! View your streak badge and celebrate this pause.',
          'category': 'milestones',
          'timeAgo': '2h ago',
          'badge': 'Milestone',
          'action': 'View streak badge',
          'unread': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
        await notifications.doc('notif_2').set({
          'title': 'Weekly Assessment Reminder 🔔',
          'body': 'Your bi-weekly anxiety screener is ready whenever you feel comfortable. Take 3 minutes in a quiet space.',
          'category': 'reminders',
          'timeAgo': 'Today, 9:00 AM',
          'badge': 'Reminder',
          'action': 'Begin questionnaire',
          'unread': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
        await notifications.doc('notif_3').set({
          'title': 'New Guidance Available 🌿',
          'body': 'Based on your recent scores, we added a guided breathing audio exercise tailored for grounding.',
          'category': 'guidance',
          'timeAgo': 'Yesterday, 4:15 PM',
          'badge': 'Guidance',
          'action': 'Listen (4 min)',
          'unread': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
        await notifications.doc('notif_4').set({
          'title': 'Check-in Completed',
          'body': 'You recorded feeling "Calm & Grounded" on Wednesday. Reflection stored securely.',
          'category': 'reminders',
          'timeAgo': '2 days ago',
          'badge': 'Logged',
          'action': 'View mood log',
          'unread': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {
      // Non-blocking if offline or permission restricted
    }
  }

  /// Save daily pulse from the Home Dashboard
  Future<void> saveDailyPulse(DailyPulseMood mood) async {
    final now = DateTime.now();
    final today = dayKey(now);
    await checkins.doc(today).set({
      'date': today,
      'moodId': mood.id,
      'moodLabel': mood.label,
      'moodEmoji': mood.emoji,
      'moodScore': mood.score,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Save detailed headspace from the Profile Screen
  Future<void> saveHeadspace({
    required String emotionLabel,
    required String emoji,
    required double energy,
    required String stressDriver,
    required String reflectionNote,
  }) async {
    final now = DateTime.now();
    final today = dayKey(now);
    await checkins.doc(today).set({
      'date': today,
      'headspaceEmotion': emotionLabel,
      'headspaceEmoji': emoji,
      'energyLevel': energy.round(),
      'stressDriver': stressDriver,
      'reflectionNote': reflectionNote,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Also update current mood state on the user doc
    await userDoc.set({
      'currentMood': emotionLabel,
      'currentMoodEmoji': emoji,
      'energyLevel': energy.round(),
      'lastCheckinDate': today,
    }, SetOptions(merge: true));
  }

  /// Save completed clinical assessment
  Future<void> saveAssessment({
    required List<int> answers,
    required int totalScore,
    required String severityBand,
  }) async {
    await assessments.add({
      'answers': answers,
      'totalScore': totalScore,
      'severityBand': severityBand,
      'date': dayKey(DateTime.now()),
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Update user profile with latest assessment baseline
    await userDoc.set({
      'latestAssessmentScore': totalScore,
      'latestSeverityBand': severityBand,
      'lastAssessmentDate': dayKey(DateTime.now()),
    }, SetOptions(merge: true));
  }

  /// Save daily resilience routine checkbox
  Future<void> toggleRoutineItem(String routineId, bool completed) async {
    final today = dayKey(DateTime.now());
    await routines.doc(today).set({
      routineId: completed,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

void showSnack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(msg, style: T.bodySm(C.white)),
        backgroundColor: C.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rMd)),
      ),
    );
}
