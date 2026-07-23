import 'package:flutter/material.dart';
import '../domain/verb.dart';

enum _Phase { study, practice, result }

class GameScreen extends StatefulWidget {
  final List<Verb> verbs;
  const GameScreen({super.key, required this.verbs});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<Verb> _verbs;
  int _index = 0;
  _Phase _phase = _Phase.study;
  int _score = 0;
  final _pastCtrl = TextEditingController();
  final _participleCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _verbs = List.of(widget.verbs)..shuffle();
  }

  @override
  void dispose() {
    _pastCtrl.dispose();
    _participleCtrl.dispose();
    super.dispose();
  }

  Verb get _current => _verbs[_index];

  void _advance() {
    _index = (_index + 1) % _verbs.length;
    _phase = _Phase.study;
    _pastCtrl.clear();
    _participleCtrl.clear();
  }

  void _onAccept() => setState(() => _phase = _Phase.practice);

  void _onVerify() {
    final pastOk =
        _pastCtrl.text.trim().toLowerCase() == _current.past.toLowerCase();
    final participleOk =
        _participleCtrl.text.trim().toLowerCase() ==
        _current.participle.toLowerCase();

    setState(() {
      if (pastOk && participleOk) {
        _score++;
        _advance();
      } else {
        _score = 0;
        _phase = _Phase.result;
      }
    });
  }

  void _onContinue() => setState(_advance);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primaryContainer,
        title: const Text('Memotecnia'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department, color: Colors.orange),
                const SizedBox(width: 4),
                Text(
                  '$_score',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: switch (_phase) {
          _Phase.study => _StudyView(verb: _current, onAccept: _onAccept),
          _Phase.practice => _PracticeView(
              verb: _current,
              pastCtrl: _pastCtrl,
              participleCtrl: _participleCtrl,
              onVerify: _onVerify,
            ),
          _Phase.result => _ResultView(verb: _current, onContinue: _onContinue),
        },
      ),
    );
  }
}

// ── Pantalla de estudio ──────────────────────────────────────────────────────

class _StudyView extends StatelessWidget {
  final Verb verb;
  final VoidCallback onAccept;
  const _StudyView({required this.verb, required this.onAccept});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Text(
                  verb.base,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  verb.pronunciation,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.secondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                Text(verb.spanish, style: theme.textTheme.titleLarge),
                const Divider(height: 32),
                _InfoRow(label: 'Pasado simple', value: verb.past),
                const SizedBox(height: 12),
                _InfoRow(label: 'Participio pasado', value: verb.participle),
                const SizedBox(height: 16),
                Chip(
                  label: Text(
                    verb.type == 'irregular' ? 'Irregular' : 'Regular',
                  ),
                  backgroundColor: verb.type == 'irregular'
                      ? Colors.orange.shade100
                      : Colors.green.shade100,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        FilledButton(
          onPressed: onAccept,
          style: FilledButton.styleFrom(padding: const EdgeInsets.all(18)),
          child: const Text('Aceptar', style: TextStyle(fontSize: 18)),
        ),
      ],
    );
  }
}

// ── Pantalla de práctica ─────────────────────────────────────────────────────

class _PracticeView extends StatefulWidget {
  final Verb verb;
  final TextEditingController pastCtrl;
  final TextEditingController participleCtrl;
  final VoidCallback onVerify;
  const _PracticeView({
    required this.verb,
    required this.pastCtrl,
    required this.participleCtrl,
    required this.onVerify,
  });

  @override
  State<_PracticeView> createState() => _PracticeViewState();
}

class _PracticeViewState extends State<_PracticeView> {
  final _participleFocus = FocusNode();

  @override
  void dispose() {
    _participleFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Text(
                  widget.verb.base,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Text(widget.verb.spanish, style: theme.textTheme.titleLarge),
                const Divider(height: 32),
                TextField(
                  controller: widget.pastCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.none,
                  decoration: const InputDecoration(
                    labelText: 'Pasado simple',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                  onSubmitted: (_) => _participleFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: widget.participleCtrl,
                  focusNode: _participleFocus,
                  textCapitalization: TextCapitalization.none,
                  decoration: const InputDecoration(
                    labelText: 'Participio pasado',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                  onSubmitted: (_) => widget.onVerify(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        FilledButton(
          onPressed: widget.onVerify,
          style: FilledButton.styleFrom(padding: const EdgeInsets.all(18)),
          child: const Text('Verificar', style: TextStyle(fontSize: 18)),
        ),
      ],
    );
  }
}

// ── Pantalla de resultado incorrecto ─────────────────────────────────────────

class _ResultView extends StatelessWidget {
  final Verb verb;
  final VoidCallback onContinue;
  const _ResultView({required this.verb, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          elevation: 4,
          color: Colors.red.shade50,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                const Icon(Icons.cancel_outlined, color: Colors.red, size: 52),
                const SizedBox(height: 8),
                Text(
                  'Incorrecto',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Tu racha se reinició a 0',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.red.shade700),
                ),
                const Divider(height: 32),
                Text(
                  verb.base,
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _InfoRow(label: 'Pasado simple', value: verb.past),
                const SizedBox(height: 8),
                _InfoRow(label: 'Participio pasado', value: verb.participle),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        FilledButton(
          onPressed: onContinue,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.all(18),
            backgroundColor: Colors.red.shade700,
          ),
          child: const Text(
            'Continuar',
            style: TextStyle(fontSize: 18, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

// ── Widget compartido ────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.outline),
        ),
        Text(
          value,
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
