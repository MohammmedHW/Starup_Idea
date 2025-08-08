import 'package:demo_pgagi/screens/splash_screen.dart';
import 'package:demo_pgagi/widgets/app_logo.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/idea_model.dart';
import 'screens/idea_submission_screen.dart';
import 'screens/idea_list_screen.dart';
import 'screens/leaderboard_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => IdeasModel()..loadFromPrefs(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<IdeasModel>(
      builder: (context, model, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false, // Remove debug banner
          title: 'Startup Ideas',
          themeMode: model.isDark ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            brightness: Brightness.light,
            colorSchemeSeed: Colors.indigo,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              elevation: 4,
            ),
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              backgroundColor: Colors.white,
              selectedItemColor: Colors.indigo,
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed,
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorSchemeSeed: Colors.indigo,
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1E1E1E),
              foregroundColor: Colors.white,
              elevation: 4,
            ),
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              backgroundColor: Color(0xFF1E1E1E),
              selectedItemColor: Colors.indigoAccent,
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed,
            ),
          ),
          initialRoute: '/splash',
          routes: {
            '/': (_) => const HomeTabs(),
            '/splash': (_) => const SplashScreen(),
            '/submit': (_) => const IdeaSubmissionScreen(),
            '/ideas': (_) => const IdeaListScreen(),
            '/leaderboard': (_) => const LeaderboardScreen(),
          },
        );
      },
    );
  }
}

class HomeTabs extends StatefulWidget {
  const HomeTabs({super.key});

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> {
  int index = 0;

  final pages = [
    const IdeaSubmissionScreen(),
    const IdeaListScreen(),
    const LeaderboardScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : null, // null uses default dark mode AppBar color
        title: AppLogo(),
        iconTheme: Theme.of(context).brightness == Brightness.light
            ? const IconThemeData(color: Colors.black)
            : null, // icons black in light mode, default in dark mode
        actions: [
          IconButton(
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) => RotationTransition(
                turns: child.key == const ValueKey('light')
                    ? Tween(begin: 0.75, end: 1.0).animate(anim)
                    : Tween(begin: 1.25, end: 1.0).animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Icon(
                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                key: ValueKey(isDark ? 'dark' : 'light'),
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black
                    : Colors.white,
              ),
            ),
            onPressed: () =>
                Provider.of<IdeasModel>(context, listen: false).toggleTheme(),
          ),
        ],
      ),


      body: pages[index],
      bottomNavigationBar: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        child: BottomNavigationBar(
          currentIndex: index,
          onTap: (i) => setState(() => index = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: "Submit"),
            BottomNavigationBarItem(icon: Icon(Icons.list_alt_rounded), label: "Ideas"),
            BottomNavigationBarItem(icon: Icon(Icons.leaderboard_rounded), label: "Leaderboard"),
          ],
        ),
      ),
    );
  }


}
