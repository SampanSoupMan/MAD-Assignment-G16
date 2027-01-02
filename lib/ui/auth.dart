import 'package:flutter/material.dart';
import '../model/wellness_view_model.dart';
import 'design.dart';
import '../data/api.dart';

class BrandHero extends StatelessWidget {
  const BrandHero({super.key, required this.tagline, this.big = false});
  final String tagline;
  final bool big;
  @override
  Widget build(BuildContext context) => Panel(
    gradient: heroGradient,
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            IconTile(Icons.monitor_heart_outlined, size: 32),
            SizedBox(width: 8),
            Text(
              'Bluewell',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
          ],
        ),
        if (big) ...[
          const SizedBox(height: 18),
          const Text(
            'Small habits.\nBetter days.',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 28,
              height: 1.1,
              color: ink,
            ),
          ),
        ],
        const SizedBox(height: 12),
        CaptionText(tagline, size: 13),
      ],
    ),
  );
}

class AccountSteps extends StatelessWidget {
  const AccountSteps(this.step, {super.key});
  final int step;
  @override
  Widget build(BuildContext context) => Row(
    children: List.generate(
      2,
      (i) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(right: i == 0 ? 12 : 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: step == i + 1 ? blue : const Color(0xFFC4D6F5),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                i == 0 ? '01 Account' : '02 Personal details',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: step == i + 1 ? FontWeight.w700 : FontWeight.w400,
                  color: step == i + 1 ? blueDark : muted,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class AccountScreen extends StatefulWidget {
  const AccountScreen(this.vm, {super.key, required this.register});
  final WellnessViewModel vm;
  final bool register;
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _email = TextEditingController(),
      _pass = TextEditingController();
  bool _hide = true;
  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  bool _busy = false;

  Future<void> submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    _busy = true;
    final messenger = ScaffoldMessenger.of(context);
    final email = _email.text.trim();
    try {
      if (widget.register) {
        await Api.register(_name.text.trim(), email, _pass.text);
        widget.vm.startRegistration(_name.text);
      } else {
        final name = await Api.login(email, _pass.text);
        widget.vm.demoSignIn();
        widget.vm.updateProfile(
          HealthProfile(name: name, birthDate: widget.vm.profile.birthDate),
        );
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrandHero(
          tagline: widget.register
              ? 'Build habits at your pace.'
              : 'Track water, meals and movement.',
          big: !widget.register,
        ),
        const SizedBox(height: 22),
        if (widget.register) ...[
          const AccountSteps(1),
          const SizedBox(height: 20),
        ],
        Text(
          widget.register ? 'Create your account' : 'Log in',
          style: const TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.w800,
            color: ink,
            letterSpacing: -.5,
          ),
        ),
        const SizedBox(height: 5),
        CaptionText(
          widget.register
              ? 'Enter your name, email, and password to get started.'
              : 'Welcome back. Pick up where you left off.',
        ),
        const SizedBox(height: 20),
        if (widget.register) ...[
          FieldLabel(
            'Full name',
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(hintText: 'e.g. Alex Morgan'),
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a name' : null,
            ),
          ),
          const SizedBox(height: 15),
        ],
        FieldLabel(
          'Email address',
          TextFormField(
            key: const Key('login-email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: const InputDecoration(hintText: 'you@example.com'),
            validator: (v) =>
                RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v?.trim() ?? '')
                ? null
                : 'Enter a valid email address',
          ),
        ),
        const SizedBox(height: 15),
        FieldLabel(
          'Password',
          TextFormField(
            key: const Key('login-password'),
            controller: _pass,
            obscureText: _hide,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              hintText: widget.register
                  ? 'Create a password'
                  : 'Enter your password',
              suffixIcon: IconButton(
                tooltip: _hide ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _hide = !_hide),
                icon: Icon(
                  _hide
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: muted,
                ),
              ),
            ),
            validator: (v) =>
                (v ?? '').length < 8 ? 'Use at least 8 characters' : null,
          ),
        ),
        if (widget.register) ...[
          const SizedBox(height: 8),
          const CaptionText('Use at least 8 characters.'),
        ] else
          Align(
            alignment: Alignment.centerRight,
            child: LinkButton(
              'Forgot password?',
              () => infoDialog(
                context,
                'Reset your password',
                'Demo only. No reset email is sent.',
                icon: Icons.notifications_none,
              ),
            ),
          ),
        const SizedBox(height: 16),
        FullButton(
          widget.register ? 'Continue' : 'Log in',
          submit,
          key: const Key('login-submit'),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CaptionText(
              widget.register ? 'Already have an account?' : 'New to Bluewell?',
            ),
            LinkButton(
              widget.register ? 'Log in' : 'Sign up',
              () => widget.vm.go(
                widget.register ? AppScreen.login : AppScreen.register,
              ),
            ),
          ],
        ),
        if (widget.register)
          const Panel(
            child: CaptionText(
              'Next, you can add optional details to personalize your wellness goals.',
            ),
          ),
        const SizedBox(height: 14),
        const CaptionText(
          'Front-end demo: use fictional details only. No account is created and no credentials are sent.',
          align: TextAlign.center,
        ),
      ],
    ),
  );
}

class PersonalFields extends StatefulWidget {
  const PersonalFields({
    super.key,
    required this.initial,
    required this.onSave,
    required this.button,
    this.edit = false,
  });
  final HealthProfile initial;
  final ValueChanged<HealthProfile> onSave;
  final String button;
  final bool edit;
  @override
  State<PersonalFields> createState() => _PersonalFieldsState();
}

