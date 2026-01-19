import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:alchemist/Periodic_table_page.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Alchemist',
      theme: ThemeData(
        fontFamily: 'RobotoMono',
        primaryColor: Colors.blue[900],
      ),
      home: const Alchemist(),
    );
  }
}

class ChemicalInfo {
  final String name;
  final String formula;
  final String iupacName;
  final List<String> synonyms;
  final String molecularWeight;
  final String canonicalSMILES;
  final String isomericSMILES;

  ChemicalInfo({
    required this.name,
    required this.formula,
    required this.iupacName,
    required this.synonyms,
    required this.molecularWeight,
    required this.canonicalSMILES,
    required this.isomericSMILES,
  });

  factory ChemicalInfo.fromRawText(String rawText) {
    final lines = rawText.split('\n');
    String name = '';
    String formula = '';
    String iupacName = '';
    List<String> synonyms = [];
    String molecularWeight = '';
    String canonicalSMILES = '';
    String isomericSMILES = '';

    for (String line in lines) {
      if (line.startsWith('Name:')) {
        name = line.substring(5).trim();
      } else if (line.startsWith('Formula:')) {
        formula = line.substring(8).trim();
      } else if (line.contains('IUPAC')) {
        iupacName = line.split(':').last.trim();
      } else if (line.contains('Synonyms:')) {
        final synLine = line.split(':').last.trim();
        synonyms = synLine
            .replaceAll('[', '')
            .replaceAll(']', '')
            .replaceAll("'", '')
            .split(', ')
            .where((s) => s.isNotEmpty)
            .toList();
      } else if (line.contains('Molecular wt.:')) {
        molecularWeight = line.split(':').last.trim();
      } else if (line.contains('Canonical SMILES:')) {
        canonicalSMILES = line.split(':').last.trim();
      } else if (line.contains('Isomeric SMILES:')) {
        isomericSMILES = line.split(':').last.trim();
      }
    }

    return ChemicalInfo(
      name: name,
      formula: formula,
      iupacName: iupacName,
      synonyms: synonyms,
      molecularWeight: molecularWeight,
      canonicalSMILES: canonicalSMILES,
      isomericSMILES: isomericSMILES,
    );
  }

  factory ChemicalInfo.fromFormula(String formula) {
    final cleanFormula = formula.trim();
    return ChemicalInfo(
      name: cleanFormula.toUpperCase(),
      formula: cleanFormula,
      iupacName: 'iupac_name_for_$cleanFormula',
      synonyms: ['Synonym_1_$cleanFormula', 'Synonym_2_$cleanFormula'],
      molecularWeight: '${(cleanFormula.length * 15).toDouble()}.00',
      canonicalSMILES: 'CCO',
      isomericSMILES: 'CCO',
    );
  }
}

class PythonBackend {
  static Future<ChemicalInfo> getChemicalInfo(String query, String queryType) async {
    final response = await http.post(
      Uri.parse('http://localhost:5000/chem_info'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'query': query, 'query_type': queryType}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to get chemical info: ${response.statusCode}');
    }
    final data = jsonDecode(response.body);
    if (data.containsKey('error')) {
      throw Exception(data['error']);
    }
    return ChemicalInfo(
      name: data['name'],
      formula: data['formula'],
      iupacName: data['iupac_name'],
      synonyms: List<String>.from(data['synonyms']),
      molecularWeight: data['weight'],
      canonicalSMILES: data['cano_smiles'],
      isomericSMILES: data['iso_smiles'],
    );
  }
  
  static Future<List<ChemicalInfo>> getChemicalsInfo(List<String> formulas) async {
    List<ChemicalInfo> infos = [];
    for (String formula in formulas) {
      try {
        final info = await getChemicalInfo(formula, 'formula');
        infos.add(info);
      } catch (e) {
        infos.add(ChemicalInfo.fromFormula(formula));
      }
    }
    return infos;
  }
  
