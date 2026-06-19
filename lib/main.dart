import 'package:flutter/material.dart';
import 'package:encrypt_shared_preferences/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EncryptedSharedPreferencesAsync.initialize('mySecretKey16chr');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 4',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Login Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  var imageSource = "images/question-mark.png";

  // getInstance() is SYNCHRONOUS (initialize() already ran in main)
  final EncryptedSharedPreferencesAsync _prefs =
  EncryptedSharedPreferencesAsync.getInstance();

  @override
  void initState() {
    super.initState();
    _loadCredentials(); // load saved login when the app starts
  }

  Future<void> _loadCredentials() async {
    // getString() is ASYNCHRONOUS — the reversal the lab warns about
    String? savedLogin = await _prefs.getString('username');
    String? savedPassword = await _prefs.getString('password');

    if (savedLogin != null && savedLogin.isNotEmpty &&
        savedPassword != null && savedPassword.isNotEmpty) {
      _loginController.text = savedLogin;
      _passwordController.text = savedPassword;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Previous login name and password loaded'),
        ),
      );
    }
  }

  void _login() {
    // Week 2 behaviour: swap the image based on the password
    String password = _passwordController.text;
    setState(() {
      if (password == "ASDF") {
        imageSource = "images/idea.png";   // light bulb
      } else {
        imageSource = "images/stop.png";   // stop sign
      }
    });

    // Lab 4 behaviour: ask whether to save the login
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Save Login?'),
          content: const Text(
              'Would you like to save your username and password for next time?'),
          actions: [
            TextButton(
              onPressed: () async {
                // YES → save both strings
                await _prefs.setString('username', _loginController.text);
                await _prefs.setString('password', _passwordController.text);
                if (!mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Yes'),
            ),
            TextButton(
              onPressed: () async {
                // NO → clear everything stored
                await _prefs.clear();
                if (!mounted) return;
                Navigator.pop(context);
              },
              child: const Text('No'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _loginController,
                decoration: const InputDecoration(
                  labelText: "Login name",
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                onPressed: _login,
                child: const Text("Login"),
              ),
            ),
            Semantics(
              label: "An image that changes based on the password entered",
              child: Image.asset(
                imageSource,
                width: 300,
                height: 300,
              ),
            ),
          ],
        ),
      ),
    );
  }
}