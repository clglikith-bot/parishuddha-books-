import 'package:flutter/material.dart';
import '../models/reading_mode.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/reading_mode_selector.dart';

class SettingsScreen extends StatelessWidget {
  final AppState appState;

  const SettingsScreen({super.key, required this.appState});

  // Live preview sample (Genesis 1:1 from CC BY-SA 4.0 Telugu IRV)
  static const _sampleTelugu = 'ఆరంభంలో దేవుడు ఆకాశాలనూ భూమినీ సృష్టించాడు.';
  static const _sampleRoman = 'aarambhamlo devudu aakaashaalanoo bhoominee srushtinchaadu.';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final mode = appState.readingMode;
        return Scaffold(
          appBar: AppBar(title: const Text('Reading Settings')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'READING DISPLAY MODE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 10),
              ReadingModeSelector(
                selected: mode,
                onChanged: appState.setReadingMode,
              ),
              const SizedBox(height: 8),
              Text(
                mode.description,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 16),

              // Live 3-Option Preview Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.visibility_rounded,
                              size: 18, color: AppColors.gold),
                          const SizedBox(width: 8),
                          Text(
                            'Live Preview (${mode.shortLabel})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.gold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'ఆదికాండము (Genesis) 1:1',
                        style: TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      if (mode == ReadingMode.teluguOnly ||
                          mode == ReadingMode.both)
                        Text(
                          _sampleTelugu,
                          style: TextStyle(
                            fontSize: appState.fontSize,
                            height: 1.6,
                          ),
                        ),
                      if (mode == ReadingMode.both) const SizedBox(height: 6),
                      if (mode == ReadingMode.romanTeluguOnly ||
                          mode == ReadingMode.both)
                        Text(
                          _sampleRoman,
                          style: TextStyle(
                            fontSize: mode == ReadingMode.both
                                ? appState.fontSize * 0.86
                                : appState.fontSize * 0.94,
                            height: 1.5,
                            color: mode == ReadingMode.both
                                ? Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.72)
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Font Size
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Text Size',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                          Text('${appState.fontSize.toInt()} sp'),
                        ],
                      ),
                      Slider(
                        min: 14,
                        max: 28,
                        divisions: 14,
                        value: appState.fontSize,
                        onChanged: appState.setFontSize,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Theme
              Card(
                child: SwitchListTile(
                  title: const Text('Dark Theme'),
                  subtitle: const Text('Comfortable night reading'),
                  secondary: Icon(
                    appState.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: AppColors.gold,
                  ),
                  value: appState.isDarkMode,
                  onChanged: appState.setDarkMode,
                ),
              ),
              const SizedBox(height: 20),

              // About & License Attribution
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'About & Bible License',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'పరిశుద్ధ గ్రంథము (Parishuddha Grandham)\n'
                        'Text: Indian Revised Version (IRV) - Telugu (2019)\n'
                        'Copyright © 2017, 2019 Bridge Connectivity Solutions Pvt. Ltd.\n'
                        'Licensed under CC BY-SA 4.0 (eBible.org).\n'
                        'Roman Telugu transliteration generated programmatically for offline reading.',
                        style: TextStyle(fontSize: 12.5, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
