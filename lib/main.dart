// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/storage/local_store.dart';
import 'core/supabase/supabase_config.dart';
import 'core/supabase/supabase_sync_service.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  final syncService = SupabaseConfig.initialized
      ? SupabaseSyncService(
          store: LocalStore(),
          client: Supabase.instance.client,
        )
      : null;
  syncService?.start();
  runApp(GlowUpApp(syncService: syncService));
}

class GlowUpApp extends StatelessWidget {
  final SupabaseSyncService? syncService;
  const GlowUpApp({super.key, this.syncService});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'GlowUp',
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    home: MainShell(syncService: syncService),
  );
}

class MainShell extends StatefulWidget {
  final SupabaseSyncService? syncService;
  const MainShell({super.key, this.syncService});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final store = LocalStore();
  int tab = 0;
  Set<String> done = {};
  Set<String> weeklyDone = {};
  int duration = 30;
  int streak = 0;
  int journalRefreshToken = 0;
  String goal = 'Clearer skin';

  @override
  void initState() {
    super.initState();
    Future.wait([
      store.loadChecks(),
      store.loadWeeklyChecks(),
      store.loadDuration(),
      store.loadGoal(),
      store.loadStreak(),
    ]).then((values) {
      if (mounted) {
        setState(() {
          done = values[0] as Set<String>;
          weeklyDone = values[1] as Set<String>;
          duration = values[2] as int;
          goal = values[3] as String;
          streak = values[4] as int;
        });
      }
    });
  }

  void toggle(String id) {
    setState(() => done.contains(id) ? done.remove(id) : done.add(id));
    store
        .saveChecks(done)
        .then((_) {
          widget.syncService?.requestSync();
          return store.loadStreak();
        })
        .then((value) {
          if (mounted) setState(() => streak = value);
        });
  }

  void toggleWeekly(String id) {
    setState(
      () =>
          weeklyDone.contains(id) ? weeklyDone.remove(id) : weeklyDone.add(id),
    );
    store
        .saveWeeklyChecks(weeklyDone)
        .then((_) => widget.syncService?.requestSync());
  }

  void changeDuration(int value) {
    setState(() => duration = value);
    store.saveDuration(value).then((_) => widget.syncService?.requestSync());
  }

  void changeGoal(String value) {
    setState(() => goal = value);
    store.saveGoal(value).then((_) => widget.syncService?.requestSync());
  }

  void handleCheckInSaved() => setState(() => journalRefreshToken++);

