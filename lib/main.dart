import 'package:flutter/material.dart';
import 'package:encrypt_shared_preferences/provider.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EncryptedSharedPreferencesAsync.initialize('mySecretKey16chr');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lab 5',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Login Page'),
    );
  }
}

/// Repository pattern: a plain class (not a widget) that holds the data and
/// loads/saves it. Singleton so the same object is shared between both pages.
class UserRepository {
  static final UserRepository _instance = UserRepository._internal();
  factory UserRepository() => _instance;
  UserRepository._internal();

  String firstName = '';
  String lastName = '';
  String phone = '';
  String email = '';

  final EncryptedSharedPreferencesAsync _prefs =
  EncryptedSharedPreferencesAsync.getInstance();

  // loadData() - load the variables from EncryptedSharedPreferences.
  Future<void> loadData() async {
    firstName = await _prefs.getString('firstName') ?? '';
    lastName = await _prefs.getString('lastName') ?? '';
    phone = await _prefs.getString('phone') ?? '';
    email = await _prefs.getString('email') ?? '';
  }

  // saveData() - save the variables to EncryptedSharedPreferences.
  Future<void> saveData() async {
    await _prefs.setString('firstName', firstName);
    await _prefs.setString('lastName', lastName);
    await _prefs.setString('phone', phone);
    await _prefs.setString('email', email);
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    UserRepository().loadData(); // load the repository ONCE when the app starts
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    if (_passwordController.text == "ASDF") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProfilePage(loginName: _loginController.text),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect password')),
      );
    }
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
                  border: OutlineInputBorder(),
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
                  border: OutlineInputBorder(),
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
          ],
        ),
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  final String loginName;
  const ProfilePage({super.key, required this.loginName});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final UserRepository _repo = UserRepository();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Repository was already loaded on the first page — copy values into fields.
    // (Set text BEFORE adding listeners so this doesn't trigger a save.)
    _firstNameController.text = _repo.firstName;
    _lastNameController.text = _repo.lastName;
    _phoneController.text = _repo.phone;
    _emailController.text = _repo.email;

    // addListener: whenever a field changes, update the repository and save it.
    _firstNameController.addListener(() {
      _repo.firstName = _firstNameController.text;
      _repo.saveData();
    });
    _lastNameController.addListener(() {
      _repo.lastName = _lastNameController.text;
      _repo.saveData();
    });
    _phoneController.addListener(() {
      _repo.phone = _phoneController.text;
      _repo.saveData();
    });
    _emailController.addListener(() {
      _repo.email = _emailController.text;
      _repo.saveData();
    });

    // "Welcome Back <name>" SnackBar once the page is on screen.
    Future.delayed(Duration.zero, () {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Welcome Back ${widget.loginName}')),
      );
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // Launches a tel: / sms: / mailto: URL, or shows an AlertDialog if the
  // device can't handle that URL type.
  Future<void> _launch(Uri uri) async {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Not Supported'),
            content: Text('"$uri" is not supported on this device.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Ok'),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text("Profile Page"),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mark 1: Text widget at the top — "Welcome Back <login name>"
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Welcome Back ${widget.loginName}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),

            // 1) First Name
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _firstNameController,
                decoration: const InputDecoration(
                  labelText: "First Name",
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            // 2) Last Name
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _lastNameController,
                decoration: const InputDecoration(
                  labelText: "Last Name",
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            // 3) Phone Number + Telephone + SMS buttons.
            // TextField MUST be in Flexible, or mixing it with fixed-size
            // buttons in a Row throws the layout exception from the lab link.
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Flexible(
                    child: TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: "Phone Number",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        _launch(Uri.parse('tel:${_phoneController.text}')),
                    child: const Icon(Icons.phone),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        _launch(Uri.parse('sms:${_phoneController.text}')),
                    child: const Icon(Icons.sms),
                  ),
                ],
              ),
            ),

            // 4) Email address + mail button
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Flexible(
                    child: TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: "Email address",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        _launch(Uri.parse('mailto:${_emailController.text}')),
                    child: const Icon(Icons.email),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}