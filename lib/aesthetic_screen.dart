import 'package:flutter/material.dart';
import 'database.dart';
import 'models.dart';
import 'theme.dart';
class AestheticPickerScreen extends StatefulWidget {
const AestheticPickerScreen({
super.key,
required this.user,
required this.onSaved,
required this.onLogout,
required this.isDarkMode,
required this.onThemeChanged,
this.onCancel,
});
final User user;
final void Function(String) onSaved;
final VoidCallback onLogout;
final bool isDarkMode;
final ValueChanged<bool> onThemeChanged;
final VoidCallback? onCancel;
@override
State<AestheticPickerScreen> createState() => _AestheticPickerScreenState();
}
class _AestheticPickerScreenState extends State<AestheticPickerScreen> {
late String? _selected = widget.user.aesthetic;
bool _saving = false;
Future<void> _save() async {
setState(() => _saving = true);
await db.setAesthetic(widget.user.id, _selected!);
widget.onSaved(_selected!);
}
@override
Widget build(BuildContext context) {
final picked = aestheticById(_selected);
final accent = picked == null ? AppColors.brand : Color(picked.color);
// The whole screen takes the colour of the card you tap.
return AnimatedTheme(
data: appTheme(accent, isDark: widget.isDarkMode),
child: Scaffold(
extendBody: true,
body: GlowBackground(
color: accent,
child: SafeArea(
bottom: false,
child: Center(
child: ConstrainedBox(
constraints: const BoxConstraints(maxWidth: 1000),
child: CustomScrollView(
slivers: [
SliverToBoxAdapter(child: _topBar()),
SliverToBoxAdapter(child: _heading(accent)),
SliverPadding(
padding: const EdgeInsets.fromLTRB(20, 4, 20, 130),
sliver: SliverGrid(
gridDelegate:
const SliverGridDelegateWithMaxCrossAxisExtent(
maxCrossAxisExtent: 240,
mainAxisSpacing: 14,
crossAxisSpacing: 14,
childAspectRatio: 0.8,
),
delegate: SliverChildBuilderDelegate(
(context, i) => _AestheticCard(
number: i + 1,
a: aesthetics[i],
selected: aesthetics[i].id == _selected,
onTap: () =>
setState(() => _selected = aesthetics[i].id),
),
childCount: aesthetics.length,
),
),
),
],
),
),
),
),
),
bottomNavigationBar: _saveBar(picked),
),
);
}
Widget _topBar() {
return Padding(
padding: const EdgeInsets.fromLTRB(8, 4, 12, 0),
child: Row(
children: [
if (widget.onCancel != null)
IconButton(
tooltip: 'Back to my wardrobe',
onPressed: widget.onCancel,
icon: const Icon(Icons.arrow_back_rounded),
),
const Spacer(),
IconButton(
  tooltip: widget.isDarkMode ? 'Use light theme' : 'Use dark theme',
  onPressed: () => widget.onThemeChanged(!widget.isDarkMode),
  icon: Icon(
    widget.isDarkMode
        ? Icons.light_mode_outlined
        : Icons.dark_mode_outlined,
  ),
  style: IconButton.styleFrom(
    backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: .9),
    foregroundColor: Theme.of(context).colorScheme.onSurface,
    side: BorderSide(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .16),
    ),
  ),
),
const SizedBox(width: 8),
TextButton.icon(
onPressed: widget.onLogout,
icon: const Icon(Icons.logout_rounded, size: 18),
label: const Text('Log out'),
 style: TextButton.styleFrom(
   foregroundColor: Theme.of(context).colorScheme.onSurface,
   backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: .8),
 ),
),
],
),
);
}
Widget _heading(Color accent) {
return Padding(
padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Eyebrow('Hey ${displayName(widget.user.email)}'),
const SizedBox(height: 10),
Text.rich(
TextSpan(
children: [
const TextSpan(text: "What's your "),
TextSpan(
text: 'vibe?',
style: TextStyle(
fontStyle: FontStyle.italic,
color: readable(accent),
),
),
],
),
 style: serif(44, color: Theme.of(context).colorScheme.onSurface),
),
const SizedBox(height: 10),
Text(
'Pick the aesthetic that feels most like you. '
'You can change it any time.',
style: TextStyle(
  fontSize: 15,
  height: 1.45,
  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .65),
),
),
],
),
);
}
/// "Save my aesthetic" button, floating over a dark fade at the bottom.
Widget _saveBar(Aesthetic? picked) {
return DecoratedBox(
decoration: BoxDecoration(
gradient: LinearGradient(
begin: Alignment.topCenter,
end: Alignment.bottomCenter,
stops: const [0, 0.45, 1],
colors: [
 Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0),
 Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.9),
 Theme.of(context).scaffoldBackgroundColor,
],
),
),
child: SafeArea(
top: false,
child: Padding(
padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
child: Center(
heightFactor: 1,
child: ConstrainedBox(
constraints: const BoxConstraints(maxWidth: 480),
child: SizedBox(
width: double.infinity,
child: FilledButton.icon(
onPressed: picked == null || _saving ? null : _save,
icon: const Icon(Icons.check_rounded),
label: Text(
picked == null ? 'Pick an aesthetic' : 'Save my aesthetic',
),
),
),
),
),
),
),
);
}
}
class _AestheticCard extends StatelessWidget {
const _AestheticCard({
required this.number,
required this.a,
required this.selected,
required this.onTap,
});
final int number;
final Aesthetic a;
final bool selected;
final VoidCallback onTap;
@override
Widget build(BuildContext context) {
final c = Color(a.color);
final isDark = Theme.of(context).brightness == Brightness.dark;
final textColor = isDark ? Colors.white : const Color(0xFF17131C);
final mutedTextColor = isDark ? Colors.white70 : const Color(0xFF514A58);
final radius = BorderRadius.circular(24);
return AnimatedScale(
scale: selected ? 1.03 : 1.0,
duration: const Duration(milliseconds: 220),
curve: Curves.easeOutBack,
child: AnimatedContainer(
duration: const Duration(milliseconds: 220),
decoration: BoxDecoration(
borderRadius: radius,
gradient: LinearGradient(
begin: Alignment.topRight,
end: Alignment.bottomLeft,
stops: const [0, 0.8],
colors: [
 c.withValues(alpha: selected ? (isDark ? .85 : .55) : (isDark ? .5 : .28)),
 isDark ? const Color(0xFF16161B) : Colors.white,
],
),
border: Border.all(
 color: selected ? c : (isDark ? Colors.white.withValues(alpha: .08) : Colors.black.withValues(alpha: .12)),
width: selected ? 2 : 1,
),
boxShadow: [
if (selected)
BoxShadow(
color: c.withValues(alpha: 0.45),
blurRadius: 30,
spreadRadius: -6,
offset: const Offset(0, 12),
),
],
),
child: Material(
type: MaterialType.transparency,
child: InkWell(
borderRadius: radius,
onTap: onTap,
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Container(
width: 40,
height: 40,
decoration: BoxDecoration(
shape: BoxShape.circle,
 color: isDark ? Colors.black.withValues(alpha: .25) : c.withValues(alpha: .18),
border: Border.all(
 color: isDark ? Colors.white.withValues(alpha: .15) : Colors.black.withValues(alpha: .12),
),
),
child: Icon(
aestheticIcon(a.id),
size: 20,
   color: textColor,
),
),
  const Spacer(),
  AnimatedSwitcher(
    duration: const Duration(milliseconds: 200),
    child: selected
        ? Icon(
      Icons.check_circle_rounded,
      key: ValueKey('on'),
       color: textColor,
      size: 26,
    )
        : Text(
      number.toString().padLeft(2, '0'),
      key: const ValueKey('off'),
      style: serif(
        18,
        weight: FontWeight.w400,
        style: FontStyle.italic,
         color: mutedTextColor.withValues(alpha: .65),
      ),
    ),
  ),
],
),
  const Spacer(),
   Text(a.name, style: serif(22, color: textColor)),
  const SizedBox(height: 6),
  Text(
    a.vibe,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
     style: TextStyle(
      fontSize: 12.5,
      height: 1.35,
       color: mutedTextColor,
    ),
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

