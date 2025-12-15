import 'package:flutter/material.dart';
import 'package:alchemist/Periodic_table_page.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Alchemist',
      home: Alchemist(),
    );
  }
}

class Alchemist extends StatefulWidget {
  const Alchemist({super.key});

  @override
  State<Alchemist> createState() => _AlchemistState();
}

class _AlchemistState extends State<Alchemist> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF222123),
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 14, 14, 14),
        toolbarHeight: 40.0,
        leadingWidth: 500,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text('File'),
            ),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text('History'),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PeriodicTablePage(
                      onElementSelected: (symbol) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Selected $symbol')),
                        );
                      },
                    ),
                  ),
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text('Periodic table'),
            ),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text('Mode'),
            ),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text('Search'),
            ),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text('Help'),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Row(
          children: [
            LeftPanel(),
            Expanded(child: WorkSpace()),
          ],
        ),
      ),
    );
  }
}

//Left Panel
class LeftPanel extends StatefulWidget {
  const LeftPanel({super.key});

  @override
  State<LeftPanel> createState() => _LeftPanelState();
}

class _LeftPanelState extends State<LeftPanel> {
  final List<TextEditingController> controllers = [];

  void _addTextBox() {
    setState(() {
      controllers.add(TextEditingController());
    });
  }

  @override
  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      margin: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: Color(0xFF171617),
        border: Border.all(color: Color(0xFF413D45), width: 1.0),
        borderRadius: BorderRadius.circular(24.0),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFCBB5FF),
                    foregroundColor: Color(0xFF271350),
                  ),
                  onPressed: _addTextBox,
                  child: const Text('Formula  +'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFCBB5FF),
                    foregroundColor: Color(0xFF271350),
                  ),
                  onPressed: _addTextBox,
                  child: const Text('Name  +'),
                ),
              ),
            ],
          ),

          Expanded(
            child: ListView.builder(
              itemCount: controllers.length,
              itemBuilder: (context, index) {
                return TextBox(
                  controller: controllers[index],
                  onDelete: () {
                    setState(() {
                      controllers[index].dispose();
                      controllers.removeAt(index);
                    });
                  },
                );
              },
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFCBB5FF),
                    foregroundColor: Color(0xFF271350),
                  ),
                  onPressed: () {},
                  child: const Text('React'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Workspace
class WorkSpace extends StatefulWidget {
  const WorkSpace({super.key});

  @override
  State<WorkSpace> createState() => _WorkSpaceState();
}

class _WorkSpaceState extends State<WorkSpace> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Color(0xFF222123),
      child: SingleChildScrollView(padding: EdgeInsets.all(4.0)),
    );
  }
}

// textbox
class TextBox extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onDelete;

  const TextBox({super.key, required this.controller, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              style: TextStyle(color: Colors.white),
              cursorColor: Colors.white,
              decoration: InputDecoration(
                hintText: 'Reactant',
                hintStyle: TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Color(0xFF4A4A4A),

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: Color(0xFF949199),
                    width: 1,
                  ),
                ),

                disabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF949199), width: 1.0),
                ),

                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFC5B1E3), width: 2.0),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.remove_circle_outline,
              color: Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }
}
