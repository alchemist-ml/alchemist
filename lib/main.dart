import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'Periodic_table_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;

  final List<Widget> pages = [
    BlankPage(),
    SettingsPage(),
  ];

  void onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.science),
            label: 'Reaction',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'History',
          ),
        ],
      ),
    );
  }
}

class BlankPage extends StatefulWidget {
  @override
  _BlankPageState createState() => _BlankPageState();
}

class _BlankPageState extends State<BlankPage> {
  double splitRatio = 0.3;

  final TextEditingController reactant1Controller = TextEditingController();
  final TextEditingController reactant2Controller = TextEditingController();

  final FocusNode reactant1Focus = FocusNode();
  final FocusNode reactant2Focus = FocusNode();

  int lastFocusedReactant = 1;

  @override
  void initState() {
    super.initState();

    reactant1Focus.addListener(() {
      if (reactant1Focus.hasFocus) {
        setState(() {
          lastFocusedReactant = 1;
        });
      }
    });

    reactant2Focus.addListener(() {
      if (reactant2Focus.hasFocus) {
        setState(() {
          lastFocusedReactant = 2;
        });
      }
    });
  }

  @override
  void dispose() {
    reactant1Controller.dispose();
    reactant2Controller.dispose();
    reactant1Focus.dispose();
    reactant2Focus.dispose();
    super.dispose();
  }

  void _handleElementSelected(String element) async {
    if (lastFocusedReactant == 1) {
      reactant1Controller.text = element;
    } else if (lastFocusedReactant == 2) {
      reactant2Controller.text = element;
    }

    await DBHelper.instance.add(
      reactant1Controller.text,
      reactant2Controller.text,
    );
  }

  void _openPeriodicTablePopup() {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: EdgeInsets.all(20),
        child: Container(
          width: double.maxFinite,
          height: 500,
          child: PeriodicTablePage(
            onElementSelected: (element) {
              _handleElementSelected(element);
              Navigator.of(dialogContext).pop();
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.science_sharp),
          tooltip: 'Open Periodic Table',
          onPressed: _openPeriodicTablePopup,
        ),
        title: Text('Alchemist'),
        backgroundColor: Colors.black12,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;

          return Row(
            children: [
              Container(
                width: splitRatio * maxWidth,
                color: Colors.black,
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reactants',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: reactant1Controller,
                      focusNode: reactant1Focus,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Reactant 1',
                        border: OutlineInputBorder(),
                        hintStyle: TextStyle(color: Colors.white54),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextField(
                      controller: reactant2Controller,
                      focusNode: reactant2Focus,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Reactant 2',
                        border: OutlineInputBorder(),
                        hintStyle: TextStyle(color: Colors.white54),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    splitRatio += details.delta.dx / maxWidth;
                    splitRatio = splitRatio.clamp(0.2, 0.8);
                  });
                },
                child: MouseRegion(
                  cursor: SystemMouseCursors.resizeLeftRight,
                  child: Container(
                    width: 4,
                    color: Colors.grey,
                    child: Center(
                      child: Container(
                        width: 4,
                        height: double.infinity,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  color: Colors.black87,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final data = await DBHelper.instance.getAll();
    setState(() {
      history = data;
    });
  }

  Future<void> clear() async {
    await DBHelper.instance.clear();
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('History'),
        actions: [
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: clear,
          ),
        ],
      ),
      body: history.isEmpty
          ? Center(child: Text('No data'))
          : ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, index) {
                final h = history[index];
                return ListTile(
                  title: Text('${h['r1']} + ${h['r2']}'),
                  subtitle: Text(h['time']),
                );
              },
            ),
    );
  }
}
