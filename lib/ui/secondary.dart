import 'dart:async';
import 'package:flutter/material.dart';
import '../model/wellness_view_model.dart';
import 'design.dart';
import 'auth.dart';
import 'tracking.dart';

Future<void> manageDevices(BuildContext context, WellnessViewModel vm) =>
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Connected devices'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ActionRow(
              title: 'Galaxy Watch',
              subtitle: vm.demoWatch
                  ? 'Sample device connected'
                  : 'Sample device disconnected',
              icon: Icons.watch_outlined,
            ),
            const CaptionText(
              'Demo only. No Bluetooth connection or device readings are used.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              vm.toggleWatch();
              Navigator.pop(ctx);
            },
            child: Text(vm.demoWatch ? 'Disconnect sample' : 'Connect sample'),
          ),
        ],
      ),
    );

class ActivityScreen extends StatelessWidget {
  const ActivityScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Header(
        kicker: 'Movement & heart',
        title: 'Activity & vitals',
        subtitle: 'Steps, distance and heart rate in one place.',
        back: vm.back,
      ),
      const SizedBox(height: 16),
      Panel(
        gradient: heroGradient,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Expanded(child: Eyebrow('Daily movement', color: ink)),
                CaptionText('Sample sensor', color: blueDark),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comma(vm.steps),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      CaptionText('of ${comma(vm.stepGoal)} steps'),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${vm.distanceKm} km',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    const CaptionText('Distance'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ProgressLine(vm.steps / vm.stepGoal),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ActionRow(
              icon: Icons.favorite_border,
              iconBg: pink,
              iconColor: const Color(0xFF9F4672),
              title: 'Heart rate',
              subtitle: 'Today’s average · sample watch',
              trailing: Text(
                vm.demoWatch ? '${vm.heartRate} bpm' : '—',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (vm.demoWatch) ...[
              const SizedBox(height: 10),
              const SizedBox(
                height: 70,
                width: double.infinity,
                child: CustomPaint(painter: HeartLine()),
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CaptionText('6 AM', size: 10),
                  CaptionText('10 AM', size: 10),
                  CaptionText('2 PM', size: 10),
                ],
              ),
            ],
            const SizedBox(height: 9),
            const CaptionText(
              'Heart rate is available when a compatible device is connected. This screen uses fictional values.',
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      const SectionTitle('Connected devices'),
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: ActionRow(
          icon: Icons.watch_outlined,
          title: 'Galaxy Watch',
          subtitle: vm.demoWatch ? 'Sample device · 1:50 PM' : 'Not connected',
          trailing: LinkButton('Manage', () => manageDevices(context, vm)),
        ),
      ),
    ],
  );
}

class HeartLine extends CustomPainter {
  const HeartLine();
  @override
  void paint(Canvas c, Size s) {
    final grid = Paint()
      ..color = const Color(0xFFD9E3F0)
      ..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = s.height * i / 2;
      c.drawLine(Offset(0, y), Offset(s.width, y), grid);
    }
    final p = Path()..moveTo(0, s.height * .68);
    const v = [.68, .50, .64, .24, .49, .29, .61, .43, .57, .38];
    for (var i = 1; i < v.length; i++) {
      final x0 = s.width * (i - 1) / (v.length - 1);
      final x = s.width * i / (v.length - 1);
      p.cubicTo(
        (x0 + x) / 2,
        s.height * v[i - 1],
        (x0 + x) / 2,
        s.height * v[i],
        x,
        s.height * v[i],
      );
    }
    c.drawPath(
      p,
      Paint()
        ..color = blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.3,
    );
  }

  @override
  bool shouldRepaint(covariant HeartLine oldDelegate) => false;
}

class NearbyScreen extends StatefulWidget {
  const NearbyScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  String filter = 'All places';
  bool sample = true;
  NearbyPlace? selected;
  IconData iconFor(NearbyPlace p) => p.category == 'Parks'
      ? Icons.park_outlined
      : p.category == 'Gyms'
      ? Icons.fitness_center
      : Icons.favorite_border;
  Color tintFor(NearbyPlace p) => p.category == 'Parks'
      ? green
      : p.category == 'Gyms'
      ? pale
      : pink;
  void showPlace(NearbyPlace p) {
    setState(() => selected = p);
    infoDialog(
      context,
      p.name,
      'Sample facility · ${p.distance.toStringAsFixed(1)} km\n${p.detail}\nIllustrative data, not a real place or GPS result.',
      icon: iconFor(p),
    );
  }