  @override
  Widget build(BuildContext context) {
    final pages = [
      TodayPage(
        done: done,
        weeklyDone: weeklyDone,
        onToggle: toggle,
        onToggleWeekly: toggleWeekly,
        duration: duration,
        goal: goal,
        streak: streak,
        onDurationChanged: changeDuration,
        onGoalChanged: changeGoal,
      ),
      CheckInPage(store: store, onSaved: handleCheckInSaved),
      const LibraryPage(),
      ProgressPage(store: store, refreshToken: journalRefreshToken),
      ProfilePage(store: store, syncService: widget.syncService),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        height: 72,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            selectedIcon: Icon(Icons.camera_alt),
            label: 'Check-In',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_rounded),
            selectedIcon: Icon(Icons.show_chart),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

const dailyHabits = <Habit>[
  Habit(
    'am_water',
    'Start with a glass of water',
    'Hydration',
    Icons.water_drop_outlined,
    'AM',
  ),
  Habit(
    'am_posture',
    'Two-minute posture reset',
    'Posture',
    Icons.accessibility_new,
    'AM',
  ),
  Habit(
    'am_skincare',
    'Gentle morning skincare',
    'Skin',
    Icons.spa_outlined,
    'AM',
  ),
  Habit(
    'pm_cleanse',
    'Cleanse and moisturize',
    'Skincare',
    Icons.nightlight_outlined,
    'PM',
  ),
  Habit(
    'pm_stretch',
    'Unwind with a neck stretch',
    'Mobility',
    Icons.self_improvement,
    'PM',
  ),
  Habit(
    'pm_prep',
    'Set out tomorrow’s essentials',
    'Routine',
    Icons.check_circle_outline,
    'PM',
  ),
];
const weeklyHabits = <Habit>[
  Habit(
    'wk_reset',
    'Reset your space and routine',
    'Weekly reset',
    Icons.restart_alt,
    'WEEKLY',
  ),
  Habit(
    'wk_reflect',
    'Reflect on what felt good',
    'Weekly reflection',
    Icons.edit_note,
    'WEEKLY',
  ),
  Habit(
    'wk_style',
    'Plan one outfit you enjoy',
    'Personal style',
    Icons.checkroom,
    'WEEKLY',
  ),
];

class Habit {
  final String id, title, tag, group;
  final IconData icon;
  const Habit(this.id, this.title, this.tag, this.icon, this.group);
}

class TodayPage extends StatelessWidget {
  final Set<String> done;
  final Set<String> weeklyDone;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onToggleWeekly;
  final int duration, streak;
  final String goal;
  final ValueChanged<int> onDurationChanged;
  final ValueChanged<String> onGoalChanged;
  const TodayPage({
    super.key,
    required this.done,
    required this.weeklyDone,
    required this.onToggle,
    required this.onToggleWeekly,
    required this.duration,
    required this.goal,
    required this.streak,
    required this.onDurationChanged,
    required this.onGoalChanged,
  });
  @override
  Widget build(BuildContext context) {
    final completedDaily = dailyHabits.where((h) => done.contains(h.id)).length;
    final progress = completedDaily / dailyHabits.length;
    final today = DateTime.now();
    final dateLabel =
        '${_weekday(today.weekday).toUpperCase()}, ${_month(today.month).toUpperCase()} ${today.day}';
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
      children: [
        _TopLine(label: dateLabel, trailing: '☀️'),
        const SizedBox(height: 20),
        Text(
          'A little better,\nevery day.',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 9),
        const Text(
          'Build a routine that feels good to keep.',
          style: TextStyle(color: AppColors.muted, fontSize: 14),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'YOUR DAILY RHYTHM',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 10,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$completedDaily of ${dailyHabits.length} habits done',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 52,
                      height: 52,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 5,
                            backgroundColor: AppColors.raised,
                            color: AppColors.accent,
                          ),
                          Center(
                            child: Text(
                              '${(progress * 100).round()}%',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: AppColors.raised,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: AppColors.peach,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$streak day streak',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    const Text(
                      'Keep your pace',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const _SectionTitle('YOUR PLAN'),
        const SizedBox(height: 9),
        Row(
          children: [
            for (final days in [30, 60, 90])
              Padding(
                padding: const EdgeInsets.only(right: 7),
                child: ChoiceChip(
                  label: Text('$days days'),
                  selected: duration == days,
                  onSelected: (_) => onDurationChanged(days),
                ),
              ),
          ],
        ),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: goal,
              isExpanded: true,
              icon: const Icon(Icons.expand_more, color: AppColors.accent),
              dropdownColor: AppColors.surface,
              items:
                  const [
                        'Clearer skin',
                        'Reduce morning puffiness',
                        'Better posture',
                        'Hair and style consistency',
                      ]
                      .map(
                        (g) => DropdownMenuItem(
                          value: g,
                          child: Text(g, style: const TextStyle(fontSize: 13)),
                        ),
                      )
                      .toList(),
              onChanged: (g) {
                if (g != null) onGoalChanged(g);
              },
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Your $duration-day plan · $goal',
          style: const TextStyle(color: AppColors.muted, fontSize: 11),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text('Today’s plan', style: Theme.of(context).textTheme.titleLarge),
            const Spacer(),
            _Pill(text: '$completedDaily / ${dailyHabits.length}'),
          ],
        ),
        const SizedBox(height: 12),
        const _SectionTitle('MORNING · AM'),
        const SizedBox(height: 8),
        ...dailyHabits
            .where((h) => h.group == 'AM')
            .map(
              (h) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _HabitTile(
                  habit: h,
                  checked: done.contains(h.id),
                  onTap: () => onToggle(h.id),
                ),
              ),
            ),
        const SizedBox(height: 7),
        const _SectionTitle('EVENING · PM'),
        const SizedBox(height: 8),
        ...dailyHabits
            .where((h) => h.group == 'PM')
            .map(
              (h) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _HabitTile(
                  habit: h,
                  checked: done.contains(h.id),
                  onTap: () => onToggle(h.id),
                ),
              ),
            ),
        const SizedBox(height: 7),
        Row(
          children: [
            const _SectionTitle('WEEKLY HABITS'),
            const Spacer(),
            _Pill(text: '${weeklyDone.length} / ${weeklyHabits.length}'),
          ],
        ),
        const SizedBox(height: 8),
        ...weeklyHabits.map(
          (h) => Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: _HabitTile(
              habit: h,
              checked: weeklyDone.contains(h.id),
              onTap: () => onToggleWeekly(h.id),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'QUICK RESET',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 10,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickCard(
                icon: Icons.accessibility_new,
                label: 'Posture check',
                sub: done.contains('am_posture')
                    ? 'Checked today'
                    : 'Tap to check off',
                tint: AppColors.accent,
                onTap: () => onToggle('am_posture'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickCard(
                icon: Icons.water_drop_outlined,
                label: 'Hydration',
                sub: done.contains('am_water')
                    ? 'Glass logged today'
                    : 'Tap to log a glass',
                tint: AppColors.peach,
                onTap: () => onToggle('am_water'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Small, repeatable habits tend to last. Choose what works for you.',
          style: TextStyle(fontSize: 12, color: AppColors.muted),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ObservationChoice {
  final String observation;
  final String nextStep;
  const _ObservationChoice(this.observation, this.nextStep);
}

class _ObservationPrompt {
  final String title;
  final IconData icon;
  final List<_ObservationChoice> choices;
  const _ObservationPrompt(this.title, this.icon, this.choices);
}

const _observationPrompts = <_ObservationPrompt>[
  _ObservationPrompt('Face shape and framing', Icons.face_outlined, [
    _ObservationChoice(
      'I noticed a softer or rounder outline',
      'Save a haircut or glasses reference with a similar outline.',
    ),
    _ObservationChoice(
      'I noticed a longer or more angular outline',
      'Try a frame or hairstyle reference that adds a little width.',
    ),
    _ObservationChoice(
      'I am still figuring it out',
      'Take a relaxed photo at eye level in even light next time.',
    ),
  ]),
  _ObservationPrompt('Symmetry cues', Icons.balance_outlined, [
    _ObservationChoice(
      'The relaxed view felt balanced',
      'Keep the camera level and compare similar lighting next time.',
    ),
    _ObservationChoice(
      'I noticed small natural differences',
      'Use a neutral pose; small differences are normal and need no correction.',
    ),
    _ObservationChoice(
      'Lighting made it hard to tell',
      'Face a window and avoid overhead shadows for the next check-in.',
    ),
  ]),
  _ObservationPrompt('Morning puffiness or fatigue', Icons.wb_twilight_outlined, [
    _ObservationChoice(
      'I looked and felt rested',
      'Keep the sleep and morning routine that feels sustainable.',
    ),
    _ObservationChoice(
      'I felt a little puffy or tired',
      'Notice sleep timing and hydration over a few days; avoid judging one morning.',
    ),
    _ObservationChoice(
      'No clear pattern yet',
      'Add a simple rested / tired note at your next check-in.',
    ),
  ]),
  _ObservationPrompt('Hair, brows, and grooming', Icons.content_cut, [
    _ObservationChoice(
      'My usual grooming felt right',
      'Repeat the small steps that feel comfortable and easy to maintain.',
    ),
    _ObservationChoice(
      'I want to try a small refresh',
      'Save one haircut or brow reference and ask for a low-maintenance option.',
    ),
    _ObservationChoice(
      'I am not sure what suits me',
      'Try brushing hair or brows into place and note what feels natural.',
    ),
  ]),
  _ObservationPrompt('Style fit and frames', Icons.checkroom_outlined, [
    _ObservationChoice(
      'The fit and colors felt comfortable',
      'Save this outfit or frame combination as a reference.',
    ),
    _ObservationChoice(
      'I want to test another fit or color',
      'Try one alternate color or frame shape at a time in natural light.',
    ),
    _ObservationChoice(
      'I am still exploring',
      'Notice comfort and fit first; there is no single correct style.',
    ),
  ]),
];

class _ObservationField extends StatelessWidget {
  final _ObservationPrompt prompt;
  final _ObservationChoice? selected;
  final ValueChanged<_ObservationChoice> onChanged;
  const _ObservationField({
    required this.prompt,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(prompt.icon, color: AppColors.accent, size: 18),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                prompt.title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        DropdownButtonHideUnderline(
          child: DropdownButton<_ObservationChoice>(
            value: selected,
            isExpanded: true,
            hint: const Text(
              'Choose a gentle reflection',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            dropdownColor: AppColors.raised,
            items: prompt.choices
                .map(
                  (choice) => DropdownMenuItem(
                    value: choice,
                    child: Text(
                      choice.observation,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                )
                .toList(),
            onChanged: (choice) {
              if (choice != null) onChanged(choice);
            },
          ),
        ),
        if (selected != null)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              'Next step · ${selected!.nextStep}',
              style: const TextStyle(
                fontSize: 11,
                height: 1.4,
                color: AppColors.muted,
              ),
            ),
          ),
      ],
    ),
  );
}

class CheckInPage extends StatefulWidget {
  final LocalStore store;
  final VoidCallback onSaved;
  const CheckInPage({super.key, required this.store, required this.onSaved});
  @override
  State<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends State<CheckInPage> {
  final picker = ImagePicker();
  final noteController = TextEditingController();
  String? front, side;
  bool saving = false;
  final Map<String, _ObservationChoice> observations = {};

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Future<void> choose(bool isFront) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final file = await picker.pickImage(
        source: source,
        imageQuality: 88,
        maxWidth: 1600,
      );
      if (file == null || !mounted) return;
      final directory = await getApplicationDocumentsDirectory();
      final photoDirectory = Directory(
        '${directory.path}${Platform.pathSeparator}checkins',
      );
      await photoDirectory.create(recursive: true);
      final suffix = isFront ? 'front' : 'side';
      final destination =
          '${photoDirectory.path}${Platform.pathSeparator}${DateTime.now().microsecondsSinceEpoch}_$suffix.jpg';
      final saved = await File(file.path).copy(destination);
      setState(() {
        if (isFront) {
          front = saved.path;
        } else {
          side = saved.path;
        }
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Photo picker is unavailable here. ${error.message ?? 'You can still save a note.'}',
          ),
        ),
      );
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Photo tools are not available on this device. You can still save a note.',
          ),
        ),
      );
    } on FileSystemException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not keep this photo on the device. Please try another image.',
          ),
        ),
      );
    }
  }

