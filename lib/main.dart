import 'package:flutter/material.dart';

import 'database/app_database.dart';
import 'database/shopping_dao.dart';
import 'database/shopping_item.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CST2335 Week 9',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const ItemPage(),
    );
  }
}

class ItemPage extends StatefulWidget {
  const ItemPage({super.key});

  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  List<ShoppingItem> items = [];
  ShoppingItem? selectedItem;          // null = no detail shown
  late ShoppingDao shoppingDao;

  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    $FloorAppDatabase.databaseBuilder('app_database.db').build().then((db) {
      shoppingDao = db.shoppingDao;
      shoppingDao.findAllItems().then((listOfItems) {
        setState(() {
          items = listOfItems;
        });
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping List')),
      body: reactiveLayout(),
    );
  }

  // --- Responsive decision happens here ---
  Widget reactiveLayout() {
    var size = MediaQuery.of(context).size;
    var height = size.height;
    var width = size.width;

    // Landscape / tablet / desktop → list and detail side by side
    if ((width > height) && (width > 720)) {
      return Row(
        children: [
          Expanded(flex: 1, child: listPage()),
          Expanded(
            flex: 2,
            child: selectedItem == null
                ? const Center(child: Text('Select an item to see details'))
                : detailsPage(),
          ),
        ],
      );
    } else {
      // Phone / portrait → either the list OR the detail (full page)
      if (selectedItem == null) {
        return listPage();
      } else {
        return detailsPage();
      }
    }
  }

  // --- The master (list) ---
  Widget listPage() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _nameController,
                decoration: const InputDecoration(hintText: 'Item name'),
              ),
            ),
            Expanded(
              child: TextField(
                controller: _quantityController,
                decoration: const InputDecoration(hintText: 'Quantity'),
              ),
            ),
            ElevatedButton(
              onPressed: addItem,
              child: const Text('Add'),
            ),
          ],
        ),
        Expanded(
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, rowNum) {
              // Requirement 1: Tap instead of long-press
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedItem = items[rowNum];
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Text('${rowNum + 1}: '),
                      Text(items[rowNum].name),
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

  // --- The detail ---
  Widget detailsPage() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Name: ${selectedItem!.name}'),
        Text('Quantity: ${selectedItem!.quantity}'),
        Text('Database id: ${selectedItem!.id}'),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: deleteItem,
              child: const Text('Delete'),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  selectedItem = null;   // Requirement 4: Close
                });
              },
              child: const Text('Close'),
            ),
          ],
        ),
      ],
    );
  }

  void addItem() {
    final newItem = ShoppingItem(
      name: _nameController.text,
      quantity: _quantityController.text,
    );
    shoppingDao.insertItem(newItem).then((_) {
      // Reload so the row picks up its auto-generated database id
      shoppingDao.findAllItems().then((listOfItems) {
        setState(() {
          items = listOfItems;
          _nameController.clear();
          _quantityController.clear();
        });
      });
    });
  }

  // Requirement 3: Delete from list AND database
  void deleteItem() {
    final toDelete = selectedItem!;
    shoppingDao.deleteItem(toDelete).then((_) {
      setState(() {
        items.remove(toDelete);
        selectedItem = null;   // detail disappears after delete
      });
    });
  }
}