  @override
  Widget build(BuildContext context) {
    final places = sample
        ? samplePlaces
              .where((p) => filter == 'All places' || p.category == filter)
              .toList()
        : <NearbyPlace>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Header(
          kicker: 'Explore locally',
          title: 'Nearby',
          subtitle: 'Find places that support your routine.',
          back: widget.vm.back,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final item in ['All places', 'Parks', 'Gyms', 'Clinics'])
              ChoicePill(
                item,
                selected: filter == item,
                onTap: () => setState(() {
                  filter = item;
                  selected = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          child: ActionRow(
            icon: Icons.location_on_outlined,
            title: sample ? 'Use sample location' : 'Sample location disabled',
            subtitle: 'GPS not connected',
            onTap: () => setState(() {
              sample = !sample;
              selected = null;
            }),
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 1.6,
            child: LayoutBuilder(
              builder: (ctx, c) {
                return Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(painter: SampleMapPainter()),
                    ),
                    if (sample)
                      Positioned(
                        left: c.maxWidth * .46 - 8,
                        top: c.maxHeight * .52 - 8,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                    for (final p in places)
                      Positioned(
                        left: (c.maxWidth * p.x - 21)
                            .clamp(0.0, c.maxWidth - 42)
                            .toDouble(),
                        top: (c.maxHeight * p.y - 21)
                            .clamp(0.0, c.maxHeight - 42)
                            .toDouble(),
                        child: IconButton(
                          tooltip: p.name,
                          onPressed: () => showPlace(p),
                          icon: Icon(
                            Icons.location_on,
                            size: selected == p ? 34 : 28,
                            color: blue,
                          ),
                        ),
                      ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: IconButton.filledTonal(
                        tooltip: 'Centre sample location',
                        onPressed: () => setState(() {
                          sample = true;
                          selected = null;
                        }),
                        icon: const Icon(Icons.near_me_outlined, color: blue),
                      ),
                    ),
                    const Positioned(
                      left: 8,
                      bottom: 6,
                      child: Text(
                        'Illustrative map',
                        style: TextStyle(
                          color: ink,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        CaptionText('$filter · Sorted by sample distance'),
        const SizedBox(height: 14),
        const SectionTitle('Closest to you'),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: places.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CaptionText(
                    'Enable the sample location to see facilities.',
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < places.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: Color(0xFFE0E8F2)),
                      ActionRow(
                        icon: iconFor(places[i]),
                        iconBg: tintFor(places[i]),
                        title: places[i].name,
                        subtitle: places[i].detail,
                        trailing: Text(
                          '${places[i].distance.toStringAsFixed(1)} km',
                          style: const TextStyle(
                            color: blueDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        onTap: () => showPlace(places[i]),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class SampleMapPainter extends CustomPainter {
  const SampleMapPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFDCE5EB),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w * .27, h * .31),
        const Radius.circular(18),
      ),
      Paint()..color = const Color(0xFFC4E3D2),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .74, h * .55, w * .26, h * .45),
        const Radius.circular(18),
      ),
      Paint()..color = const Color(0xFFC4E3D2),
    );
    final river = Path()
      ..moveTo(-5, h * .72)
      ..cubicTo(w * .25, h * .44, w * .36, h * 1.12, w * .58, h * .84)
      ..cubicTo(w * .8, h * .45, w * .85, h * .75, w + 6, h * .54);
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFFA9CEF0)
        ..strokeWidth = 21
        ..style = PaintingStyle.stroke,
    );
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 7;
    for (final y in [.22, .43, .65]) {
      canvas.drawLine(Offset(0, h * y), Offset(w, h * (y + .02)), road);
    }
    for (final x in [.16, .43, .68, .87]) {
      canvas.drawLine(Offset(w * x, 0), Offset(w * (x - .07), h), road);
    }
    void label(String t, double x, double y) {
      final p = TextPainter(
        text: TextSpan(
          text: t,
          style: const TextStyle(color: muted, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      p.paint(canvas, Offset(w * x, h * y));
    }

    label('Willow Park', .03, .05);
    label('University Ave', .59, .29);
    label('Market Street', .55, .48);
    label('Riverside', .78, .86);
  }

  @override
  bool shouldRepaint(covariant SampleMapPainter oldDelegate) => false;
}

class RemindersScreen extends StatelessWidget {
  const RemindersScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  Future<void> editQuiet(BuildContext context) async {
    final start = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 22, minute: 0),
      helpText: 'Quiet hours start',
    );
    if (start == null || !context.mounted) return;
    final end = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 7, minute: 0),
      helpText: 'Quiet hours end',
    );
    if (end != null && context.mounted)
      vm.setQuietHours('${start.format(context)} to ${end.format(context)}');
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Header(
        kicker: 'Make time for you',
        title: 'Reminders',
        subtitle: 'Choose when you’d like a nudge.',
        back: vm.back,
      ),
      const SizedBox(height: 16),
      Panel(
        gradient: heroGradient,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: const ActionRow(
          icon: Icons.notifications_none,
          title: 'Notification preview',
          subtitle: 'Device permissions are not connected.',
        ),
      ),
      const SizedBox(height: 16),
      const SectionTitle('Daily schedule'),
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        child: Column(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const Divider(height: 1, color: Color(0xFFE0E8F2)),
              ActionRow(
                icon: const [
                  Icons.water_drop_outlined,
                  Icons.restaurant_outlined,
                  Icons.bolt_outlined,
                ][i],
                title: const [
                  'Water breaks',
                  'Meal check-in',
                  'Movement break',
                ][i],
                subtitle: const [
                  'Every 2 hours · 8 AM–8 PM',
                  'Daily at 7:00 PM',
                  'Weekdays at 4:00 PM',
                ][i],
                trailing: Switch(
                  value: vm.reminders[i],
                  onChanged: (v) => vm.toggleReminder(i, v),
                  activeThumbColor: Colors.white,
                  activeTrackColor: blue,
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 14),
      Panel(
        color: pale,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: ActionRow(
          icon: Icons.bedtime_outlined,
          title: 'Quiet hours',
          subtitle: vm.quietHours,
          onTap: () => editQuiet(context),
        ),
      ),
      const SizedBox(height: 14),
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        child: ActionRow(
          icon: Icons.notifications_none,
          title: 'Send test alert',
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => const TestAlertDialog(),
          ),
        ),
      ),
    ],
  );
}

class TestAlertDialog extends StatefulWidget {
  const TestAlertDialog({super.key});
  @override
  State<TestAlertDialog> createState() => _TestAlertDialogState();
}

class _TestAlertDialogState extends State<TestAlertDialog> {
  bool ready = false;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(milliseconds: 750), () {
      if (mounted) setState(() => ready = true);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    icon: const Icon(Icons.notifications_none, color: blueDark),
    title: Text(ready ? 'Time for a water break' : 'Scheduling test alert…'),
    content: CaptionText(
      ready
          ? 'Bluewell · Test notification (preview only)'
          : 'The in-app preview will appear in a moment.',
    ),
    actions: [
      FullButton(
        ready ? 'Dismiss' : 'Cancel',
        () => Navigator.pop(context),
        secondary: true,
      ),
    ],
  );
}

Future<void> editProfile(
  BuildContext context,
  WellnessViewModel vm,
) => showDialog<void>(
  context: context,
  builder: (ctx) => Dialog(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 470),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Edit health details'),
            const CaptionText(
              'Optional demo details. Do not enter real health information.',
            ),
            const SizedBox(height: 12),
            PersonalFields(
              initial: vm.profile,
              button: 'Save details',
              edit: true,
              onSave: (p) {
                vm.updateProfile(p);
                Navigator.pop(ctx);
              },
            ),
            LinkButton('Cancel', () => Navigator.pop(ctx)),
          ],
        ),
      ),
    ),
  ),
);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  Widget build(BuildContext context) {
    final p = vm.profile;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Header(
          kicker: 'Your wellness',
          title: 'Profile',
          subtitle: 'Manage your goals, health details and devices.',
        ),
        const SizedBox(height: 16),
        Panel(
          gradient: heroGradient,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          child: ActionRow(
            icon: Icons.person_outline,
            title: p.name,
            subtitle: p.activity,
            trailing: LinkButton('Edit', () => editProfile(context, vm)),
          ),
        ),
        const SizedBox(height: 14),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Health profile',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  LinkButton('Edit details', () => editProfile(context, vm)),
                ],
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  for (final item in [
                    ('AGE', p.age?.toString() ?? '—'),
                    (
                      'HEIGHT',
                      p.height == null ? '—' : '${decimal(p.height)} cm',
                    ),
                    (
                      'WEIGHT',
                      p.weight == null ? '—' : '${decimal(p.weight)} kg',
                    ),
                  ])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Panel(
                          color: const Color(0xFFEDF3FA),
                          padding: const EdgeInsets.all(9),
                          radius: 11,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.$1,
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: .7,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                item.$2,
                                style: const TextStyle(
                                  color: ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _ProfileLine('Date of birth', displayDate(p.birthDate)),
              const SizedBox(height: 8),
              _ProfileLine('Wellness goal', p.goal),
              const SizedBox(height: 5),
              ActionRow(
                title: 'Gender · ${p.gender}',
                subtitle:
                    'Health notes · ${p.notes.isEmpty ? 'None' : 'Added'}',
                onTap: () => vm.open(AppScreen.gender),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          child: Column(
            children: [
              ActionRow(
                icon: Icons.bolt_outlined,
                title: 'Daily goals',
                subtitle: 'Water · calories · steps',
                onTap: () => editGoals(context, vm),
              ),
              const Divider(height: 1),
              ActionRow(
                icon: Icons.notifications_none,
                title: 'Reminders',
                subtitle: '${vm.activeReminders} active reminders',
                onTap: () => vm.open(AppScreen.reminders),
              ),
              const Divider(height: 1),
              ActionRow(
                icon: Icons.watch_outlined,
                title: 'Connected devices',
                subtitle: vm.demoWatch
                    ? 'Galaxy Watch · sample connected'
                    : 'No connected device',
                onTap: () => manageDevices(context, vm),
              ),
              if (vm.showCycle) ...[
                const Divider(height: 1),
                ActionRow(
                  icon: Icons.calendar_month_outlined,
                  iconBg: pink,
                  iconColor: const Color(0xFF9F4672),
                  title: 'Cycle tracking',
                  subtitle: 'Private sample cycle details',
                  onTap: () => vm.open(AppScreen.cycle),
                ),
              ],
              const Divider(height: 1),
              ActionRow(
                icon: Icons.shield_outlined,
                title: 'Privacy & data',
                subtitle: 'Manage your health information',
                onTap: () => infoDialog(
                  context,
                  'Privacy & data',
                  'Bluewell is a front-end demo. Entries are held only in memory and are reset on logout or restart. No credentials, health records or photos are sent. The production backend must implement consent, secure storage and deletion.',
                  icon: Icons.lock_outline,
                ),
              ),
              const Divider(height: 1),
              ActionRow(
                icon: Icons.cloud_outlined,
                title: 'Sync & offline',
                subtitle: vm.syncLabel,
                onTap: () => vm.open(AppScreen.sync),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileLine extends StatelessWidget {
  const _ProfileLine(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: CaptionText(label)),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            color: ink,
          ),
        ),
      ),
    ],
  );
}

class GenderScreen extends StatelessWidget {
  const GenderScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: LinkButton('‹  Profile', vm.back),
      ),
      const SizedBox(height: 12),
      const Header(
        kicker: 'Your wellness',
        title: 'Gender preference',
        subtitle: 'Choose what appears in your health profile.',
      ),
      const SizedBox(height: 16),
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          children: [
            for (final g in genderOptions.where(
              (x) => x != 'Not specified',
            )) ...[
              ActionRow(
                title: g,
                subtitle: g == 'Woman'
                    ? 'Show Cycle tracking in Profile'
                    : 'Hide Cycle tracking',
                trailing: Icon(
                  vm.profile.gender == g ? Icons.check : Icons.chevron_right,
                  color: blueDark,
                ),
                onTap: () => vm.setGender(g),
              ),
              if (g != 'Prefer not to say') const Divider(height: 1),
            ],
          ],
        ),
      ),
      const SizedBox(height: 14),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CaptionText('Current selection', color: blueDark),
            const SizedBox(height: 5),
            Text(
              vm.profile.gender,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      const Row(
        children: [
          Icon(Icons.lock_outline, color: blueDark, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: CaptionText('You can change this anytime in Profile.'),
          ),
        ],
      ),
    ],
  );
}