  static Future<ReactionResult> predictReaction(List<String> formulas) async {
    final reactantInfos = await getChemicalsInfo(formulas);
    
    final reactantSmiles = reactantInfos.map((c) => c.isomericSMILES).toList();
    
    final response = await http.post(
      Uri.parse('http://localhost:5000/predict'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'reactants': reactantSmiles, 'reagents': []}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to predict reaction: ${response.statusCode}');
    }
    final data = jsonDecode(response.body);
    final reactionStr = data['reaction'];
    
    final productSmiles = reactionStr.split('.');
    final productInfos = <ChemicalInfo>[];
    for (final smiles in productSmiles) {
      if (smiles.isNotEmpty) {
        try {
          final info = await getChemicalInfo(smiles, 'smiles');
          productInfos.add(info);
        } catch (e) {
          productInfos.add(ChemicalInfo.fromFormula('Unknown'));
        }
      }
    }
    
    final reactantFormulas = reactantInfos.map((c) => c.formula).join(' + ');
    final productFormulas = productInfos.map((c) => c.formula).join(' + ');
    final equation = '$reactantFormulas → $productFormulas';
    
    return ReactionResult(
      reactants: reactantInfos,
      products: productInfos,
      equation: equation,
    );
  }
}

class ReactionResult {
  final List<ChemicalInfo> reactants;
  final List<ChemicalInfo> products;
  final String equation;

  ReactionResult({
    required this.reactants,
    required this.products,
    required this.equation,
  });
}

class Alchemist extends StatefulWidget {
  const Alchemist({super.key});

  @override
  State<Alchemist> createState() => _AlchemistState();
}

class _AlchemistState extends State<Alchemist> {
  List<TextEditingController> controllers = [];
  List<FocusNode> focusNodes = [];
  Widget output = const SizedBox();
  int currentFocusedIndex = -1;
  bool isLoading = false;
  ReactionResult? lastReaction;

  @override
  void initState() {
    super.initState();
    _addController();
    _addController();
  }

  void _addController() {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    controllers.add(controller);
    focusNodes.add(focusNode);
    final index = controllers.length - 1;
    focusNode.addListener(() {
      if (focusNode.hasFocus) {
        currentFocusedIndex = index;
      }
    });
  }

  void addTextBox() {
    setState(() {
      _addController();
    });
  }

  void deleteTextBox(int index) {
    if (index >= 0 && index < controllers.length) {
      controllers[index].dispose();
      focusNodes[index].dispose();
      setState(() {
        controllers.removeAt(index);
        focusNodes.removeAt(index);
        if (currentFocusedIndex >= controllers.length) {
          currentFocusedIndex = controllers.isNotEmpty ? controllers.length - 1 : -1;
        }
      });
    }
  }

  void react() async {
    List<String> formulas = controllers
        .map((c) => c.text)
        .where((t) => t.isNotEmpty)
        .toList();
    
    if (formulas.isEmpty) {
      setState(() {
        output = _buildErrorDisplay([], 'Please enter at least one chemical formula');
      });
      return;
    }

    setState(() {
      isLoading = true;
      output = _buildLoadingDisplay(formulas);
    });

    try {
      final result = await PythonBackend.predictReaction(formulas);
      
      setState(() {
        isLoading = false;
        lastReaction = result;
        output = _buildChemistryDisplay(result);
      });
      
    } catch (e) {
      setState(() {
        isLoading = false;
        output = _buildErrorDisplay(formulas, e.toString());
      });
    }
  }

