import 'package:flutter/material.dart';
import '../../data/mock_grocery_repository.dart';
import '../../models/grocery.dart';
import 'grocery_form.dart';

class GroceryList extends StatefulWidget {
  const GroceryList({super.key});

  @override
  State<GroceryList> createState() => _GroceryListState();
}

enum _GroceryTab { groceryList, searchTab }

class _GroceryListState extends State<GroceryList> {
  _GroceryTab currentTab = _GroceryTab.groceryList;
  final TextEditingController searchController = TextEditingController();
  String searchInput = '';

  void onCreate() async {
    // Navigate to the form screen using the Navigator push
    Grocery? newGrocery = await Navigator.push<Grocery>(
      context,
      MaterialPageRoute(builder: (context) => const GroceryForm()),
    );
    if (newGrocery != null) {
      setState(() {
        dummyGroceryItems.add(newGrocery);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    searchController.addListener(() {
      setState(() {
        searchInput = searchController.text;
      });
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (currentTab == _GroceryTab.groceryList) {
      if (dummyGroceryItems.isNotEmpty) {
        content = ListView.builder(
          itemCount: dummyGroceryItems.length,
          itemBuilder: (context, index) =>
              GroceryTile(grocery: dummyGroceryItems[index]),
        );
      } else {
        content = const Center(child: Text('No items added yet.'));
      }
    } else {

      final filteredGroceries = dummyGroceryItems
          .where(
            (g) => g.name.toLowerCase().startsWith(searchInput.toLowerCase()),
          ).toList();

      content = Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                border: UnderlineInputBorder(),
                hintText: "Filter by name",
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: filteredGroceries.isNotEmpty
                ? ListView.builder(
                    itemCount: filteredGroceries.length,
                    itemBuilder: (context, index) =>
                        GroceryTile(grocery: filteredGroceries[index]),
                  )
                : const Center(child: Text("No match")),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Groceries'),
        actions: [IconButton(onPressed: onCreate, icon: const Icon(Icons.add))],
      ),
      body: content,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentTab.index,
        selectedItemColor: Colors.blue,
        onTap: (index) {
          setState(() {
            currentTab = _GroceryTab.values[index];
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.local_grocery_store),
            label: 'GroceryList',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
        ],
      ),
    );
  }
}

class GroceryTile extends StatelessWidget {
  const GroceryTile({super.key, required this.grocery});

  final Grocery grocery;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(width: 15, height: 15, color: grocery.category.color),
      title: Text(grocery.name),
      trailing: Text(grocery.quantity.toString()),
    );
  }
}