class _PersonalFieldsState extends State<PersonalFields> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _name, _height, _weight, _notes;
  DateTime? _birth;
  late String _gender, _activity, _goal;
  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _name = TextEditingController(text: p.name);
    _height = TextEditingController(
      text: p.height == null ? '' : decimal(p.height),
    );
    _weight = TextEditingController(
      text: p.weight == null ? '' : decimal(p.weight),
    );
    _notes = TextEditingController(text: p.notes);
    _birth = p.birthDate;
    _gender = p.gender;
    _activity = p.activity;
    _goal = p.goal;
  }

  @override
  void dispose() {
    for (final c in [_name, _height, _weight, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _measure(String? s) {
    if (s == null || s.trim().isEmpty) return null;
    final v = double.tryParse(s);
    return v == null || !v.isFinite || v <= 0 || v > 1000
        ? 'Enter a valid number'
        : null;
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _birth ?? DateTime(2004, 6, 18),
      firstDate: DateTime(1900),
      lastDate: demoDate,
    );
    if (mounted && d != null) setState(() => _birth = d);
  }

  void _save() {
    if (!_key.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.onSave(
      HealthProfile(
        name: _name.text.trim(),
        birthDate: _birth,
        height: double.tryParse(_height.text),
        weight: double.tryParse(_weight.text),
        gender: _gender,
        activity: _activity,
        goal: _goal,
        notes: _notes.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final age = HealthProfile(birthDate: _birth).age;
    return Form(
      key: _key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldLabel(
            'Full name',
            TextFormField(
              controller: _name,
              readOnly: !widget.edit,
              decoration: const InputDecoration(hintText: 'From your account'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a name' : null,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FieldLabel(
                  'Date of birth',
                  OutlinedButton(
                    onPressed: _pickDate,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 51),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: Text(
                      _birth == null
                          ? 'DD / MM / YYYY'
                          : '${_birth!.day}/${_birth!.month}/${_birth!.year}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FieldLabel(
                  'Age',
                  Panel(
                    radius: 12,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 10,
                    ),
                    child: CaptionText(
                      age == null ? 'Auto-calculated' : '$age years',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FieldLabel(
                  'Height (cm)',
                  TextFormField(
                    controller: _height,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(hintText: 'e.g. 172'),
                    validator: _measure,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FieldLabel(
                  'Weight (kg)',
                  TextFormField(
                    controller: _weight,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(hintText: 'e.g. 68'),
                    validator: _measure,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SelectField(
            label: 'Gender',
            value: _gender,
            options: genderOptions,
            onChanged: (s) => setState(() => _gender = s),
          ),
          const SizedBox(height: 12),
          SelectField(
            label: 'Activity level',
            value: _activity,
            options: activityOptions,
            onChanged: (s) => setState(() => _activity = s),
          ),
          const SizedBox(height: 12),
          SelectField(
            label: 'Wellness goal',
            value: _goal,
            options: wellnessOptions,
            onChanged: (s) => setState(() => _goal = s),
          ),
          const SizedBox(height: 12),
          FieldLabel(
            'Health notes (optional)',
            TextFormField(
              controller: _notes,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Anything you’d like to keep track of',
              ),
            ),
          ),
          const SizedBox(height: 16),
          FullButton(widget.button, _save),
        ],
      ),
    );
  }
}

class PersonalScreen extends StatelessWidget {
  const PersonalScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  Widget build(BuildContext context) {
    final name = vm.registrationName.isEmpty
        ? 'Alex Morgan'
        : vm.registrationName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BrandHero(tagline: 'Make it yours.'),
        const SizedBox(height: 16),
        const AccountSteps(2),
        const SizedBox(height: 16),
        Header(
          kicker: 'Your account',
          title: 'Personal details',
          subtitle:
              'Add what you’re comfortable sharing. You can update it later in your profile.',
          back: vm.back,
        ),
        const SizedBox(height: 16),
        PersonalFields(
          initial: HealthProfile(
            name: name,
            height: null,
            weight: null,
            activity: 'Not specified',
            goal: 'Not specified',
          ),
          onSave: vm.finishRegistration,
          button: 'Finish setup',
        ),
        LinkButton(
          'Skip for now',
          () => vm.finishRegistration(
            HealthProfile(
              name: name,
              height: null,
              weight: null,
              activity: 'Not specified',
              goal: 'Not specified',
            ),
          ),
        ),
      ],
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen(this.vm, {super.key});
  final WellnessViewModel vm;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconTile(Icons.monitor_heart_outlined, size: 30),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Bluewell',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          CaptionText('Demo signed in', color: Color(0xFF24784F)),
        ],
      ),
      const SizedBox(height: 24),
      Panel(
        gradient: heroGradient,
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Align(
              alignment: Alignment.centerRight,
              child: GoalRing(.7, Icons.monitor_heart_outlined),
            ),
            const SizedBox(height: 22),
            const Eyebrow('Your wellness space'),
            const SizedBox(height: 12),
            Text(
              'Welcome back,\n${vm.firstName}.',
              style: const TextStyle(
                color: ink,
                fontSize: 39,
                height: 1.1,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.2,
              ),
            ),
            const SizedBox(height: 12),
            const CaptionText(
              'Your water, meals, and movement are all in one place.',
              size: 15,
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Panel(
        child: ActionRow(
          title: 'Your profile',
          subtitle: 'Manage your details and choose what to track.',
          icon: Icons.person_outline,
          onTap: () => vm.selectTab(AppScreen.profile),
        ),
      ),
      const SizedBox(height: 28),
      FullButton(
        'Continue to Today',
        () => vm.selectTab(AppScreen.today),
        key: const Key('continue-today'),
        icon: Icons.chevron_right,
      ),
    ],
  );
}