  Future<void> saveEntry() async {
    if (front == null &&
        side == null &&
        noteController.text.trim().isEmpty &&
        observations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a photo or a short note first.')),
      );
      return;
    }
    setState(() => saving = true);
    await widget.store.saveEntry(
      CheckInEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt: DateTime.now(),
        frontPath: front,
        sidePath: side,
        note: noteController.text.trim(),
        observations: observations.map(
          (key, value) => MapEntry(
            key,
            '${value.observation} · Next step: ${value.nextStep}',
          ),
        ),
      ),
    );
    if (!mounted) return;
    widget.onSaved();
    setState(() {
      saving = false;
      front = null;
      side = null;
      noteController.clear();
      observations.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Check-in saved on this device.')),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      const _TopLine(label: 'YOUR PRIVATE JOURNAL', trailing: '🔒'),
      const SizedBox(height: 22),
      Text('Check-in', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      const Text(
        'A gentle snapshot of your routine over time. Your photos stay on this device.',
        style: TextStyle(color: AppColors.muted),
      ),
      const SizedBox(height: 22),
      _PhotoSlot(
        title: 'Front view',
        subtitle: 'Front · camera or gallery · eye level',
        path: front,
        onTap: () => choose(true),
      ),
      const SizedBox(height: 12),
      _PhotoSlot(
        title: 'Side view',
        subtitle: 'Side · camera or gallery · natural posture',
        path: side,
        onTap: () => choose(false),
      ),
      const SizedBox(height: 16),
      const _InfoCard(
        icon: Icons.light_mode_outlined,
        title: 'For a useful comparison',
        body:
            'Face a window or use soft, even light. Keep the camera at eye level, use the same distance each time, and let your shoulders relax. Skip filters and intense posing.',
      ),
      const SizedBox(height: 16),
      const _SectionTitle('PRACTICAL OBSERVATIONS'),
      const SizedBox(height: 8),
      const Text(
        'Choose what feels useful. Each reflection includes a low-pressure next step.',
        style: TextStyle(color: AppColors.muted, fontSize: 12),
      ),
      const SizedBox(height: 9),
      ..._observationPrompts.map(
        (prompt) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _ObservationField(
            prompt: prompt,
            selected: observations[prompt.title],
            onChanged: (choice) =>
                setState(() => observations[prompt.title] = choice),
          ),
        ),
      ),
      const SizedBox(height: 8),
      const _SectionTitle('NOTES FOR YOU'),
      const SizedBox(height: 9),
      TextField(
        controller: noteController,
        maxLines: 3,
        decoration: const InputDecoration(
          hintText:
              'What felt good? Any small routine or style step to try next?',
        ),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: saving ? null : saveEntry,
        icon: const Icon(Icons.bookmark_add_outlined),
        label: Text(saving ? 'Saving…' : 'Save check-in on device'),
      ),
      const SizedBox(height: 14),
      const Text(
        'Lifestyle and grooming only; not medical or dermatological advice. GlowUp does not score your appearance.',
        style: TextStyle(fontSize: 12, color: AppColors.muted),
        textAlign: TextAlign.center,
      ),
    ],
  );
}

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String filter = 'All';
  final filters = const ['All', 'Posture', 'Skin', 'Grooming', 'Hair', 'Style'];
  @override
  Widget build(BuildContext context) {
    final items = [
      const _Guide(
        'Posture & mobility',
        'Chin tucks and posture reset · 3 min',
        Icons.accessibility_new,
        'Posture',
        AppColors.accent,
        180,
        'Sit tall, soften your shoulders, and draw your chin gently back. Hold for a breath, release, then repeat slowly. Keep the movement small and comfortable.',
      ),
      const _Guide(
        'Neck mobility flow',
        'Side stretch and upper back · 4 min',
        Icons.self_improvement,
        'Posture',
        AppColors.peach,
        240,
        'Sit tall and let one ear drift toward the shoulder without lifting it. Return to center and switch sides. Then clasp your hands in front, gently round your upper back, and breathe. Keep each stretch easy; stop if anything hurts.',
      ),
      const _Guide(
        'Desk posture reset',
        'Shoulders, screen height, and easy movement · 2 min',
        Icons.chair_alt_outlined,
        'Posture',
        AppColors.accent,
        120,
        'Let your feet rest comfortably, soften your shoulders, and bring your screen near eye level. Do five easy shoulder rolls, then stand or change position if it feels good. A reminder to vary positions is more useful than holding a rigid pose.',
      ),
      const _Guide(
        'Balanced skin · simple routine',
        'Combination or oily · low-cost basics',
        Icons.spa_outlined,
        'Skin',
        AppColors.accent,
        300,
        'Morning: gentle cleanse or rinse, light moisturizer, and broad spectrum sunscreen. Evening: gentle cleanser and a light moisturizer. Keep the routine simple and patch test new products.',
      ),
      const _Guide(
        'Combination or oily · flexible budget',
        'Keep the routine gentle and uncluttered',
        Icons.spa_outlined,
        'Skin',
        AppColors.accent,
        300,
        'Use a gentle cleanser, a light moisturizer, and broad spectrum sunscreen. If you want an optional product, add only one at a time and patch test first; a higher price does not guarantee a better fit.',
      ),
      const _Guide(
        'Comfort-first skin basics',
        'Dry or sensitive · low-cost options',
        Icons.water_drop_outlined,
        'Skin',
        AppColors.peach,
        300,
        'Choose a fragrance-free gentle cleanser and a basic moisturizer. Apply moisturizer while skin is slightly damp. Use sunscreen in the daytime. Introduce one product at a time and stop if irritation occurs.',
      ),
      const _Guide(
        'Dry or sensitive · flexible budget',
        'Fragrance-free, comfort-first choices',
        Icons.water_drop_outlined,
        'Skin',
        AppColors.peach,
        300,
        'Prioritize a gentle cleanser, a comfortable moisturizer, and daytime sunscreen. Look for fragrance-free basics if those feel better for you. Keep the number of products small and stop using anything that irritates your skin.',
      ),
      const _Guide(
        'Normal or unsure · starter routine',
        'Three simple steps · low-cost options',
        Icons.check_circle_outline,
        'Skin',
        AppColors.accent,
        240,
        'Start with a gentle cleanser, basic moisturizer, and broad spectrum sunscreen. You do not need to identify a skin type before starting a simple routine. Add products only when you have a clear reason.',
      ),
      const _Guide(
        'Everyday grooming',
        'Simple, low-cost five-minute routine',
        Icons.face_retouching_natural,
        'Grooming',
        AppColors.peach,
        300,
        'Brush brows into place, tidy only stray hairs if you want, and use a gentle cleanser and moisturizer. Keep tools clean. There is no required grooming standard; choose what feels like you.',
      ),
      const _Guide(
        'Find your hair rhythm',
        'Wash, condition, and style basics',
        Icons.content_cut,
        'Hair',
        AppColors.accent,
        300,
        'Adjust wash frequency to your scalp comfort. Condition the lengths, detangle gently, and use lower heat when practical. For a haircut, bring reference photos and ask for a low-maintenance shape.',
      ),
      const _Guide(
        'Choose a low-maintenance haircut',
        'Bring references and discuss upkeep',
        Icons.content_cut,
        'Hair',
        AppColors.peach,
        240,
        'Collect two or three haircut references, then ask a stylist how each would work with your natural texture and desired upkeep. Ask for a small change first if you are unsure.',
      ),
      const _Guide(
        'Facial hair and brow tidy-up',
        'Shape gently · keep your natural look',
        Icons.face_retouching_natural,
        'Grooming',
        AppColors.accent,
        240,
        'Brush brows and facial hair into their natural direction. If trimming, use clean tools and remove only a little at a time. A stylist or barber can suggest a shape that is easy to maintain.',
      ),
      const _Guide(
        'Explore glasses frames',
        'Comfort, fit, and your preferred shape',
        Icons.remove_red_eye_outlined,
        'Style',
        AppColors.peach,
        180,
        'Compare frame widths near your temples, check that the bridge feels comfortable, and try one shape with a different outline from your face. Choose what feels and looks right to you.',
      ),
      const _Guide(
        'Find colors you enjoy wearing',
        'A simple color harmony exercise',
        Icons.palette_outlined,
        'Style',
        AppColors.accent,
        180,
        'In daylight, hold two clothing colors near your face and notice which one you enjoy wearing. Repeat with a neutral color. Treat this as a preference exercise, not a rule about skin tone.',
      ),
      const _Guide(
        'Personal style, made simple',
        'Comfort, fit, and everyday outfits',
        Icons.checkroom_outlined,
        'Style',
        AppColors.peach,
        240,
        'Pick a comfortable outfit, check the fit at shoulders and waist, and try one color or accessory you enjoy. Save a reference photo for a future haircut or outfit idea.',
      ),
    ];
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const _TopLine(label: 'LEARN AT YOUR OWN PACE', trailing: '✦'),
        const SizedBox(height: 22),
        Text('The library', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text(
          'Useful guides for the things you can control.',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: filters
                .map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(s),
                      selected: filter == s,
                      onSelected: (_) => setState(() => filter = s),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 14),
        ...items
            .where((g) => filter == 'All' || g.category == filter)
            .map(
              (g) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _GuideTile(guide: g),
              ),
            ),
        const SizedBox(height: 8),
        const _InfoCard(
          icon: Icons.timer_outlined,
          title: 'Move comfortably',
          body:
              'Stop any movement that causes pain. These guides are general wellness tips, not a substitute for professional advice.',
        ),
      ],
    );
  }
}

