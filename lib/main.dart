import 'package:flutter/material.dart';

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
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        toolbarHeight: 40.0,
        leadingWidth: 300,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(onPressed: null, icon: const Icon(Icons.search)),
            IconButton(onPressed: null, icon: const Icon(Icons.history)),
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
        color: Colors.blueGrey,
        border: Border.all(color: Colors.black, width: 1.0),
        borderRadius: BorderRadius.circular(4.0),
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: controllers.length,
              itemBuilder: (context, index) {
                return TextBox(
                  controller: controllers[index],
                  hint: 'TextBox ${index + 1}',
                );
              },
            ),
          ),

          Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(4.0),
                child: ElevatedButton(
                  onPressed: _addTextBox,
                  child: const Text('Formula  +'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(4.0),
                child: ElevatedButton(
                  onPressed: _addTextBox,
                  child: const Text('Name  +'),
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
    return const Placeholder();
  }
}

// textbox
class TextBox extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const TextBox({super.key, required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.amber,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
