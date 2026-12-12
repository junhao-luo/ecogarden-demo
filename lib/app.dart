import 'package:material_ui/material_ui.dart';

/// Root widget of the EcoGarden demo.
class EcoGardenApp extends StatelessWidget {
  const EcoGardenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'EcoGarden 節能減碳花園',
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: Text('EcoGarden'))),
    );
  }
}