class _Guide {
  final String title, subtitle, category;
  final IconData icon;
  final Color tint;
  final int seconds;
  final String instructions;
  const _Guide(
    this.title,
    this.subtitle,
    this.icon,
    this.category,
    this.tint,
    this.seconds,
    this.instructions,
  );
}

class ProgressPage extends StatefulWidget {
  final LocalStore store;
  final int refreshToken;
  const ProgressPage({
    super.key,
    required this.store,
    required this.refreshToken,
  });
  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  List<CheckInEntry> entries = [];
  Map<String, Set<String>> history = {};
  int streak = 0;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  void didUpdateWidget(covariant ProgressPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshToken != oldWidget.refreshToken) refresh();
  }

  Future<void> refresh() async {
    final result = await Future.wait([
      widget.store.loadEntries(),
      widget.store.loadAllChecks(),
      widget.store.loadStreak(),
    ]);
    if (!mounted) return;
    setState(() {
      entries = result[0] as List<CheckInEntry>;
      history = result[1] as Map<String, Set<String>>;
      streak = result[2] as int;
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: 6 - i)),
    );
    final activeDays = days
        .where((d) => (history[widget.store.dayKey(d)] ?? {}).isNotEmpty)
        .length;
    final latest = entries.isNotEmpty ? entries.first : null;
    final earlier = entries.length > 1 ? entries.last : null;
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const _TopLine(label: 'CONSISTENCY OVER PERFECTION', trailing: '↗'),
        const SizedBox(height: 22),
        Text(
          'Your progress',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'Notice the routines you’re building.',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'THIS WEEK',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 17),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final day in days)
                      _Bar(
                        day: _weekdayShort(day.weekday),
                        value:
                            ((history[widget.store.dayKey(day)]?.length ?? 0) /
                                    dailyHabits.length)
                                .clamp(0.0, 1.0)
                                .toDouble(),
                        active:
                            widget.store.dayKey(day) == widget.store.dayKey(),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'You showed up $activeDays ${activeDays == 1 ? 'day' : 'days'} this week.',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                value: '$streak',
                label: 'day streak',
                icon: Icons.local_fire_department_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                value: '${entries.length}',
                label: 'check-ins',
                icon: Icons.bookmark_border,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text(
              'Check-in journal',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Spacer(),
            const _Pill(text: 'On device'),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Newest first · entries and photos are stored on this device.',
          style: TextStyle(color: AppColors.muted, fontSize: 11),
        ),
        const SizedBox(height: 8),
        if (latest != null && earlier != null) ...[
          _InfoCard(
            icon: Icons.compare_arrows,
            title: 'Earlier and recent',
            body:
                '${_formatDate(earlier.createdAt)}  →  ${_formatDate(latest.createdAt)} · Compare photos saved on this device.',
          ),
          const SizedBox(height: 10),
          _ComparisonCard(earlier: earlier, recent: latest),
          const SizedBox(height: 18),
        ],
        if (entries.isEmpty) const _EmptyJournal(),
        ...entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _JournalEntryCard(entry: entry),
          ),
        ),
        const SizedBox(height: 18),
        const _InfoCard(
          icon: Icons.lock_outline,
          title: 'Your photos are private',
          body:
              'Progress images are stored locally on your device and are not part of account sync.',
        ),
      ],
    );
  }
}

