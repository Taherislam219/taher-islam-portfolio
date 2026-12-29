import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/home_page.dart' show HomePage;
import 'pages/admin_page.dart' show PortfolioAdminPage;

const ink=Color(0xFFFFF8EE), paper=Color(0xFF171923), gold=Color(0xFFB78632);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  const url=String.fromEnvironment('SUPABASE_URL');
  const key=String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  if(url.isNotEmpty && key.isNotEmpty) {
    await Supabase.initialize(url:url, anonKey:key);
  }
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner:false,
    title:'Taher Islam Jahid — Portfolio',
    theme:ThemeData(
      brightness:Brightness.light,
      scaffoldBackgroundColor:ink,
      colorScheme:const ColorScheme.light(primary:gold,surface:Colors.white),
      textTheme:GoogleFonts.dmSansTextTheme(ThemeData.light().textTheme)
        .apply(bodyColor:paper,displayColor:paper),
      useMaterial3:true,
    ),
    home:const HomePage(),
    routes:{'/admin':(context)=>const PortfolioAdminPage()},
  );
}
