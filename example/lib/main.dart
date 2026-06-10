import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quick_search_flutter_web/quick_search_flutter_web.dart';

void main() {
  runApp(const ExampleApp());
}

// ─── Static dataset ────────────────────────────────────────────────────────

final List<SpotlightItem> _staticItems = [
  SpotlightItem(
    title: 'Dashboard',
    subtitle: 'Overview and analytics',
    leading: const Icon(Icons.dashboard_rounded, size: 20),
    onSelected: () => debugPrint('→ Dashboard'),
  ),
  SpotlightItem(
    title: 'Settings',
    subtitle: 'App preferences and account',
    leading: const Icon(Icons.settings_rounded, size: 20),
    onSelected: () => debugPrint('→ Settings'),
  ),
  SpotlightItem(
    title: 'Notifications',
    subtitle: 'Alerts and updates',
    leading: const Icon(Icons.notifications_rounded, size: 20),
    onSelected: () => debugPrint('→ Notifications'),
  ),
  SpotlightItem(
    title: 'Profile',
    subtitle: 'Manage your account',
    leading: const Icon(Icons.person_rounded, size: 20),
    onSelected: () => debugPrint('→ Profile'),
  ),
  SpotlightItem(
    title: 'Help Center',
    subtitle: 'Documentation and support',
    leading: const Icon(Icons.help_outline_rounded, size: 20),
    onSelected: () => debugPrint('→ Help'),
  ),
  SpotlightItem(
    title: 'Billing',
    subtitle: 'Plans, invoices, payments',
    leading: const Icon(Icons.credit_card_rounded, size: 20),
    onSelected: () => debugPrint('→ Billing'),
  ),
  SpotlightItem(
    title: 'API Keys',
    subtitle: 'Manage integrations',
    leading: const Icon(Icons.vpn_key_rounded, size: 20),
    onSelected: () => debugPrint('→ API Keys'),
  ),
  SpotlightItem(
    title: 'Team Members',
    subtitle: 'Invite and manage collaborators',
    leading: const Icon(Icons.group_rounded, size: 20),
    onSelected: () => debugPrint('→ Team'),
  ),
];

// ─── Simulated async data source ───────────────────────────────────────────

final List<Map<String, String>> _asyncDb = [
  {'title': 'Q1 Revenue Report', 'subtitle': 'Finance · PDF'},
  {'title': 'Product Roadmap 2025', 'subtitle': 'Strategy · Notion'},
  {'title': 'Engineering Runbook', 'subtitle': 'Ops · Confluence'},
  {'title': 'Design System Guide', 'subtitle': 'Design · Figma'},
  {'title': 'Incident Postmortem', 'subtitle': 'Ops · Google Docs'},
  {'title': 'Quarterly OKRs', 'subtitle': 'Strategy · Slides'},
  {'title': 'Customer Feedback Log', 'subtitle': 'Support · Sheets'},
  {'title': 'Backend Architecture ADR', 'subtitle': 'Engineering · Markdown'},
];

Future<List<SpotlightItem>> _mockAsyncSearch(String query) async {
  // Simulate a 400 ms network call.
  await Future.delayed(const Duration(milliseconds: 400));
  final lower = query.toLowerCase();
  return _asyncDb
      .where((e) => e['title']!.toLowerCase().contains(lower))
      .map(
        (e) => SpotlightItem(
          title: e['title']!,
          subtitle: e['subtitle'],
          leading: const Icon(Icons.insert_drive_file_rounded, size: 20),
          onSelected: () => debugPrint('→ ${e['title']}'),
        ),
      )
      .toList();
}

// ─── App ───────────────────────────────────────────────────────────────────

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'quick_search_flutter_web — Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        extensions: [
          SpotlightTheme(
            overlayColor: Colors.black.withOpacity(0.7),
            surfaceColor: const Color(0xFF1E1E2E),
            borderRadius: BorderRadius.circular(16),
            inputTextStyle: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontFamily: 'monospace',
            ),
            inputHintStyle: TextStyle(
              color: Colors.white.withOpacity(0.35),
              fontSize: 18,
            ),
            titleStyle: const TextStyle(color: Colors.white, fontSize: 14),
            subtitleStyle: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 12,
            ),
            highlightStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF6C63FF),
            ),
            selectedItemColor: const Color(0xFF6C63FF).withOpacity(0.25),
            itemHoverColor: Colors.white.withOpacity(0.06),
            dividerColor: Colors.white.withOpacity(0.08),
            loadingIndicatorColor: const Color(0xFF6C63FF),
            maxHeight: 380,
            width: 0.5,
          ),
        ],
      ),
      home: const _DemoPage(),
    );
  }
}

// ─── Demo page ─────────────────────────────────────────────────────────────

class _DemoPage extends StatefulWidget {
  const _DemoPage();

  @override
  State<_DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<_DemoPage> {
  final _controller = SpotlightController();

  // Toggle between static and async delegates for the demo.
  bool _useAsync = false;

  SpotlightSearchDelegate get _delegate => _useAsync
      ? AsyncSearchDelegate(onSearch: _mockAsyncSearch)
      : StaticSearchDelegate(items: _staticItems);

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.keyK &&
        HardwareKeyboard.instance.isMetaPressed) {
      _controller.toggle();
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SpotlightSearch(
      controller: _controller,
      delegate: _delegate,
      child: Scaffold(
        backgroundColor: const Color(0xFF13131F),
        body: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ── Logo / title ────────────────────────────────────────────
          const Icon(
            Icons.search_rounded,
            size: 64,
            color: Color(0xFF6C63FF),
          ),
          const SizedBox(height: 24),
          const Text(
            'quick_search_flutter_web',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'A cmd+k style search overlay for Flutter web',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 48),

          // ── Trigger button ──────────────────────────────────────────
          _KbdButton(
            onTap: _controller.open,
            label: '⌘K',
            description: 'Open search',
          ),
          const SizedBox(height: 32),

          // ── Mode toggle ─────────────────────────────────────────────
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Data source:',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 12),
              _ModeChip(
                label: 'Static',
                active: !_useAsync,
                onTap: () => setState(() => _useAsync = false),
              ),
              const SizedBox(width: 8),
              _ModeChip(
                label: 'Async (mock 400ms)',
                active: _useAsync,
                onTap: () => setState(() => _useAsync = true),
              ),
            ],
          ),
          const SizedBox(height: 48),

          // ── Hint ────────────────────────────────────────────────────
          Text(
            'Press ⌘K or click the button above',
            style: TextStyle(
              color: Colors.white.withOpacity(0.25),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Small UI helpers ───────────────────────────────────────────────────────

class _KbdButton extends StatefulWidget {
  const _KbdButton({
    required this.onTap,
    required this.label,
    required this.description,
  });
  final VoidCallback onTap;
  final String label;
  final String description;

  @override
  State<_KbdButton> createState() => _KbdButtonState();
}

class _KbdButtonState extends State<_KbdButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            color: _hovered
                ? const Color(0xFF6C63FF)
                : const Color(0xFF6C63FF).withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF6C63FF).withOpacity(_hovered ? 0 : 0.4),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  color: _hovered ? Colors.white : const Color(0xFF6C63FF),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.description,
                style: TextStyle(
                  color: (_hovered ? Colors.white : const Color(0xFF6C63FF))
                      .withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.active,
    required this.onTap,
  });
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFF6C63FF)
              : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.white.withOpacity(0.5),
            fontSize: 12,
            fontWeight: active ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
