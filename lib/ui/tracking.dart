import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../model/wellness_view_model.dart';
import 'design.dart';

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
    required this.onTap,
    this.tint = pale,
    this.iconColor = blue,
  });
  final IconData icon;
  final String label, value, detail;
  final Color tint, iconColor;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: whiteCard,
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(icon, bg: tint, color: iconColor, size: 34),
            const SizedBox(height: 8),
            CaptionText(label, size: 11),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 19,
                color: ink,
              ),
              softWrap: true,
            ),
            CaptionText(detail, size: 10),
          ],
        ),
      ),
    ),
  );
}

class TodayScreen extends StatelessWidget {
  const TodayScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Header(
        kicker: 'Thursday, December 3',
        title: 'Good morning, ${vm.firstName}',
        subtitle: 'Here’s how your day is shaping up.',
        bell: () => vm.open(AppScreen.reminders),
      ),
      const SizedBox(height: 16),
      Row(
        children: List.generate(7, (i) {
          final date = vm.dashboardDisplayDate;

          final monday = DateTime(
            date.year,
            date.month,
            date.day - date.weekday + 1,
          );

          final day = DateTime(monday.year, monday.month, monday.day + i);

          final selected =
              day.year == date.year &&
              day.month == date.month &&
              day.day == date.day;

          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == 6 ? 0 : 5),
              child: Material(
                color: selected ? blue : whiteCard,
                borderRadius: BorderRadius.circular(13),
                child: InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: () {
                    if (!selected) {
                      toast(context, 'Open Progress to view recorded history.');
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Column(
                      children: [
                        Text(
                          const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][i],
                          style: TextStyle(
                            fontSize: 10,
                            color: selected ? Colors.white : muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            fontSize: 15,
                            color: selected ? Colors.white : ink,
                            fontWeight: FontWeight.w800,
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
      ),
      const SizedBox(height: 16),
      Panel(
        gradient: heroGradient,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('Daily movement', color: ink),
                      const SizedBox(height: 8),
                      Text(
                        comma(vm.steps),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 40,
                          color: ink,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 5),
                      CaptionText('of ${comma(vm.stepGoal)} steps'),
                      const SizedBox(height: 3),
                      CaptionText('${vm.distanceKm} km walked'),
                    ],
                  ),
                ),
                GoalRing(vm.steps / vm.stepGoal, Icons.directions_walk_rounded),
              ],
            ),
            const SizedBox(height: 14),
            FullButton(
              'View activity',
              () => vm.open(AppScreen.activity),
              secondary: true,
              icon: Icons.chevron_right,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      const SectionTitle('Your daily snapshot'),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: MetricTile(
              icon: Icons.water_drop_outlined,
              label: 'Water',
              value: liters(vm.waterMl),
              detail: 'of ${liters(vm.waterGoal)}',
              onTap: () => vm.selectTab(AppScreen.water),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: MetricTile(
              icon: Icons.restaurant_outlined,
              label: 'Calories',
              value: comma(vm.calories),
              detail: 'of ${comma(vm.calorieGoal)} kcal',
              tint: amber,
              iconColor: const Color(0xFF936314),
              onTap: () => vm.selectTab(AppScreen.meals),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: MetricTile(
              icon: Icons.favorite_border,
              label: 'Heart rate',
              value: vm.demoWatch ? '${vm.heartRate}' : '—',
              detail: vm.demoWatch ? 'bpm average' : 'Not connected',
              tint: pink,
              iconColor: const Color(0xFF9F4672),
              onTap: () => vm.open(AppScreen.activity),
            ),
          ),
        ],
      ),
      const SizedBox(height: 15),
      Panel(
        color: pale,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        child: ActionRow(
          icon: Icons.notifications_none,
          title: 'Time for a water break',
          subtitle: vm.reminders.first
              ? 'Next reminder at 2:00 PM'
              : 'Water reminders off',
          onTap: () => vm.open(AppScreen.reminders),
        ),
      ),
      const SizedBox(height: 4),
      ActionRow(
        title: 'Explore nearby places',
        onTap: () => vm.open(AppScreen.nearby),
      ),
      const SizedBox(height: 4),
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        child: ActionRow(
          icon: Icons.cloud_outlined,
          title: vm.syncLabel,
          onTap: () => vm.open(AppScreen.sync),
        ),
      ),
    ],
  );
}

