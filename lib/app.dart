import 'package:flutter/material.dart';
import 'features/verbs/data/verb_repository.dart';
import 'features/verbs/domain/verb.dart';
import 'features/verbs/presentation/game_screen.dart';

class MemotecniaApp extends StatelessWidget {
  const MemotecniaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memotecnia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const _AppLoader(),
    );
  }
}

class _AppLoader extends StatefulWidget {
  const _AppLoader();

  @override
  State<_AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<_AppLoader> {
  late final Future<List<Verb>> _verbsFuture;

  @override
  void initState() {
    super.initState();
    _verbsFuture = VerbRepository().loadVerbs();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _verbsFuture,
      builder: (context, snapshot) {
        if (snapshot.hasData) return GameScreen(verbs: snapshot.data!);
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Error al cargar verbos: ${snapshot.error}')),
          );
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
