import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 3',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Favorite Recipes'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  Widget buildFoodRow(String imagePath, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            Image.asset(imagePath, width: double.infinity, height: 200, fit: BoxFit.cover),
            Positioned(
              top: 10,
              right: 10,
              child: Icon(Icons.favorite, color: Colors.red, size: 30),
            ),
          ],
        ),
        Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        Text(subtitle),
      ],
    );
  }

  Widget createLayout() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        buildFoodRow("images/pasta.jpg", "Creamy Penne Alfredo", "Penne in a rich parmesan cream sauce with fresh parsley"),
        buildFoodRow("images/pizza.jpg", "Margherita Pizza", "Wood-fired with tomato, melted mozzarella, and fresh basil"),
        buildFoodRow("images/avocado-toast.jpg", "Avocado Toast", "Toasted sourdough with smashed avocado, sesame, and chili flakes"),
        buildFoodRow("images/pancakes.jpg", "Fluffy Pancakes", "Buttermilk stack served with maple syrup"),
        buildFoodRow("images/smoothie-bowl.jpg", "Berry Smoothie Bowl", "Açaí blend topped with fresh berries and seeds"),
        buildFoodRow("images/soup.jpg", "Hearty Soup", "Slow-cooked vegetables with herbs"),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: SingleChildScrollView(child: createLayout()),
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: ""),
        ],
      ),
    );
  }
}