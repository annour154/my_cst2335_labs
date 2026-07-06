import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
      ),
      // The lab asks for our own ListPage() component, returned here.
      body: const ListPage(),
    );
  }
}

// Our custom component. It holds state (the list + text fields),
// so it must be a StatefulWidget.
class ListPage extends StatefulWidget {
  const ListPage({super.key});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  // Controllers let us READ what the user typed and CLEAR the fields.
  final TextEditingController _itemController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  // Our data. Each item stores a name and a quantity.
  final List<Map<String, String>> _items = [];

  @override
  void dispose() {
    // Always clean up controllers to avoid memory leaks.
    _itemController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  // MARK 1 + MARK 2: add the typed item, then clear the fields.
  void _addItem() {
    final String name = _itemController.text;
    final String quantity = _quantityController.text;

    // Ignore empty input so we don't add blank rows.
    if (name.isEmpty || quantity.isEmpty) {
      return;
    }

    setState(() {
      _items.add({'name': name, 'quantity': quantity}); // Mark 1
      _itemController.clear();                           // Mark 2
      _quantityController.clear();                       // Mark 2
    });
  }

  // MARK 3: long-press shows an AlertDialog asking to delete.
  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Item'),
          content: Text('Do you want to delete "${_items[index]['name']}"?'),
          actions: [
            TextButton(
              onPressed: () {
                // MARK 4: "Yes" removes the item.
                setState(() {
                  _items.removeAt(index);
                });
                Navigator.pop(context);
              },
              child: const Text('Yes'),
            ),
            TextButton(
              onPressed: () {
                // MARK 5: "No" just closes the dialog, list unchanged.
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
  Widget build(BuildContext context) {
    return Column(
      children: [
        // The two text fields + the Add button.
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _itemController,
                  decoration: const InputDecoration(
                    hintText: 'Type the item here',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'Type the quantity here',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addItem,
                child: const Text('Click here'),
              ),
            ],
          ),
        ),

        // The list itself, OR the empty message.
        Expanded(
          child: _items.isEmpty
              ? const Center(
            child: Text('There are no items in the list'),
          )
              : ListView.builder(
            itemCount: _items.length,
            itemBuilder: (BuildContext context, int index) {
              return GestureDetector(
                // MARK 3: long-press triggers the delete dialog.
                onLongPress: () => _confirmDelete(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Row(
                    // Row number + name on the LEFT, quantity on the RIGHT.
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${index + 1}: ${_items[index]['name']}'),
                      Text('quantity: ${_items[index]['quantity']}'),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}