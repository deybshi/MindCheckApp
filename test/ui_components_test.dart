import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_check/main.dart';

void main() {
  testWidgets('Auth screen preserves the full logo on a narrow phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: AuthPage()));
    await tester.pumpAndSettle();

    final logo = tester.widget<Image>(
      find.byWidgetPredicate(
        (widget) => widget is Image && widget.semanticLabel == 'MindCheck logo',
      ),
    );
    expect(logo.fit, BoxFit.contain);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SoftCard and PillButton render with stitch theme styling', (
    tester,
  ) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SoftCard(
            child: Column(
              children: [
                const Text('Card Title'),
                PillButton(label: 'Action Button', onTap: () => tapped = true),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Card Title'), findsOneWidget);
    expect(find.text('Action Button'), findsOneWidget);

    await tester.tap(find.text('Action Button'));
    expect(tapped, isTrue);
  });

  testWidgets('BadgePill renders dot, icon and text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              BadgePill(text: 'Clinical Screener', dotColor: C.primary),
              BadgePill(text: 'Due in 2 days', icon: Icons.schedule),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Clinical Screener'), findsOneWidget);
    expect(find.text('Due in 2 days'), findsOneWidget);
    expect(find.byIcon(Icons.schedule), findsOneWidget);
  });

  test('Daily Pulse has all 5 Stitch emotions and scores', () {
    expect(dailyPulseMoods.length, 5);
    expect(dailyPulseMoods.map((m) => m.id).toList(), [
      'peaceful',
      'calm',
      'neutral',
      'anxious',
      'overwhelmed',
    ]);
    expect(pulseMoodById('peaceful')?.emoji, '😌');
    expect(pulseMoodById('calm')?.emoji, '🌿');
    expect(pulseMoodById('neutral')?.emoji, '😐');
    expect(pulseMoodById('anxious')?.emoji, '😟');
    expect(pulseMoodById('overwhelmed')?.emoji, '😣');
  });

  test('Clinical Assessment has 10 validated questions and 4 options', () {
    expect(assessmentQuestions.length, 10);
    expect(assessmentOptions.length, 4);
    expect(getSeverityBand(3), 'Minimal Anxiety');
    expect(getSeverityBand(7), 'Mild Anxiety');
    expect(getSeverityBand(12), 'Moderate Anxiety');
    expect(getSeverityBand(20), 'Elevated Symptoms');
  });

  test(
    'extractRegisteredName extracts registered name from firestore data keys without touching email',
    () {
      expect(
        extractRegisteredName({
          'name': 'John Doe',
          'email': 'john@example.com',
        }),
        'John Doe',
      );
      expect(
        extractRegisteredName({
          'displayName': 'Jane Smith',
          'email': 'jane@example.com',
        }),
        'Jane Smith',
      );
      expect(
        extractRegisteredName({
          'fullName': 'Carlos Ray',
          'email': 'carlos@example.com',
        }),
        'Carlos Ray',
      );
      expect(
        extractRegisteredName({
          'preferredName': 'Alex',
          'email': 'alex@example.com',
        }),
        'Alex',
      );
      expect(
        extractRegisteredName({'first_name': 'Morgan', 'last_name': 'Lee'}),
        'Morgan Lee',
      );
      expect(
        extractRegisteredName({
          'username': 'morganlee',
          'first_name': 'Morgan',
          'last_name': 'Lee',
        }),
        'Morgan Lee',
      );
      expect(extractRegisteredName({'email': 'someone@example.com'}), '');
      expect(extractRegisteredName(null), '');
    },
  );

  test('resolveUserDisplayName uses Firebase data and readable fallbacks', () {
    expect(
      resolveUserDisplayName(
        profileData: {'name': 'Morgan Lee'},
        authDisplayName: 'Auth Name',
        email: 'morgan.lee@example.com',
      ),
      'Morgan Lee',
    );
    expect(
      resolveUserDisplayName(
        authDisplayName: 'Auth Name',
        email: 'morgan.lee@example.com',
      ),
      'Auth Name',
    );
    expect(
      resolveUserDisplayName(email: 'morgan.lee+mindcheck@example.com'),
      'Morgan Lee',
    );
    expect(resolveUserDisplayName(), 'there');
  });

  testWidgets(
    'AssessmentPage auto-advances to next question upon selecting an answer',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AssessmentPage(db: Db('test-user'), onCompleteReturn: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Starts on Question 1
      expect(find.textContaining('Question 1'), findsOneWidget);

      // Tap the first option ("Not at all")
      await tester.tap(find.text('Not at all'));
      await tester.pump(); // triggers selection highlight

      // Wait for the auto-advance delay (260ms) and page transition (360ms)
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      // Now automatically on Question 2 without clicking next!
      expect(find.textContaining('Question 2'), findsOneWidget);
      expect(find.text('Previous'), findsOneWidget);

      // Tap Previous to verify going back works smoothly
      await tester.tap(find.text('Previous'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      // Back to Question 1 with previous answer preserved and Next available
      expect(find.textContaining('Question 1'), findsOneWidget);
      expect(find.text('Next Question'), findsOneWidget);
    },
  );

  testWidgets(
    'AssessmentPage completes all 10 questions with auto-advance and reaches result view',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AssessmentPage(db: Db('test-user'), onCompleteReturn: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (int i = 0; i < 10; i++) {
        expect(find.textContaining('Question ${i + 1}'), findsOneWidget);
        await tester.tap(find.text('Not at all'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
      }

      expect(find.text('Assessment Complete'), findsOneWidget);
      expect(find.text('Minimal Anxiety'), findsOneWidget);
      expect(find.text('Return to Dashboard'), findsOneWidget);
    },
  );

  testWidgets('UserInitialAvatar displays uppercase first letter of name', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              UserInitialAvatar(name: 'Alex Johnson'),
              UserInitialAvatar(name: 'carlos'),
              UserInitialAvatar(name: ''),
            ],
          ),
        ),
      ),
    );

    expect(find.text('A'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('U'), findsOneWidget);
  });

  testWidgets(
    'AppHeader displays UserInitialAvatar with first letter of logged in user',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppHeader(
              title: 'MindCheck',
              userName: 'David',
              onProfileTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('MindCheck'), findsOneWidget);
      expect(find.text('D'), findsOneWidget);
      expect(find.byType(UserInitialAvatar), findsOneWidget);
    },
  );
}