class ProfilePage extends StatefulWidget {
  final LocalStore store;
  final SupabaseSyncService? syncService;
  const ProfilePage({super.key, required this.store, this.syncService});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? reminder;
  String? signedInEmail;
  SyncStatus syncStatus = SyncStatus.localOnly;
  @override
  void initState() {
    super.initState();
    signedInEmail = widget.syncService?.signedInEmail.value;
    syncStatus = widget.syncService?.status.value ?? SyncStatus.localOnly;
    widget.syncService?.signedInEmail.addListener(_accountChanged);
    widget.syncService?.status.addListener(_syncStatusChanged);
    widget.store.loadReminder().then((value) {
      if (mounted) {
        setState(() => reminder = value);
      }
    });
  }

  void _accountChanged() {
    if (mounted) {
      setState(() => signedInEmail = widget.syncService?.signedInEmail.value);
    }
  }

  void _syncStatusChanged() {
    if (mounted) {
      setState(
        () => syncStatus =
            widget.syncService?.status.value ?? SyncStatus.localOnly,
      );
    }
  }

  @override
  void dispose() {
    widget.syncService?.signedInEmail.removeListener(_accountChanged);
    widget.syncService?.status.removeListener(_syncStatusChanged);
    super.dispose();
  }

  String get _syncLabel => switch (syncStatus) {
    SyncStatus.localOnly => 'Local only',
    SyncStatus.syncing => 'Syncing',
    SyncStatus.synced => 'Synced',
    SyncStatus.pending => 'Queued for retry',
    SyncStatus.accountConflict => 'Account mismatch',
  };