Future<void> editGoals(
  BuildContext context,
  WellnessViewModel vm, {
  bool waterOnly = false,
}) async {
  if (vm.goalsBusy || vm.dashboardBusy) {
    toast(context, 'Please wait for the current operation to finish.');
    return;
  }

  final values = await showDialog<List<int>>(
    context: context,
    builder: (ctx) => _GoalsDialog(vm: vm, waterOnly: waterOnly),
  );

  if (values == null || !context.mounted) {
    return;
  }

  final success = await vm.saveGoals(
    water: values[0],
    calories: values[1],
    steps: values[2],
  );

  if (!context.mounted) return;

  if (success) {
    toast(context, 'Daily goals saved successfully.');
  } else {
    toast(context, vm.goalsError ?? 'Unable to save daily goals.');
  }
}

class _GoalsDialog extends StatefulWidget {
  const _GoalsDialog({required this.vm, required this.waterOnly});
  final WellnessViewModel vm;
  final bool waterOnly;
  @override
  State<_GoalsDialog> createState() => _GoalsDialogState();
}

class _GoalsDialogState extends State<_GoalsDialog> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _water, _cal, _steps;
  @override
  void initState() {
    super.initState();
    _water = TextEditingController(text: '${widget.vm.waterGoal}');
    _cal = TextEditingController(text: '${widget.vm.calorieGoal}');
    _steps = TextEditingController(text: '${widget.vm.stepGoal}');
  }

  @override
  void dispose() {
    _water.dispose();
    _cal.dispose();
    _steps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.waterOnly ? 'Edit daily goal' : 'Daily goals'),
    content: SingleChildScrollView(
      child: Form(
        key: _key,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel(
              'Water (mL)',
              TextFormField(
                controller: _water,
                keyboardType: TextInputType.number,
                validator: positiveInt,
              ),
            ),
            if (!widget.waterOnly) ...[
              const SizedBox(height: 12),
              FieldLabel(
                'Calories (kcal)',
                TextFormField(
                  controller: _cal,
                  keyboardType: TextInputType.number,
                  validator: positiveInt,
                ),
              ),
              const SizedBox(height: 12),
              FieldLabel(
                'Steps',
                TextFormField(
                  controller: _steps,
                  keyboardType: TextInputType.number,
                  validator: (s) => positiveInt(s, max: 1000000),
                ),
              ),
            ],
            const SizedBox(height: 12),
            const CaptionText(
              'Demo targets are user-entered, not medical recommendations.',
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (_key.currentState!.validate())
            Navigator.pop(context, [
              int.parse(_water.text.trim()),
              int.parse(_cal.text.trim()),
              int.parse(_steps.text.trim()),
            ]);
        },
        child: const Text('Save'),
      ),
    ],
  );
}

class _WaterDialog extends StatefulWidget {
  @override
  State<_WaterDialog> createState() => _WaterDialogState();
}

class _WaterDialogState extends State<_WaterDialog> {
  final controller = TextEditingController();
  final key = GlobalKey<FormState>();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Custom amount'),
    content: Form(
      key: key,
      child: FieldLabel(
        'Water (mL)',
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. 350'),
          validator: (s) => positiveInt(s, max: 10000),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (key.currentState!.validate())
            Navigator.pop(context, int.parse(controller.text.trim()));
        },
        child: const Text('Add'),
      ),
    ],
  );
}

