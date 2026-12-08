import 'package:flutter/material.dart';
import '../model/wellness_view_model.dart';

const ink = Color(0xFF112640);
const muted = Color(0xFF56677C);
const blue = Color(0xFF164BE3);
const blueDark = Color(0xFF254C95);
const pale = Color(0xFFE5EEFC);
const whiteCard = Color(0xF5FFFFFF);
const pink = Color(0xFFF6E4ED);
const amber = Color(0xFFFFF1D6);
const green = Color(0xFFE0F1E7);
const background = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFF5F9FD), Color(0xFFE2E9FA)],
);
const cycleBackground = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFF6F6FC), Color(0xFFF0E3F7)],
);
const heroGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFD5E7FA), Color(0xFFC3D0F3)],
);
const cycleGradient = LinearGradient(
  colors: [Color(0xFFFBE5EE), Color(0xFFE5DDF7)],
);
String liters(int ml) => '${(ml / 1000).toStringAsFixed(2)} L';
String comma(int n) => n.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
  (m) => '${m[1]},',
);
String shortDate(DateTime d) =>
    '${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month - 1]} ${d.day}';
String displayDate(DateTime? d) => d == null
    ? 'Not specified'
    : '${d.day} ${const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][d.month - 1]} ${d.year}';
String decimal(double? v) => v == null
    ? '—'
    : v == v.roundToDouble()
    ? v.toStringAsFixed(0)
    : v.toStringAsFixed(1);
String? positiveInt(String? input, {int max = 100000, bool allowZero = false}) {
  final v = int.tryParse(input?.trim() ?? '');
  if (v == null || v < (allowZero ? 0 : 1) || v > max)
    return 'Enter ${allowZero ? 0 : 1}–$max';
  return null;
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
}

ThemeData bluewellTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: blue,
    brightness: Brightness.light,
    primary: blue,
    surface: const Color(0xFFF7FAFE),
  ),
  scaffoldBackgroundColor: Colors.transparent,
  fontFamily: 'Roboto',
  textTheme: const TextTheme(
    bodyMedium: TextStyle(color: ink, fontSize: 14),
    bodySmall: TextStyle(color: muted, fontSize: 12),
    titleLarge: TextStyle(
      color: ink,
      fontSize: 23,
      fontWeight: FontWeight.w800,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFFF1F5FA),
    hintStyle: const TextStyle(color: muted, fontSize: 13),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: blue, width: 1.5),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: blue,
      foregroundColor: Colors.white,
      minimumSize: const Size(48, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
    ),
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: ink,
    contentTextStyle: TextStyle(color: Colors.white),
  ),
);

class CaptionText extends StatelessWidget {
  const CaptionText(
    this.text, {
    super.key,
    this.color = muted,
    this.size = 12,
    this.align,
  });
  final String text;
  final Color color;
  final double size;
  final TextAlign? align;
  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    style: TextStyle(color: color, fontSize: size, height: 1.35),
  );
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color = blueDark});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(
      color: color,
      fontSize: 10,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.7,
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: ink,
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.gradient,
    this.color = whiteCard,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
  });
  final Widget child;
  final Gradient? gradient;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double radius;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: gradient == null ? color : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withValues(alpha: .5)),
    ),
    child: child,
  );
}

class Header extends StatelessWidget {
  const Header({
    super.key,
    required this.kicker,
    required this.title,
    required this.subtitle,
    this.back,
    this.bell,
  });
  final String kicker, title, subtitle;
  final VoidCallback? back, bell;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (back != null) ...[
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: IconButton.filledTonal(
            tooltip: 'Back',
            onPressed: back,
            icon: const Icon(Icons.arrow_back, color: blueDark),
            style: IconButton.styleFrom(backgroundColor: whiteCard),
          ),
        ),
        const SizedBox(width: 10),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Eyebrow(kicker),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                color: ink,
                fontWeight: FontWeight.w800,
                fontSize: 30,
                height: 1.08,
                letterSpacing: -.8,
              ),
            ),
            const SizedBox(height: 6),
            CaptionText(subtitle, size: 13),
          ],
        ),
      ),
      if (bell != null) ...[
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: IconButton.filledTonal(
            tooltip: 'Reminders',
            onPressed: bell,
            icon: const Icon(Icons.notifications_none_rounded, color: blue),
            style: IconButton.styleFrom(backgroundColor: whiteCard),
          ),
        ),
      ],
    ],
  );
}

class IconTile extends StatelessWidget {
  const IconTile(
    this.icon, {
    super.key,
    this.color = blue,
    this.bg = pale,
    this.size = 42,
  });
  final IconData icon;
  final Color color, bg;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: color, size: size * .52),
  );
}