  Widget _buildLoadingDisplay(List<String> formulas) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: Colors.blue,
            strokeWidth: 3,
          ),
          const SizedBox(height: 20),
          Text(
            'Analyzing reaction: ${formulas.join(' + ')}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Using Python backend...',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChemistryDisplay(ReactionResult result) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          
          for (int i = 0; i < result.reactants.length; i++) ...[
            _buildChemicalCard(
              title: "Reactant ${i + 1}",
              chemical: result.reactants[i],
            ),
            if (i < result.reactants.length - 1) const SizedBox(height: 24),
          ],
          
          if (result.reactants.isNotEmpty) const SizedBox(height: 32),
          
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[700]!, width: 2),
            ),
            child: Center(
              child: Text(
                result.equation,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Times New Roman',
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          for (int i = 0; i < result.products.length; i++) ...[
            _buildChemicalCard(
              title: "Product ${i + 1}",
              chemical: result.products[i],
            ),
            if (i < result.products.length - 1) const SizedBox(height: 24),
          ],
          
          const SizedBox(height: 20),
          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.info, color: Colors.blue, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Reaction predicted for ${result.reactants.length} reactant(s) → ${result.products.length} product(s)',
                    style: TextStyle(
                      color: Colors.grey[300],
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChemicalCard({
    required String title,
    required ChemicalInfo chemical,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[800]!, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue[300],
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPropertyRow("Name:", chemical.name),
                    _buildPropertyRow("Formula:", chemical.formula),
                    _buildPropertyRow("IUPAC name:", chemical.iupacName),
                    _buildPropertyRow(
                      "Synonyms:", 
                      chemical.synonyms.isNotEmpty 
                          ? chemical.synonyms.map((s) => "'$s'").join(', ')
                          : 'None available',
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 20),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPropertyRow("Molecular wt.:", chemical.molecularWeight),
                    _buildPropertyRow("Canonical SMILES:", chemical.canonicalSMILES),
                    _buildPropertyRow("Isomeric SMILES:", chemical.isomericSMILES),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: 'RobotoMono',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorDisplay(List<String> formulas, String error) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red[900]!.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Error Processing Reaction",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red[200],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Input: ${formulas.join(' + ')}",
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            "Error: $error",
            style: TextStyle(color: Colors.red[300]),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: react,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[800],
              foregroundColor: Colors.white,
            ),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    for (final f in focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF222123),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0a0a0a),
        toolbarHeight: 40,
        title: Row(
          children: [
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontSize: 14),
              ),
              child: const Text('File'),
            ),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontSize: 14),
              ),
              child: const Text('History'),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PeriodicTablePage(
                      onElementSelected: (symbol) {
                        if (currentFocusedIndex != -1 && currentFocusedIndex < controllers.length) {
                          controllers[currentFocusedIndex].text = symbol;
                          focusNodes[currentFocusedIndex].requestFocus();
                        } else if (controllers.isNotEmpty) {
                          controllers.last.text = symbol;
                          focusNodes.last.requestFocus();
                        }
                      },
                    ),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontSize: 14),
              ),
              child: const Text('Periodic Table'),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Row(
          children: [
            Container(
              width: 300,
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1a1a1a),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blue[800]!, width: 1),
              ),
              child: Column(
                children: [
                  Text(
                    'Chemical Input',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[200],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Expanded(
                    child: ListView.builder(
                      itemCount: controllers.length,
                      itemBuilder: (context, index) {
                        return _buildInputBox(index);
                      },
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: addTextBox,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[900],
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Reactant'),
                      ),
                      
                      const SizedBox(height: 10),
                      
                      ElevatedButton.icon(
                        onPressed: react,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[800],
                          foregroundColor: Colors.white,
                        ),
                        icon: isLoading 
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.play_arrow, size: 18),
                        label: isLoading 
                            ? const Text('Processing...')
                            : const Text('React'),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 10),
                ],
              ),
            ),
            
            Expanded(
              child: Container(
                color: const Color(0xFF222123),
                padding: const EdgeInsets.all(16),
                child: output,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBox(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controllers[index],
              focusNode: focusNodes[index],
              enabled: !isLoading,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: 'RobotoMono',
              ),
              decoration: InputDecoration(
                hintText: 'Chemical formula...',
                hintStyle: TextStyle(color: Colors.grey[500]),
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.blue[500]!, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (controllers.length > 2)
            IconButton(
              onPressed: () => deleteTextBox(index),
              icon: Icon(
                Icons.delete,
                color: Colors.red[400],
                size: 20,
              ),
            ),
        ],
      ),
    );
  }
}