class WaterScreen extends StatelessWidget {
  const WaterScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Header(
        kicker: 'Daily tracker',
        title: 'Hydration',
        subtitle: 'Track your water throughout the day.',
        bell: () => vm.open(AppScreen.reminders),
      ),
      const SizedBox(height: 16),
      Panel(
        gradient: heroGradient,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Eyebrow('Today’s intake', color: ink),
                  const SizedBox(height: 8),
                  Text(
                    liters(vm.waterMl),
                    style: const TextStyle(
                      fontSize: 37,
                      fontWeight: FontWeight.w800,
                      color: ink,
                      height: 1.1,
                    ),
                  ),
                  CaptionText('of a ${liters(vm.waterGoal)} goal'),
                  CaptionText(
                    vm.waterRemaining == 0
                        ? 'Goal reached'
                        : '${comma(vm.waterRemaining)} mL to go',
                  ),
                  LinkButton(
                    'Edit daily goal',
                    () => editGoals(context, vm, waterOnly: true),
                  ),
                ],
              ),
            ),
            GoalRing(vm.waterMl / vm.waterGoal, Icons.water_drop_outlined),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('Quick add'),
            Row(
              children: List.generate(3, (i) {
                final ml = [250, 500, 750][i];
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i == 2 ? 0 : 6),
                    child: ChoicePill(
                      '$ml mL',
                      key: Key('water-$ml'),
                      selected: i == 0,
                      onTap: () => vm.addWater(ml),
                      icon: Icons.add,
                    ),
                  ),
                );
              }),
            ),
            LinkButton('Enter a custom amount', () async {
              final ml = await showDialog<int>(
                context: context,
                builder: (_) => _WaterDialog(),
              );
              if (ml != null) vm.addWater(ml);
            }),
          ],
        ),
      ),
      const SizedBox(height: 16),
      const SectionTitle('Today’s log'),
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        child: Column(
          children: [
            for (var i = 0; i < vm.waterEntries.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: Color(0xFFE4EAF2)),
              ActionRow(
                icon: Icons.water_drop_outlined,
                title: 'Water',
                subtitle: vm.waterEntries[i].time,
                trailing: Text(
                  '${comma(vm.waterEntries[i].ml)} mL',
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

IconData mealIcon(String type) => switch (type) {
  'Breakfast' => Icons.wb_sunny_outlined,
  'Lunch' => Icons.restaurant_outlined,
  'Snack' => Icons.coffee_outlined,
  'Dinner' => Icons.nightlight_outlined,
  _ => Icons.restaurant_outlined,
};
Color mealTint(String type) => switch (type) {
  'Breakfast' => amber,
  'Snack' => const Color(0xFFF0E5FA),
  _ => pale,
};
String mealDetails(MealEntry meal) => [
  '${meal.type} · ${meal.time}',
  '${meal.calories} kcal',
  if (meal.notes.isNotEmpty) meal.notes,
  if (meal.demoPhoto.isNotEmpty)
    'Sample ${meal.demoPhoto} attachment (no actual image)',
].join('\n');

class MealsScreen extends StatelessWidget {
  const MealsScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Header(
        kicker: 'Nutrition',
        title: 'Meal journal',
        subtitle: 'See what you’ve eaten and log your next meal.',
      ),
      const SizedBox(height: 16),
      Panel(
        gradient: heroGradient,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Expanded(child: Eyebrow('Today’s intake', color: ink)),
                CaptionText('Dec 3', color: blueDark),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  comma(vm.calories),
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                CaptionText('/ ${comma(vm.calorieGoal)} kcal'),
              ],
            ),
            const SizedBox(height: 12),
            ProgressLine(vm.calories / vm.calorieGoal),
            const SizedBox(height: 10),
            CaptionText(
              vm.caloriesRemaining == 0
                  ? 'Daily target reached'
                  : '${comma(vm.caloriesRemaining)} kcal remaining in your daily target',
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      const SectionTitle('Today’s meals'),
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          children: [
            for (final meal in vm.meals) ...[
              ActionRow(
                icon: mealIcon(meal.type),
                iconBg: mealTint(meal.type),
                title: meal.name,
                subtitle:
                    '${meal.type} · ${meal.time}${meal.demoPhoto.isEmpty ? '' : ' · Demo photo'}',
                trailing: Text(
                  '${comma(meal.calories)} kcal',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                onTap: () => infoDialog(context, meal.name, mealDetails(meal)),
              ),
              const Divider(height: 1, color: Color(0xFFE4EAF2)),
            ],
            if (!vm.meals.any((m) => m.type == 'Dinner'))
              ActionRow(
                icon: Icons.nightlight_outlined,
                title: 'Dinner',
                subtitle: 'No meal logged',
                trailing: const Text('—'),
                onTap: () => vm.open(AppScreen.logMeal),
              ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      FullButton(
        'Log a meal',
        () => vm.open(AppScreen.logMeal),
        icon: Icons.add,
      ),
      const SizedBox(height: 14),
      Panel(
        color: pale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'About your target',
              style: TextStyle(color: blueDark, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 5),
            const CaptionText(
              'Your demo daily target is editable. Personalized calculations require the backend.',
            ),
            LinkButton('Edit daily goals', () => editGoals(context, vm)),
          ],
        ),
      ),
    ],
  );
}

class LogMealScreen extends StatefulWidget {
  const LogMealScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  State<LogMealScreen> createState() => _LogMealScreenState();
}

class _LogMealScreenState extends State<LogMealScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _cal = TextEditingController(),
      _notes = TextEditingController();
  String type = 'Lunch', photo = '';
  TimeOfDay time = const TimeOfDay(hour: 12, minute: 30);
  @override
  void dispose() {
    _name.dispose();
    _cal.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> pickPhoto() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add a meal photo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CaptionText(
              'Choose a photo source to preview a sample attachment. Camera and library access are not connected.',
            ),
            const SizedBox(height: 10),
            ActionRow(
              icon: Icons.camera_alt_outlined,
              title: 'Camera',
              onTap: () => Navigator.pop(ctx, 'Camera'),
            ),
            ActionRow(
              icon: Icons.photo_library_outlined,
              title: 'Photo library',
              onTap: () => Navigator.pop(ctx, 'Photo library'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
    if (mounted && selected != null) setState(() => photo = selected);
  }

  void save() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final vm = widget.vm;
    vm.addMeal(
      MealEntry(
        name: _name.text.trim(),
        type: type,
        calories: int.parse(_cal.text.trim()),
        time: time.format(context),
        notes: _notes.text.trim(),
        demoPhoto: photo,
      ),
    );
    final ctx = context;
    infoDialog(
      ctx,
      'Meal saved',
      vm.offline
          ? 'Saved in memory for this offline demo. No server upload has occurred.'
          : 'Your demo journal and dashboard are up to date.',
      icon: Icons.check,
      action: 'Done',
    ).then((_) {
      if (mounted) vm.back();
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Header(
        kicker: 'Meal journal',
        title: 'Log a meal',
        subtitle: 'Enter what you ate and when.',
        back: widget.vm.back,
      ),
      const SizedBox(height: 16),
      Panel(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FieldLabel(
                'Meal name',
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Chicken grain bowl',
                  ),
                  validator: (s) => s == null || s.trim().isEmpty
                      ? 'Enter a meal name'
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SelectField(
                      label: 'Meal type',
                      value: type,
                      options: const ['Breakfast', 'Lunch', 'Snack', 'Dinner'],
                      onChanged: (s) => setState(() => type = s),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FieldLabel(
                      'Time',
                      OutlinedButton(
                        onPressed: () async {
                          final t = await showTimePicker(
                            context: context,
                            initialTime: time,
                          );
                          if (mounted && t != null) setState(() => time = t);
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 52),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: Text(
                          time.format(context),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FieldLabel(
                'Calories (kcal)',
                TextFormField(
                  controller: _cal,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'e.g. 650'),
                  validator: (s) => positiveInt(s, allowZero: true),
                ),
              ),
              const SizedBox(height: 12),
              FieldLabel(
                'Notes (optional)',
                TextFormField(
                  controller: _notes,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Add ingredients or a note',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          children: [
            ActionRow(
              icon: Icons.camera_alt_outlined,
              title: photo.isEmpty
                  ? 'Add a photo'
                  : 'Sample attachment: $photo',
              subtitle: 'Optional · camera or photo library (demo)',
              onTap: pickPhoto,
            ),
            if (photo.isNotEmpty)
              Row(
                children: [
                  const IconTile(Icons.image_outlined, size: 50),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: CaptionText('Placeholder preview only'),
                  ),
                  IconButton(
                    tooltip: 'Remove attachment',
                    onPressed: () => setState(() => photo = ''),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        child: ActionRow(
          title: 'Fill with sample meal',
          onTap: () => setState(() {
            _name.text = 'Chicken grain bowl';
            _cal.text = '650';
            _notes.text = 'Chicken, rice and vegetables';
            type = 'Lunch';
            time = const TimeOfDay(hour: 12, minute: 30);
          }),
        ),
      ),
      const SizedBox(height: 14),
      FullButton('Save meal', save),
      const SizedBox(height: 10),
      const CaptionText('Your entry will appear in today’s demo meal journal.'),
    ],
  );
}

class ProgressScreen extends StatefulWidget {
  const ProgressScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  bool month = false;
  TrendMetric metric = TrendMetric.water;
  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final unit = switch (metric) {
      TrendMetric.water => 'L / day',
      TrendMetric.calories => 'kcal / day',
      TrendMetric.heart => 'bpm',
    };
    final labels = switch (metric) {
      TrendMetric.water => 'Average water intake',
      TrendMetric.calories => 'Average calories',
      TrendMetric.heart => 'Average heart rate',
    };
    final target = switch (metric) {
      TrendMetric.water => vm.waterGoal / 1000,
      TrendMetric.calories => vm.calorieGoal.toDouble(),
      TrendMetric.heart => null,
    };
    final live = vm.hasDashboardService;

    final double? avg = live
        ? vm.historyAverage(metric, month)
        : vm.average(metric, month);

    final List<double?> chartValues = live
        ? vm.historySeries(metric, month)
        : vm.series(metric, month);

    final List<String> chartLabels = live
        ? vm.historyLabels(month)
        : month
        ? const ['W1', 'W2', 'W3', 'W4']
        : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    String otherAverage(TrendMetric item) {
      final value = live
          ? vm.historyAverage(item, month)
          : vm.average(item, month);

      if (value == null) return '—';

      return item == TrendMetric.water
          ? '${value.toStringAsFixed(2)} L'
          : '${comma(value.round())} '
                '${item == TrendMetric.calories ? 'kcal' : 'bpm'}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Header(
          kicker: 'Your trends',
          title: 'Progress',
          subtitle: 'See how your habits change over time.',
        ),
        if (live && vm.historyBusy) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
        ],

        if (live && vm.historyError != null) ...[
          const SizedBox(height: 12),

          CaptionText(vm.historyError!, color: Colors.red),

          FullButton('Retry', () => vm.loadHistory(), secondary: true),
        ],
        const SizedBox(height: 16),
        Panel(
          color: pale,
          radius: 26,
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              Expanded(
                child: ChoicePill(
                  'Week',
                  selected: !month,
                  onTap: () => setState(() => month = false),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: ChoicePill(
                  'Month',
                  selected: month,
                  onTap: () => setState(() => month = true),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                live
                    ? (month ? 'Last 28 days' : 'Last 7 days')
                    : (month ? 'Last four sample weeks' : 'Nov 30 – Dec 6'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            CaptionText(month ? '4 weeks' : 'Current week', color: blueDark),
          ],
        ),
        const SizedBox(height: 9),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final m in TrendMetric.values)
              ChoicePill(
                switch (m) {
                  TrendMetric.water => 'Water',
                  TrendMetric.calories => 'Calories',
                  TrendMetric.heart => 'Heart rate',
                },
                selected: metric == m,
                onTap: () => setState(() => metric = m),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Eyebrow(labels),
              const SizedBox(height: 9),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(
                    avg == null
                        ? '—'
                        : metric == TrendMetric.water
                        ? avg.toStringAsFixed(2)
                        : comma(avg.round()),
                    style: const TextStyle(
                      fontSize: 39,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                  CaptionText(unit),
                ],
              ),
              const SizedBox(height: 14),
              BarChart(
                values: chartValues,
                labels: chartLabels,
                target: target,
                unit: metric == TrendMetric.water
                    ? 'L'
                    : metric == TrendMetric.calories
                    ? 'kcal'
                    : 'bpm',
              ),
              if (target != null) ...[
                const SizedBox(height: 12),
                CaptionText(
                  '┄  ${metric == TrendMetric.water ? target.toStringAsFixed(2) : target.toStringAsFixed(0)} ${metric == TrendMetric.water ? 'L' : 'kcal'} daily goal',
                ),
              ],
              const SizedBox(height: 7),
              CaptionText(
                live
                    ? avg == null
                          ? 'No recorded values for this period.'
                          : 'Averages are based on recorded days.'
                    : 'Historical values are sample data.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionTitle(month ? 'Also this period' : 'Also this week'),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          child: Column(
            children: [
              for (final m in TrendMetric.values.where((x) => x != metric))
                ActionRow(
                  icon: m == TrendMetric.water
                      ? Icons.water_drop_outlined
                      : m == TrendMetric.calories
                      ? Icons.restaurant_outlined
                      : Icons.favorite_border,
                  iconBg: m == TrendMetric.water
                      ? pale
                      : m == TrendMetric.calories
                      ? amber
                      : pink,
                  title: m == TrendMetric.water
                      ? 'Water'
                      : m == TrendMetric.calories
                      ? 'Calories'
                      : 'Heart rate',
                  subtitle: 'Daily average',
                  trailing: Text(
                    otherAverage(m),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.values,
    required this.labels,
    required this.unit,
    this.target,
  });

  final List<double?> values;
  final List<String> labels;
  final String unit;
  final double? target;

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        'Chart: ${values.map((value) => value?.toStringAsFixed(1) ?? 'Not recorded').join(', ')} $unit',
    child: SizedBox(
      height: 150,
      width: double.infinity,
      child: CustomPaint(painter: _Bars(values, labels, target, unit)),
    ),
  );
}

class _Bars extends CustomPainter {
  _Bars(this.values, this.labels, this.target, this.unit);

  final List<double?> values;
  final List<String> labels;
  final double? target;
  final String unit;

  void label(
    Canvas canvas,
    String text,
    double x,
    double y, {
    bool centered = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: muted, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(canvas, Offset(centered ? x - painter.width / 2 : x, y));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const left = 40.0;

    final w = size.width - left - 5;
    final h = size.height - 28;

    if (labels.isEmpty || w <= 0 || h <= 0) return;

    final recordedValues = values.whereType<double>();

    final highest = recordedValues.fold<double>(
      0.0,
      (maximum, value) => math.max(maximum, value),
    );

    final maxValue = math.max(highest, target ?? 0.0) * 1.15;

    final scale = math.max(maxValue, 1.0);

    final grid = Paint()
      ..color = const Color(0xFFDDE6F1)
      ..strokeWidth = 1;

    // Chart grid and vertical scale.
    for (var j = 0; j < 3; j++) {
      final y = h * j / 2;

      canvas.drawLine(Offset(left, y), Offset(size.width, y), grid);

      label(
        canvas,
        (scale * (1 - j / 2)).toStringAsFixed(unit == 'L' ? 1 : 0),
        0,
        y - 4,
      );
    }

    final bw = w / labels.length;

    // Draw bars for available records only.
    for (var i = 0; i < labels.length; i++) {
      final x = left + bw * i + bw * .17;

      final value = i < values.length ? values[i] : null;

      if (value != null) {
        final bh = value / scale * h;

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, h - bh, bw * .66, math.max(1.0, bh)),
            const Radius.circular(4),
          ),
          Paint()
            ..color = i == values.length - 1 ? blue : const Color(0xFF94B7F9),
        );
      }

      label(canvas, labels[i], left + bw * (i + .5), h + 7, centered: true);
    }

    // Draw the dashed goal line.
    if (target != null) {
      final y = h - target! / scale * h;

      final paint = Paint()
        ..color = blueDark
        ..strokeWidth = 1;

      for (double x = left; x < size.width; x += 7) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 3, size.width), y),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Bars oldDelegate) => true;
}