  Future<void> _openAccount() async {
    final service = widget.syncService;
    if (signedInEmail != null && service != null) {
      final signOut = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sign out?'),
          content: Text(
            'You’ll sign out of $signedInEmail. Your local photos, notes, and device data will stay on this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sign out'),
            ),
          ],
        ),
      );
      if (signOut == true) {
        try {
          await service.signOut();
        } catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Could not sign out: $error')),
            );
          }
        }
      }
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (_) => _EmailAccountSheet(service: service),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      const _TopLine(label: 'YOUR SPACE', trailing: '⚙'),
      const SizedBox(height: 22),
      Text(
        'Profile & settings',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 8),
      const Text(
        'Keep your plan personal and private.',
        style: TextStyle(color: AppColors.muted),
      ),
      const SizedBox(height: 20),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.accentDeep,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      signedInEmail == null
                          ? 'Using GlowUp locally'
                          : 'Signed in with email',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      signedInEmail ?? 'No account needed to get started',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      _SettingsTile(
        icon: Icons.mail_outline,
        title: signedInEmail == null ? 'Sign in with Email' : 'Sign out',
        subtitle: signedInEmail == null
            ? 'Optional · guest mode stays available'
            : 'Keep this device’s local data',
        onTap: _openAccount,
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          const Icon(Icons.cloud_outlined, size: 17, color: AppColors.muted),
          const SizedBox(width: 8),
          const Text(
            'Account sync',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const Spacer(),
          _Pill(text: _syncLabel),
        ],
      ),
      const SizedBox(height: 9),
      _SettingsTile(
        icon: Icons.notifications_none,
        title: 'Daily reminders',
        subtitle: reminder == null
            ? 'Choose a time that suits you'
            : 'Daily reminder · $reminder',
        onTap: () async {
          final time = await showTimePicker(
            context: context,
            initialTime: const TimeOfDay(hour: 8, minute: 0),
          );
          if (time != null && context.mounted) {
            final formatted = time.format(context);
            await widget.store.saveReminder(formatted);
            widget.syncService?.requestSync();
            if (mounted) setState(() => reminder = formatted);
          }
        },
      ),
      const SizedBox(height: 9),
      _SettingsTile(
        icon: Icons.photo_library_outlined,
        title: 'Photos stay on this device',
        subtitle: 'Local storage controls',
        onTap: () => _showPrivacy(context),
      ),
      const SizedBox(height: 12),
      const _InfoCard(
        icon: Icons.cloud_sync_outlined,
        title: 'What syncs when you sign in',
        body:
            'Plan duration and focus, daily and weekly habit completion, streak, and reminder preference sync to your account. Check-in photos, private notes, and appearance observations stay on this device and are never uploaded.',
      ),
      const SizedBox(height: 18),
      const _SectionTitle('ABOUT GLOWUP'),
      const SizedBox(height: 9),
      const _InfoCard(
        icon: Icons.favorite_border,
        title: 'A note on self-care',
        body:
            'GlowUp supports practical grooming, movement, and routine habits. It does not rate your face or define how you should look.',
      ),
      const SizedBox(height: 12),
      const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Lifestyle and grooming information only. GlowUp is not medical or dermatological advice. For personal health concerns, speak with a qualified professional.',
            style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5),
          ),
        ),
      ),
      const SizedBox(height: 24),
      const Center(
        child: Text(
          'GlowUp · small steps, steady care',
          style: TextStyle(color: AppColors.muted, fontSize: 11),
        ),
      ),
    ],
  );
}

class _EmailAccountSheet extends StatefulWidget {
  final SupabaseSyncService? service;
  const _EmailAccountSheet({required this.service});
  @override
  State<_EmailAccountSheet> createState() => _EmailAccountSheetState();
}

