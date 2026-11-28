import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'pages/signup.dart';
import 'pages/home.dart';
import 'pages/login.dart';
import 'pages/service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'House Cleaning Application',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        brightness: Brightness.light,
      ),

      initialRoute: '/',
      routes: {
        '/': (_) => Home(),
        '/signup': (_) => SignUp(),
        '/login': (_) => Login(),
        '/service': (_) => Service(),
      },

    );
  }
}