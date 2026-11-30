import 'package:breakify/breakify.dart';
import 'package:example/presentation/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const BreakifyExampleApp());
}

class BreakifyExampleApp extends StatelessWidget {
  const BreakifyExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BreakifyScope(
      breakpoints: BreakifyBreakpoints.defaults,
      child: MaterialApp(
        title: 'Breakify Example',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        builder: (context, child) {
          return BreakifyDebugBanner(
            corner: BreakifyBannerCorner.topRight,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: HomeScreen(),
      ),
    );
  }
}