class CycleScreen extends StatelessWidget {
  const CycleScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  Widget build(BuildContext context) {
    final end = vm.nextPeriod.add(const Duration(days: 4));
    final lastEnd = vm.periodStart.add(const Duration(days: 4));
    final days = vm.nextPeriod.difference(demoDate).inDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: LinkButton('‹  Profile', vm.back),
        ),
        const SizedBox(height: 12),
        const Header(
          kicker: 'Wellness / Cycle',
          title: 'Cycle tracking',
          subtitle: 'Record periods and see an estimated next date.',
        ),
        const SizedBox(height: 16),
        if (!vm.showCycle)
          Panel(
            child: Column(
              children: [
                const CaptionText(
                  'Cycle tracking is hidden by your current profile preference.',
                ),
                LinkButton(
                  'Return to Profile',
                  () => vm.selectTab(AppScreen.profile),
                ),
              ],
            ),
          )
        else ...[
          Panel(
            gradient: cycleGradient,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow(
                  'Estimated next period',
                  color: Color(0xFF98456F),
                ),
                const SizedBox(height: 8),
                Text(
                  '${shortDate(vm.nextPeriod)}–${end.month == vm.nextPeriod.month ? end.day : shortDate(end)}',
                  style: const TextStyle(
                    fontSize: 31,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                CaptionText(
                  'Cycle day ${demoDate.difference(vm.periodStart).inDays + 1} · $days days until estimated start',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('December 2026'),
                Row(
                  children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                      .map(
                        (s) => Expanded(
                          child: Text(
                            s,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: muted, fontSize: 11),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                for (var row = 0; row < 5; row++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      children: List.generate(7, (col) {
                        final n = row * 7 + col;
                        if (n < 1 || n > 31)
                          return const Expanded(child: SizedBox(height: 30));
                        final d = DateTime(2026, 12, n);
                        final logged =
                            !d.isBefore(vm.periodStart) && !d.isAfter(lastEnd);
                        final estimated =
                            !d.isBefore(vm.nextPeriod) && !d.isAfter(end);
                        return Expanded(
                          child: Container(
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: logged
                                  ? const Color(0xFFD47DA7)
                                  : estimated
                                  ? pink
                                  : Colors.transparent,
                              border: Border.all(
                                color: d == demoDate
                                    ? blue
                                    : Colors.transparent,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$n',
                              style: TextStyle(
                                fontSize: 12,
                                color: logged ? Colors.white : ink,
                                fontWeight: d == demoDate
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                const Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  children: [
                    CaptionText('● Logged period', color: Color(0xFF98456F)),
                    CaptionText('○ Estimated period'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Panel(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CaptionText('Last period'),
                      Text(
                        vm.periodLogged
                            ? shortDate(vm.periodStart)
                            : 'Nov 12–16',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Panel(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CaptionText('Typical cycle'),
                      Text(
                        '28 days',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FullButton(
            'Log period start',
            () => vm.open(AppScreen.logPeriod),
            icon: Icons.add,
          ),
          const SizedBox(height: 10),
          const CaptionText(
            'Sample estimates can change and aren’t a form of contraception. Cycle dates are fictional and not medical guidance.',
          ),
        ],
      ],
    );
  }
}

class LogPeriodScreen extends StatefulWidget {
  const LogPeriodScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  State<LogPeriodScreen> createState() => _LogPeriodScreenState();
}

class _LogPeriodScreenState extends State<LogPeriodScreen> {
  DateTime date = demoDate;
  String flow = 'Light', symptoms = 'None selected';
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: LinkButton('‹  Cycle tracking', widget.vm.back),
      ),
      const SizedBox(height: 12),
      const Header(
        kicker: 'Wellness / Cycle',
        title: 'Log period',
        subtitle: 'Add a start date and any details you want to track.',
      ),
      const SizedBox(height: 16),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('Period start date'),
            for (final d in [
              demoDate,
              demoDate.subtract(const Duration(days: 1)),
            ])
              ActionRow(
                title: shortDate(d),
                subtitle: d == demoDate ? 'Thursday · Today' : 'Wednesday',
                trailing: Icon(
                  date == d ? Icons.check : Icons.circle_outlined,
                  color: blueDark,
                  size: 18,
                ),
                onTap: () => setState(() => date = d),
              ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('Flow & symptoms'),
            SelectField(
              label: 'Flow',
              value: flow,
              options: const ['Light', 'Medium', 'Heavy', 'Not specified'],
              onChanged: (s) => setState(() => flow = s),
            ),
            const SizedBox(height: 12),
            SelectField(
              label: 'Symptoms',
              value: symptoms,
              options: const [
                'None selected',
                'Cramps',
                'Headache',
                'Fatigue',
                'Other',
              ],
              onChanged: (s) => setState(() => symptoms = s),
            ),
            const SizedBox(height: 8),
            const CaptionText('Tap to change the sample selections.'),
          ],
        ),
      ),
      const SizedBox(height: 14),
      FullButton(
        'Save period start',
        widget.vm.showCycle
            ? () {
                widget.vm.logPeriod(date, flow, symptoms);
                widget.vm.back();
              }
            : null,
        icon: Icons.check,
      ),
      const SizedBox(height: 12),
      const Row(
        children: [
          Icon(Icons.lock_outline, color: blueDark, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: CaptionText(
              'Cycle details are separate from your public profile. Demo data is not persisted.',
            ),
          ),
        ],
      ),
    ],
  );
}

class SyncScreen extends StatelessWidget {
  const SyncScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: LinkButton(
          '‹  ${vm.currentTab == AppScreen.profile ? 'Profile' : 'Today'}',
          vm.back,
        ),
      ),
      const SizedBox(height: 12),
      const Header(
        kicker: 'Bluewell / Connection',
        title: 'Sync & offline',
        subtitle: 'See what’s available when your connection drops.',
      ),
      const SizedBox(height: 16),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              vm.offline ? Icons.cloud_off_outlined : Icons.cloud_outlined,
              color: blueDark,
            ),
            const SizedBox(height: 8),
            Text(
              vm.syncLabel,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            CaptionText(
              vm.offline
                  ? 'Your demo dashboard remains available in memory. ${vm.pendingChanges} simulated changes are queued.'
                  : 'Your recent demo dashboard stays available. Reconnect simulates clearing the queue.',
            ),
            const SizedBox(height: 8),
            const CaptionText(
              'No SQLite, network check, or actual server sync is implemented. Restarting or logging out clears demo entries.',
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      FullButton(
        vm.offline ? 'Simulate reconnecting' : 'Simulate going offline',
        vm.toggleOffline,
        secondary: true,
      ),
      const SizedBox(height: 10),
      FullButton('Refresh dashboard', () {
        vm.refresh();
        toast(
          context,
          vm.offline
              ? 'Offline demo · showing cached in-memory values'
              : 'Demo dashboard refreshed',
        );
      }),
      const SizedBox(height: 10),
      FullButton(
        'Open meal form',
        () => vm.open(AppScreen.logMeal),
        secondary: true,
      ),
      const SizedBox(height: 10),
      FullButton('Log out', () async {
        final yes = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Log out?'),
            content: const CaptionText(
              'This clears all changes made in the demo, including pending entries.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Log out'),
              ),
            ],
          ),
        );
        if (yes == true) vm.logout();
      }, secondary: true),
    ],
  );
}
