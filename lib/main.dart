import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'data/car_catalog.dart';
import 'screens/catalog_screen.dart';
import 'state/catalog_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: VeloceTheme.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const VeloceApp());
}

class VeloceApp extends StatelessWidget {
  const VeloceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CatalogController(CarCatalog.cars),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Veloce — Motor Gallery',
        theme: VeloceTheme.dark,
        home: const CatalogScreen(),
      ),
    );
  }
}
