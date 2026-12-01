import 'package:flutter/material.dart';

/// Colors taken from the TIME Co-working sign-in design.
class AuthColors {
  static const dark = Color(0xFF16473A);
  static const mid = Color(0xFF065F46);
  static const light = Color(0xFF0F9084);
  static const teal = Color(0xFF0D9488);
  static const btnStart = Color(0xFF0F9488);
  static const btnEnd = Color(0xFF0B7A55);
  static const yellow = Color(0xFFFBBF24);
  static const textDark = Color(0xFF0F172A);
  static const textGrey = Color(0xFF64748B);
  static const hint = Color(0xFF94A3B8);
  static const fieldFill = Color(0xFFEEF2F7);
  static const border = Color(0xFFDDE3EC);
  static const error = Color(0xFFDC2626);
}

String authGreeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'GOOD MORNING';
  if (h < 17) return 'GOOD AFTERNOON';
  return 'GOOD EVENING';
}

String _dateLine() {
  const days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final n = DateTime.now();
  final hh = n.hour.toString().padLeft(2, '0');
  final mm = n.minute.toString().padLeft(2, '0');
  return '${days[n.weekday - 1]}, ${n.day} ${months[n.month - 1]} ${n.year} · $hh:$mm';
}

/// Full-screen split layout: green brand panel (left) + form (right).
class AuthShell extends StatelessWidget {
  final Widget form;
  const AuthShell({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, c) {
          final isDesktop = c.maxWidth >= 850;
          final formSide = Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isDesktop) ...[
                      const _LogoRow(dark: true),
                      const SizedBox(height: 24),
                    ],
                    form,
                  ],
                ),
              ),
            ),
          );

          if (!isDesktop) return formSide;

          final panelWidth = (c.maxWidth * 0.32).clamp(360.0, 520.0);
          return Row(
            children: [
              SizedBox(
                width: panelWidth,
                height: c.maxHeight,
                child: AuthBrandPanel(height: c.maxHeight),
              ),
              Expanded(child: formSide),
            ],
          );
        },
      ),
    );
  }
}

class _LogoRow extends StatelessWidget {
  final bool dark;
  const _LogoRow({required this.dark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            color: AuthColors.yellow,
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: AuthColors.yellow.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.apartment_rounded,
            color: AuthColors.textDark,
            size: 26,
          ),
        ),
        const SizedBox(width: 14),
        Flexible(
          child: Text(
            'Hostel Management',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: dark ? AuthColors.textDark : Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class AuthBrandPanel extends StatelessWidget {
  final double height;
  const AuthBrandPanel({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    final compact = height < 700;
    return ClipRect(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AuthColors.dark, AuthColors.mid, AuthColors.light],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -110,
              right: -90,
              child: _circle(280, Colors.white.withValues(alpha: 0.05)),
            ),
            Positioned(
              bottom: -110,
              left: -90,
              child: _circle(240, Colors.white.withValues(alpha: 0.06)),
            ),
            SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: height),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(40, compact ? 28 : 40, 40, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const _LogoRow(dark: false),
                      SizedBox(height: compact ? 26 : 40),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              height: 8,
                              width: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF4ADE80),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _dateLine(),
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: compact ? 20 : 30),
                      const Text(
                        'Your hostel,\nbeautifully organised.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Rooms, residents, payments and reports — all in one place.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: compact ? 22 : 32),
                      const _FeatureCard('Smart room & bed allocation'),
                      const _FeatureCard('Student records and fee payments'),
                      const _FeatureCard('Live dashboard and reports'),
                      const _FeatureCard('Role-based access for every user'),
                      SizedBox(height: compact ? 8 : 20),
                      Text(
                        '© ${DateTime.now().year} Hostel Management System. All rights reserved.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size, Color color) => Container(
    height: size,
    width: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _FeatureCard extends StatelessWidget {
  final String text;
  const _FeatureCard(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            height: 26,
            width: 26,
            decoration: const BoxDecoration(
              color: AuthColors.yellow,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AuthColors.textDark,
              size: 15,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  const AuthHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            color: AuthColors.teal,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(
            color: AuthColors.textDark,
            fontSize: 30,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            color: AuthColors.textGrey,
            fontSize: 14.5,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class AuthLabel extends StatelessWidget {
  final String text;
  const AuthLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: AuthColors.textDark,
      fontSize: 13.5,
      fontWeight: FontWeight.w700,
    ),
  );
}

const authFieldTextStyle = TextStyle(
  fontSize: 14.5,
  color: AuthColors.textDark,
);

InputDecoration authInputDecoration(
  String hint,
  IconData icon, {
  Widget? suffix,
}) {
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: c, width: w),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AuthColors.hint, fontSize: 14),
    prefixIcon: Icon(icon, color: AuthColors.hint, size: 20),
    suffixIcon: suffix,
    filled: true,
    fillColor: AuthColors.fieldFill,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    border: border(AuthColors.border),
    enabledBorder: border(AuthColors.border),
    focusedBorder: border(AuthColors.teal, 1.8),
    errorBorder: border(AuthColors.error),
    focusedErrorBorder: border(AuthColors.error, 1.8),
  );
}

/// "Show" / "Hide" text button used inside password fields.
class ShowHideButton extends StatelessWidget {
  final bool obscured;
  final VoidCallback onTap;
  const ShowHideButton({
    super.key,
    required this.obscured,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Center(
        widthFactor: 1,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Text(
            obscured ? 'Show' : 'Hide',
            style: const TextStyle(
              color: AuthColors.teal,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class AuthButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;
  const AuthButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: enabled || loading ? 1 : 0.6,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AuthColors.btnStart, AuthColors.btnEnd],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AuthColors.btnStart.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: enabled ? onPressed : null,
            child: Center(
              child: loading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.2,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthFooter extends StatelessWidget {
  const AuthFooter({super.key});

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Icon(Icons.lock, size: 13, color: AuthColors.hint),
      SizedBox(width: 7),
      Flexible(
        child: Text(
          'Your connection is protected and secure.',
          style: TextStyle(color: AuthColors.hint, fontSize: 12.5),
        ),
      ),
    ],
  );
}
