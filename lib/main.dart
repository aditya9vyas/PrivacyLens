import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'detect.dart';

@JS()
external JSPromise<JSString> chooseImage(bool sample);
@JS()
external JSPromise<JSString> scanImage();
@JS()
external void saveImage(String json);
@JS()
external void clearImage();

const violet = Color(0xff6243db),
    ink = Color(0xff191832),
    muted = Color(0xff63657b);
@JS()
external bool prefersDark();
@JS()
external void rememberTheme(bool dark);
final mode = ValueNotifier<bool>(prefersDark());
void main() => runApp(
  ValueListenableBuilder<bool>(
    valueListenable: mode,
    builder: (_, dark, child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PrivacyLens',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: violet,
          brightness: dark ? Brightness.dark : Brightness.light,
        ),
        scaffoldBackgroundColor: dark
            ? const Color(0xff11111c)
            : const Color(0xfff7f7fc),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: violet,
            minimumSize: const Size(0, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const Lens(),
    ),
  ),
);

class Lens extends StatefulWidget {
  const Lens({super.key});
  @override
  State<Lens> createState() => _LensState();
}

class _LensState extends State<Lens> {
  bool get dark => Theme.of(context).brightness == Brightness.dark;
  Color get surface => dark ? const Color(0xff1e1e30) : Colors.white;
  Color get green => dark ? const Color(0xff73e3be) : const Color(0xff11816b);
  ui.Image? photo;
  bool busy = false;
  String message = '';
  final masks = <Mask>[];
  Offset? start;
  Rect? draft;
  Future<void> open(bool sample) async {
    setState(() {
      busy = true;
      message = '';
    });
    try {
      final data = (await chooseImage(sample).toDart).toDart;
      if (data.isEmpty) return;
      final img = await decodeImageFromList(base64Decode(data));
      setState(() => photo = img);
      final lines = jsonDecode((await scanImage().toDart).toDart);
      masks.addAll(detect(lines));
    } catch (e) {
      message = photo == null
          ? 'Choose a valid PNG, JPEG or WebP under 24 megapixels.'
          : 'Scan failed. Drag over sensitive areas to cover them manually.';
    } finally {
      setState(() => busy = false);
    }
  }

