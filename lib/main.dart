import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/home_page.dart' show HomePage;
import 'pages/admin_access_page.dart' show AdminAccessPage;
import 'pages/admin_page.dart' show AdminPage;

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
    onGenerateRoute:(settings) {
      switch(settings.name) {
        case '/admin-access':
          return MaterialPageRoute<void>(settings:settings,builder:(_)=>const AdminAccessPage());
        case '/admin':
          return MaterialPageRoute<void>(settings:settings,builder:(_)=>const AdminGatePage());
        default:
          return MaterialPageRoute<void>(settings:settings,builder:(_)=>const HomePage());
      }
    },
    onUnknownRoute:(settings)=>MaterialPageRoute<void>(builder:(_)=>const HomePage()),
  );
}

/// A URL is never authorization. The role is checked against Supabase on every
/// direct visit to /admin, and database RLS independently protects admin data.
class AdminGatePage extends StatefulWidget {
  const AdminGatePage({super.key});

  @override
  State<AdminGatePage> createState() => _AdminGatePageState();
}

class _AdminGatePageState extends State<AdminGatePage> {
  bool _checking = true;
  bool _allowed = false;

  @override
  void initState() {
    super.initState();
    _verifyAdmin();
  }

  Future<void> _verifyAdmin() async {
    if (!Supabase.instance.isInitialized) {
      if (mounted) setState(() => _checking = false);
      return;
    }

    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => _checking = false);
      return;
    }

    try {
      final role = await client
          .from('user_roles')
          .select('role')
          .eq('user_id', user.id)
          .maybeSingle();

      if (role?['role'] == 'admin') {
        if (mounted) setState(() {
          _allowed = true;
          _checking = false;
        });
      } else {
        try { await client.auth.signOut(); } catch (_) {}
        if (mounted) setState(() => _checking = false);
      }
    } catch (_) {
      // Fail closed: an authorization lookup error never grants dashboard access.
      try { await client.auth.signOut(); } catch (_) {}
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        backgroundColor: ink,
        body: Center(child: CircularProgressIndicator(color: gold)),
      );
    }
    return _allowed ? const AdminPage() : const HomePage();
  }
}