class _EmailAccountSheetState extends State<_EmailAccountSheet> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool creatingAccount = false;
  bool submitting = false;
  String? message;
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => message = 'Enter a valid email address.');
      return;
    }
    if (password.length < 6) {
      setState(() => message = 'Use a password with at least 6 characters.');
      return;
    }
    final service = widget.service;
    if (service == null) {
      setState(
        () => message =
            'Supabase is not configured. You can keep using GlowUp locally.',
      );
      return;
    }
    setState(() {
      submitting = true;
      message = null;
    });
    try {
      if (creatingAccount) {
        final response = await service.signUp(email, password);
        if (!mounted) return;
        if (response.session == null) {
          setState(() {
            submitting = false;
            message =
                'Check your email to confirm the new account, then sign in here.';
          });
          return;
        }
      } else {
        await service.signIn(email, password);
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() {
          submitting = false;
          message = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        24,
        22,
        MediaQuery.of(context).viewInsets.bottom + 26,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              creatingAccount
                  ? 'Create an email account'
                  : 'Sign in with Email',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 9),
            const Text(
              'Guest mode always works. Your plan settings, habit history, streak, and reminder preference can sync to this account. Photos, private notes, and appearance observations stay on this device.',
              style: TextStyle(color: AppColors.muted, height: 1.45),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                hintText: 'Email address',
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: passwordController,
              obscureText: true,
              autofillHints: [
                creatingAccount
                    ? AutofillHints.newPassword
                    : AutofillHints.password,
              ],
              decoration: const InputDecoration(
                hintText: 'Password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 10),
              Text(
                message!,
                style: TextStyle(
                  color: message!.startsWith('Check your email')
                      ? AppColors.accent
                      : AppColors.peach,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
            if (widget.service == null) ...[
              const SizedBox(height: 10),
              const Text(
                'Account access is unavailable in local mode. Configure SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY to enable it.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: submitting || widget.service == null ? null : submit,
                child: Text(
                  submitting
                      ? 'Please wait…'
                      : creatingAccount
                      ? 'Create account'
                      : 'Sign in',
                ),
              ),
            ),
            TextButton(
              onPressed: submitting
                  ? null
                  : () => setState(() {
                      creatingAccount = !creatingAccount;
                      message = null;
                    }),
              child: Text(
                creatingAccount
                    ? 'Already have an account? Sign in'
                    : 'New here? Create an account',
              ),
            ),
            const Text(
              'If email confirmation is enabled in Supabase, check your inbox after sign-up. Sign-out never clears this device’s local data.',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void _showPrivacy(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Local storage'),
    content: const Text(
      'Check-in photos are copied into GlowUp’s private app storage on this device. Habit progress, plan settings, notes, and reminder time are stored locally. Nothing syncs unless an account provider is connected; check-in photos stay local.',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Got it'),
      ),
    ],
  ),
);

class _TopLine extends StatelessWidget {
  final String label, trailing;
  const _TopLine({required this.label, required this.trailing});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        label,
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 10,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
        ),
      ),
      const Spacer(),
      Text(trailing, style: const TextStyle(fontSize: 16)),
    ],
  );
}

class _Pill extends StatelessWidget {
  final String text;
  const _Pill({required this.text});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: AppColors.raised,
      borderRadius: BorderRadius.circular(AppSpace.pill),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.muted,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _HabitTile extends StatelessWidget {
  final Habit habit;
  final bool checked;
  final VoidCallback onTap;
  const _HabitTile({
    required this.habit,
    required this.checked,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: checked ? AppColors.accentDeep : AppColors.raised,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                habit.icon,
                color: checked ? AppColors.accent : AppColors.muted,
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      decoration: checked ? TextDecoration.lineThrough : null,
                      color: checked ? AppColors.muted : AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    habit.tag,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              checked ? Icons.check_circle : Icons.circle_outlined,
              color: checked ? AppColors.accent : AppColors.line,
              size: 22,
            ),
          ],
        ),
      ),
    ),
  );
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label, sub;
  final Color tint;
  final VoidCallback onTap;
  const _QuickCard({
    required this.icon,
    required this.label,
    required this.sub,
    required this.tint,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: tint, size: 21),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
            const SizedBox(height: 3),
            Text(
              sub,
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: AppColors.muted,
      fontSize: 10,
      letterSpacing: 1.2,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title, body;
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.raised.withValues(alpha: .55),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.accent, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                body,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.muted,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PhotoSlot extends StatelessWidget {
  final String title, subtitle;
  final String? path;
  final VoidCallback onTap;
  const _PhotoSlot({
    required this.title,
    required this.subtitle,
    required this.path,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(22),
    child: Container(
      height: 142,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 86,
            height: 108,
            decoration: BoxDecoration(
              color: AppColors.raised,
              borderRadius: BorderRadius.circular(15),
            ),
            child: path == null
                ? const Icon(Icons.add_a_photo_outlined, color: AppColors.muted)
                : path != null && File(path!).existsSync()
                ? Image.file(
                    File(path!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.muted,
                    ),
                  )
                : const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.accent,
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 12),
                const Text(
                  'ADD PHOTO',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _GuideTile extends StatelessWidget {
  final _Guide guide;
  const _GuideTile({required this.guide});
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: guide.tint.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(guide.icon, color: guide.tint),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  guide.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  guide.subtitle,
                  style: const TextStyle(color: AppColors.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => _GuideDialog(guide: guide),
            ),
            icon: const Icon(
              Icons.play_circle_outline,
              color: AppColors.accent,
              size: 27,
            ),
          ),
        ],
      ),
    ),
  );
}

class _GuideDialog extends StatefulWidget {
  final _Guide guide;
  const _GuideDialog({required this.guide});
  @override
  State<_GuideDialog> createState() => _GuideDialogState();
}

class _GuideDialogState extends State<_GuideDialog> {
  int seconds = 0;
  Timer? timer;
  bool running = false;
  @override
  void initState() {
    super.initState();
    seconds = widget.guide.seconds;
  }

  void startOrPause() {
    if (running) {
      timer?.cancel();
      setState(() => running = false);
      return;
    }
    if (seconds <= 0) setState(() => seconds = widget.guide.seconds);
    setState(() => running = true);
    timer = Timer.periodic(const Duration(seconds: 1), (tick) {
      if (!mounted) return;
      if (seconds <= 1) {
        tick.cancel();
        setState(() {
          seconds = 0;
          running = false;
        });
      } else {
        setState(() => seconds--);
      }
    });
  }

  void reset() {
    timer?.cancel();
    setState(() {
      seconds = widget.guide.seconds;
      running = false;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.guide.title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.guide.subtitle,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        Text(
          '• ${widget.guide.instructions.replaceAll('. ', '\n• ')}',
          style: const TextStyle(fontSize: 13, height: 1.5),
        ),
        const SizedBox(height: 20),
        Center(
          child: Text(
            '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}',
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700),
          ),
        ),
        Center(
          child: TextButton.icon(
            onPressed: startOrPause,
            icon: Icon(running ? Icons.pause : Icons.play_arrow),
            label: Text(
              running
                  ? 'Pause timer'
                  : seconds == 0
                  ? 'Start again'
                  : 'Start timer',
            ),
          ),
        ),
        Center(
          child: TextButton.icon(
            onPressed: reset,
            icon: const Icon(Icons.restart_alt, size: 18),
            label: const Text('Reset'),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () {
          timer?.cancel();
          Navigator.pop(context);
        },
        child: const Text('Done'),
      ),
    ],
  );
}

class _Bar extends StatelessWidget {
  final String day;
  final double value;
  final bool active;
  const _Bar({required this.day, required this.value, this.active = false});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 25,
        height: 90,
        alignment: Alignment.bottomCenter,
        decoration: BoxDecoration(
          color: AppColors.raised,
          borderRadius: BorderRadius.circular(9),
        ),
        child: FractionallySizedBox(
          heightFactor: value,
          child: Container(
            decoration: BoxDecoration(
              color: active ? AppColors.accent : AppColors.line,
              borderRadius: BorderRadius.circular(9),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        day,
        style: TextStyle(
          color: active ? AppColors.accent : AppColors.muted,
          fontSize: 10,
        ),
      ),
    ],
  );
}

class _MetricCard extends StatelessWidget {
  final String value, label;
  final IconData icon;
  const _MetricCard({
    required this.value,
    required this.label,
    required this.icon,
  });
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.accent, size: 19),
          const SizedBox(height: 9),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    ),
  );
}