class ActionRow extends StatelessWidget {
  const ActionRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.onTap,
    this.trailing,
    this.iconColor = blue,
    this.iconBg = pale,
  });
  final String title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color iconColor, iconBg;
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            if (icon != null) ...[
              IconTile(icon!, color: iconColor, bg: iconBg),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  if (subtitle != null) CaptionText(subtitle!),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ] else if (onTap != null)
              const Icon(Icons.chevron_right, color: blueDark),
          ],
        ),
      ),
    ),
  );
}

class FullButton extends StatelessWidget {
  const FullButton(
    this.label,
    this.onPressed, {
    super.key,
    this.icon,
    this.secondary = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool secondary;
  @override
  Widget build(BuildContext context) {
    final content = icon == null
        ? Text(label, textAlign: TextAlign.center)
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19),
              const SizedBox(width: 8),
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: secondary
            ? FilledButton.styleFrom(
                backgroundColor: whiteCard,
                foregroundColor: blueDark,
              )
            : null,
        child: content,
      ),
    );
  }
}

class LinkButton extends StatelessWidget {
  const LinkButton(this.label, this.onTap, {super.key});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: blueDark,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
    ),
    child: Text(
      label,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
    ),
  );
}

class ChoicePill extends StatelessWidget {
  const ChoicePill(
    this.text, {
    super.key,
    required this.selected,
    required this.onTap,
    this.icon,
  });
  final String text;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? blue : pale,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: selected ? Colors.white : blue),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : blueDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ProgressLine extends StatelessWidget {
  const ProgressLine(this.value, {super.key});
  final double value;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: LinearProgressIndicator(
      value: value.clamp(0.0, 1.0).toDouble(),
      minHeight: 7,
      backgroundColor: const Color(0xFF7692BF),
      valueColor: const AlwaysStoppedAnimation(Color(0xFF9CDFF4)),
    ),
  );
}

class GoalRing extends StatelessWidget {
  const GoalRing(this.value, this.icon, {super.key});
  final double value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 90,
    height: 90,
    child: Stack(
      alignment: Alignment.center,
      children: [
        SizedBox.expand(
          child: CircularProgressIndicator(
            value: value.clamp(0.0, 1.0).toDouble(),
            strokeWidth: 7,
            backgroundColor: const Color(0xFFCDE3FA),
            valueColor: const AlwaysStoppedAnimation(Color(0xFFA5DFF5)),
          ),
        ),
        Icon(icon, size: 36, color: blueDark),
      ],
    ),
  );
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, this.child, {super.key});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: ink,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
      const SizedBox(height: 6),
      child,
    ],
  );
}

class SelectField extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final String label, value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => FieldLabel(
    label,
    DropdownButtonFormField<String>(
      key: ValueKey('$label:$value'),
      initialValue: options.contains(value) ? value : options.first,
      isExpanded: true,
      decoration: const InputDecoration(),
      items: options
          .map(
            (s) => DropdownMenuItem(
              value: s,
              child: Text(
                s,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              ),
            ),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    ),
  );
}

// Use the platform dialog route; unlike screen navigation, this does not change the selected tab.
Future<void> infoDialog(
  BuildContext context,
  String title,
  String message, {
  IconData icon = Icons.info_outline,
  String action = 'Dismiss',
}) => showDialog<void>(
  context: context,
  builder: (ctx) => AlertDialog(
    backgroundColor: const Color(0xFFF4F8FC),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    icon: Icon(icon, color: blueDark),
    title: Text(
      title,
      style: const TextStyle(color: ink, fontWeight: FontWeight.w800),
    ),
    content: CaptionText(message, size: 14),
    actions: [FullButton(action, () => Navigator.pop(ctx), secondary: true)],
  ),
);

class BluewellNav extends StatelessWidget {
  const BluewellNav(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  Widget build(BuildContext context) {
    const icons = [
      Icons.home_outlined,
      Icons.water_drop_outlined,
      Icons.restaurant_outlined,
      Icons.show_chart_rounded,
      Icons.person_outline,
    ];
    const labels = ['Today', 'Water', 'Meals', 'Progress', 'Profile'];
    return Material(
      color: const Color(0xEAF8FBFF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: const BorderSide(color: Colors.white),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
        child: Row(
          children: List.generate(5, (i) {
            final selected = vm.currentTab == mainTabs[i];
            return Expanded(
              child: Semantics(
                selected: selected,
                button: true,
                label: labels[i],
                child: InkWell(
                  key: Key('tab-${mainTabs[i].name}'),
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => vm.selectTab(mainTabs[i]),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 44,
                          height: 30,
                          decoration: BoxDecoration(
                            color: selected ? pale : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            icons[i],
                            size: 23,
                            color: selected ? blue : muted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected ? blue : muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
