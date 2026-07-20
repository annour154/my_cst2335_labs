import 'package:flutter/material.dart';
import 'database/app_database.dart';
import 'database/shopping_item.dart';
import 'database/shopping_dao.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized(); // required before touching the DB
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shopping List',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Shopping List'),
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
  ShoppingDao? shoppingDao;
  List<ShoppingItem> items = [];
  late TextEditingController _nameController;
  late TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _quantityController = TextEditingController();
    _initDatabase();
  }

  Future<void> _initDatabase() async {
    final database =
    await $FloorAppDatabase.databaseBuilder('app_database.db').build();
    shoppingDao = database.shoppingDao;
    _refreshItems(); // mark 2: load everything saved when the app launches
  }

  Future<void> _refreshItems() async {
    if (shoppingDao != null) {
      final result = await shoppingDao!.findAllItems();
      setState(() {
        items = result;
      });
    }
  }

  Future<void> _addItem() async {
    if (_nameController.text.isNotEmpty && _quantityController.text.isNotEmpty) {
      final item = ShoppingItem(
        name: _nameController.text,
        quantity: _quantityController.text,
      );
      await shoppingDao?.insertItem(item); // mark 1: save to DB on Add
      _nameController.clear();
      _quantityController.clear();
      _refreshItems();
    }
  }

  Future<void> _deleteItem(ShoppingItem item) async {
    await shoppingDao?.deleteItem(item); // mark 3: remove from DB
    _refreshItems();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Widget listPage(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(hintText: "Enter item"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _quantityController,
                      decoration:
                      const InputDecoration(hintText: "Enter quantity"),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _addItem,
                  child: const Text("Add"),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text("There are no items in the list"))
              : ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(
                    "${index + 1}: ${item.name}  -  quantity: ${item.quantity}"),
                onLongPress: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text("Delete item"),
                        content: Text('Delete "${item.name}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () {
                              _deleteItem(item);
                              Navigator.pop(context);
                            },
                            child: const Text("Delete"),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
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
      body: shoppingDao == null
          ? const Center(child: CircularProgressIndicator())
          : listPage(context),
    );
  }
}