  Widget title(String s, double size) => Text(
    s,
    textAlign: TextAlign.center,
    style: TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w800,
      letterSpacing: -size * .035,
      color: dark ? Colors.white : ink,
    ),
  );
  Widget note(String s) => Text(
    s,
    textAlign: TextAlign.center,
    style: TextStyle(
      color: dark ? const Color(0xffc2c1da) : muted,
      fontSize: 15,
      height: 1.5,
    ),
  );
  Widget panel(Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(
        color: dark ? const Color(0xff39394f) : const Color(0xffe3e2f0),
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x096141ac),
          blurRadius: 32,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: child,
  );
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 720;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: surface,
              height: 74,
              padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 16),
              child: Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                  const SizedBox(width: 8),
                  title('PrivacyLens', 22),
                  const Spacer(),
                  Icon(Icons.lock_outline, size: 16, color: green),
                  const SizedBox(width: 6),
                  if (MediaQuery.sizeOf(context).width > 360)
                    Text(
                      wide ? 'Processed on your device' : 'On device',
                      style: TextStyle(
                        color: green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(width: 10),
                  IconButton(
                    tooltip: dark ? 'Use light mode' : 'Use dark mode',
                    icon: Icon(
                      dark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                    ),
                    onPressed: () {
                      mode.value = !mode.value;
                      rememberTheme(mode.value);
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: wide ? 44 : 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: photo == null ? 690 : 1050,
                    ),
                    child: Column(
                      children: [
                        if (message.isNotEmpty)
                          Text(
                            message,
                            style: const TextStyle(color: Colors.red),
                          ),
                        if (photo == null) ...[
                          title('Redact sensitive details', wide ? 44 : 30),
                          const SizedBox(height: 10),
                          note(
                            'Find and hide private information before sharing a screenshot.',
                          ),
                          const SizedBox(height: 32),
                          panel(
                            Column(
                              children: [
                                const SizedBox(height: 12),
                                Transform.rotate(
                                  angle: -.07,
                                  child: Container(
                                    width: 166,
                                    height: 105,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: const Color(0xffeeeaff),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: const Color(0xffcec3ff),
                                      ),
                                    ),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        const Icon(
                                          Icons.account_circle,
                                          color: violet,
                                          size: 36,
                                        ),
                                        for (int i = 0; i < 3; i++)
                                          Positioned(
                                            left: i == 2 ? 0 : 44,
                                            top: 5 + i * 26,
                                            child: Container(
                                              width: i == 0 ? 84 : 65,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                color: i == 1
                                                    ? ink
                                                    : const Color(0xffb4a5ef),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                            ),
                                          ),
                                        const Positioned(
                                          right: -30,
                                          bottom: -22,
                                          child: CircleAvatar(
                                            radius: 25,
                                            backgroundColor: violet,
                                            child: Icon(
                                              Icons.visibility_off_outlined,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 32),
                                title('Choose a screenshot', 22),
                                const SizedBox(height: 6),
                                note('PNG, JPG or WebP  ·  Up to 24 MP'),
                                const SizedBox(height: 24),
                                if (busy)
                                  const CircularProgressIndicator()
                                else ...[
                                  FilledButton.icon(
                                    onPressed: () => open(false),
                                    icon: const Icon(Icons.upload_file),
                                    label: const Text('Open screenshot'),
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () => open(true),
                                    child: const Text('Try a sample image →'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          note('Automatic detection'),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              for (final label in rules.keys)
                                Chip(
                                  label: Text(label),
                                  side: BorderSide.none,
                                  backgroundColor: dark
                                      ? const Color(0xff302d49)
                                      : const Color(0xffeeecf9),
                                ),
                            ],
                          ),
                        ] else ...[
                          title(
                            busy ? 'Scanning screenshot…' : 'Review redactions',
                            30,
                          ),
                          const SizedBox(height: 8),
                          note(
                            'Drag to add a black box. Tap a box or label to toggle it. Check for missed details.',
                          ),
                          const SizedBox(height: 20),
                          if (busy) const LinearProgressIndicator(),
                          panel(editor(photo!)),
                          const SizedBox(height: 16),
                          if (!busy) ...[
                            if (masks.isEmpty)
                              note(
                                'No matches found. You can still draw boxes manually.',
                              ),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                for (final m in masks)
                                  FilterChip(
                                    label: Text(m.label),
                                    selected: m.active,
                                    onSelected: (v) =>
                                        setState(() => m.active = v),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              alignment: WrapAlignment.center,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    clearImage();
                                    setState(() {
                                      photo!.dispose();
                                      photo = null;
                                      masks.clear();
                                      message = '';
                                    });
                                  },
                                  child: const Text('Start over'),
                                ),
                                FilledButton.icon(
                                  onPressed: masks.any((m) => m.active)
                                      ? () => saveImage(
                                          jsonEncode([
                                            for (final m in masks.where(
                                              (m) => m.active,
                                            ))
                                              [
                                                m.rect.left,
                                                m.rect.top,
                                                m.rect.right,
                                                m.rect.bottom,
                                              ],
                                          ]),
                                        )
                                      : null,
                                  icon: const Icon(Icons.download),
                                  label: const Text('Download PNG'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget editor(ui.Image img) => LayoutBuilder(
    builder: (context, c) {
      final scale = Size(img.width.toDouble(), img.height.toDouble());
      final s = (c.maxWidth / scale.width)
          .clamp(0.0, 540 / scale.height)
          .toDouble();
      return Center(
        child: MouseRegion(
          cursor: SystemMouseCursors.precise,
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            onTapUp: busy
                ? null
                : (d) {
                    for (final m in masks.reversed) {
                      if (m.rect.contains(d.localPosition / s)) {
                        setState(() => m.active = !m.active);
                        break;
                      }
                    }
                  },
            onPanDown: (d) => start = d.localPosition / s,
            onPanUpdate: busy
                ? null
                : (d) => setState(
                    () => draft = Rect.fromPoints(
                      start!,
                      d.localPosition / s,
                    ).intersect(Offset.zero & scale),
                  ),
            onPanCancel: () => setState(() => draft = null),
            onPanEnd: busy
                ? null
                : (_) => setState(() {
                    if (draft != null && !draft!.isEmpty) {
                      masks.add(Mask('Manual', draft!));
                    }
                    draft = null;
                  }),
            child: ClipRect(
              child: Stack(
                children: [
                  RawImage(
                    image: img,
                    width: scale.width * s,
                    height: scale.height * s,
                    fit: BoxFit.fill,
                  ),
                  for (final m in [
                    ...masks,
                    if (draft != null) Mask('', draft!),
                  ])
                    Positioned.fromRect(
                      rect: Rect.fromLTRB(
                        m.rect.left * s,
                        m.rect.top * s,
                        m.rect.right * s,
                        m.rect.bottom * s,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: m.active ? Colors.black : null,
                          border: m.active
                              ? null
                              : Border.all(color: violet, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