class _JournalEntryCard extends StatelessWidget {
  final CheckInEntry entry;
  const _JournalEntryCard({required this.entry});
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(AppSpace.radius),
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(_formatDate(entry.createdAt)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.note.isNotEmpty) Text(entry.note),
                if (entry.observations.isNotEmpty) ...[
                  if (entry.note.isNotEmpty) const SizedBox(height: 12),
                  const Text(
                    'Observations and next steps',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  for (final observation in entry.observations.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Text(
                        '${observation.key}\n${observation.value}',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                ],
                if (entry.note.isEmpty && entry.observations.isEmpty)
                  const Text('Photo check-in saved locally.'),
                const SizedBox(height: 10),
                const Text(
                  'Personal appearance notes only; not medical or dermatological advice.',
                  style: TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            _LocalPhoto(
              path: entry.frontPath ?? entry.sidePath,
              width: 54,
              height: 60,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatDate(entry.createdAt),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.note.isEmpty ? 'Photo check-in' : entry.note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
                  ),
                  if (entry.observations.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${entry.observations.length} saved observations · tap to view',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            _Pill(
              text: entry.frontPath == null && entry.sidePath == null
                  ? 'Note'
                  : [
                      if (entry.frontPath != null) 'Front',
                      if (entry.sidePath != null) 'Side',
                    ].join(' + '),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ComparisonCard extends StatelessWidget {
  final CheckInEntry earlier, recent;
  const _ComparisonCard({required this.earlier, required this.recent});
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                _LocalPhoto(
                  path: earlier.frontPath ?? earlier.sidePath,
                  width: double.infinity,
                  height: 142,
                ),
                const SizedBox(height: 7),
                Text(
                  _formatDate(earlier.createdAt),
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 9),
            child: Icon(Icons.arrow_forward, size: 18, color: AppColors.accent),
          ),
          Expanded(
            child: Column(
              children: [
                _LocalPhoto(
                  path: recent.frontPath ?? recent.sidePath,
                  width: double.infinity,
                  height: 142,
                ),
                const SizedBox(height: 7),
                Text(
                  _formatDate(recent.createdAt),
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _LocalPhoto extends StatelessWidget {
  final String? path;
  final double width, height;
  const _LocalPhoto({
    required this.path,
    required this.width,
    required this.height,
  });
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(13),
    child: SizedBox(
      width: width,
      height: height,
      child: path != null && File(path!).existsSync()
          ? Image.file(
              File(path!),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _placeholder(),
            )
          : _placeholder(),
    ),
  );
  Widget _placeholder() => Container(
    color: AppColors.raised,
    child: const Center(
      child: Icon(Icons.image_outlined, color: AppColors.muted),
    ),
  );
}

class _EmptyJournal extends StatelessWidget {
  const _EmptyJournal();
  @override
  Widget build(BuildContext context) => const _InfoCard(
    icon: Icons.photo_camera_back_outlined,
    title: 'Your journal starts with you',
    body:
        'Save a check-in from the Check-In tab. Photos and notes stay in this app on your device.',
  );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(18),
    child: ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: Icon(icon, color: AppColors.accent),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11, color: AppColors.muted),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.muted,
        size: 20,
      ),
    ),
  );
}

String _weekday(int value) => const [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
][value - 1];

String _weekdayShort(int value) =>
    const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][value - 1];

String _month(int value) => const [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
][value - 1];

String _formatDate(DateTime date) =>
    '${_month(date.month).substring(0, 3)} ${date.day}, ${date.year}';
