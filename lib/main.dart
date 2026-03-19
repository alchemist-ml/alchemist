import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:alchemist/periodic_table_page.dart';
import 'package:http/http.dart' as http;
import 'database.dart';
String _joinPath(String base, String name) =>
    '$base${Platform.pathSeparator}$name';
void main() {
  runApp(const App());
}
class ThemeNotifier extends ChangeNotifier {
  bool _isDark = true;
  bool get isDark => _isDark;
  void toggle() {
    _isDark = !_isDark;
    notifyListeners();
  }
}
final themeNotifier = ThemeNotifier();
class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}
class _AppState extends State<App> {
  @override
  void initState() {
    super.initState();
    themeNotifier.addListener(() => setState(() {}));
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Alchemist',
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      themeMode: themeNotifier.isDark ? ThemeMode.dark : ThemeMode.light,
      home: const Alchemist(),
    );
  }
  ThemeData _buildDarkTheme() => ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'RobotoMono',
        scaffoldBackgroundColor: const Color(0xFF111114),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF4FC3F7),
          secondary: Color(0xFF00E5A0),
          surface: Color(0xFF1C1C22),
        ),
      );
  ThemeData _buildLightTheme() => ThemeData(
        brightness: Brightness.light,
        fontFamily: 'RobotoMono',
        scaffoldBackgroundColor: const Color(0xFFF0F2F8),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF1565C0),
          secondary: Color(0xFF00796B),
          surface: Color(0xFFFFFFFF),
        ),
      );
}
enum ReactionMode { organic, inorganic }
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
class ReactionResult {
  final List<ChemicalInfo> reactants;
  final List<ChemicalInfo> products;
  final String equation;
  final String? imageBase64;
  ReactionResult({
    required this.reactants,
    required this.products,
    required this.equation,
    this.imageBase64,
  });
}
class PythonBackend {
  static Future<ChemicalInfo> getChemicalInfo(
      String query, String queryType) async {
    final response = await http.post(
      Uri.parse('http://localhost:5000/chem_info'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'query': query, 'query_type': queryType}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to get chemical info: ${response.statusCode}');
    }
    final data = jsonDecode(response.body);
    if (data.containsKey('error')) throw Exception(data['error']);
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
  static Future<List<ChemicalInfo>> getChemicalsInfo(
      List<String> formulas) async {
    List<ChemicalInfo> infos = [];
    for (String formula in formulas) {
      try {
        infos.add(await getChemicalInfo(formula, 'formula'));
      } catch (_) {
        infos.add(ChemicalInfo.fromFormula(formula));
      }
    }
    return infos;
  }
  static Future<ReactionResult> predictOrganicReaction(
      List<String> formulas) async {
    final reactantInfos = await getChemicalsInfo(formulas);
    final reactantSmiles =
        reactantInfos.map((c) => c.isomericSMILES).toList();
    final response = await http.post(
      Uri.parse('http://localhost:5000/predict'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'reactants': reactantSmiles, 'reagents': []}),
    );
    if (response.statusCode != 200) {
      throw Exception('Flask predict failed: ${response.statusCode}');
    }
    final data = jsonDecode(response.body);
    final reactionStr = data['reaction'] as String;
    final imageBase64 = data['image_base64'] as String?;
    final productSmiles = reactionStr.split('.');
    final productInfos = <ChemicalInfo>[];
    for (final smiles in productSmiles) {
      if (smiles.isNotEmpty) {
        try {
          productInfos.add(await getChemicalInfo(smiles, 'smiles'));
        } catch (_) {
          productInfos.add(ChemicalInfo.fromFormula('Unknown'));
        }
      }
    }
    return ReactionResult(
      reactants: reactantInfos,
      products: productInfos,
      equation:
          '${reactantInfos.map((c) => c.formula).join(' + ')} → ${productInfos.map((c) => c.formula).join(' + ')}',
      imageBase64: imageBase64,
    );
  }
  static Future<ReactionResult> predictInorganicReaction(
      List<String> formulas) async {
    final reactantInfos = await getChemicalsInfo(formulas);
    final result = await Process.run(
      'python',
      ['lib/futaba/inorganic.py', ...formulas],
      runInShell: true,
    );
    if (result.exitCode != 0) {
      throw Exception('Inorganic script error: ${result.stderr}');
    }
    final stdout = (result.stdout as String).trim();
    if (stdout.isEmpty) {
      throw Exception('Inorganic script returned no output.');
    }
    final data = jsonDecode(stdout) as Map<String, dynamic>;
    if (data.containsKey('error')) throw Exception(data['error']);
    final productFormulas = List<String>.from(data['products'] ?? []);
    final imageBase64 = data['image_base64'] as String?;
    final productInfos = <ChemicalInfo>[];
    for (final formula in productFormulas) {
      try {
        productInfos.add(await getChemicalInfo(formula, 'formula'));
      } catch (_) {
        productInfos.add(ChemicalInfo.fromFormula(formula));
      }
    }
    return ReactionResult(
      reactants: reactantInfos,
      products: productInfos,
      equation:
          '${reactantInfos.map((c) => c.formula).join(' + ')} → ${productInfos.map((c) => c.formula).join(' + ')}',
      imageBase64: imageBase64,
    );
  }
}
class Alchemist extends StatefulWidget {
  const Alchemist({super.key});
  @override
  State<Alchemist> createState() => _AlchemistState();
}
class _AlchemistState extends State<Alchemist>
    with SingleTickerProviderStateMixin {
  List<TextEditingController> controllers = [];
  List<FocusNode> focusNodes = [];
  Widget output = const SizedBox();
  int currentFocusedIndex = -1;
  bool isLoading = false;
  ReactionResult? lastReaction;
  ReactionMode _mode = ReactionMode.organic;
  final ChemStorage _storage = ChemStorage();
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  @override
  void initState() {
    super.initState();
    _addController();
    _addController();
    _storage.onRecentChanged = () {};
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation =
        Tween<double>(begin: 0.7, end: 1.0).animate(_pulseController);
    themeNotifier.addListener(() => setState(() {}));
  }
  @override
  void dispose() {
    for (final c in controllers) { c.dispose(); }
    for (final f in focusNodes) { f.dispose(); }
    _pulseController.dispose();
    super.dispose();
  }
  void _addController() {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    controllers.add(controller);
    focusNodes.add(focusNode);
    final index = controllers.length - 1;
    focusNode.addListener(() {
      if (focusNode.hasFocus) currentFocusedIndex = index;
    });
  }
  void addTextBox() => setState(_addController);
  void deleteTextBox(int index) {
    if (index < 0 || index >= controllers.length) return;
    controllers[index].dispose();
    focusNodes[index].dispose();
    setState(() {
      controllers.removeAt(index);
      focusNodes.removeAt(index);
      if (currentFocusedIndex >= controllers.length) {
        currentFocusedIndex =
            controllers.isNotEmpty ? controllers.length - 1 : -1;
      }
    });
  }
  void react() async {
    final formulas =
        controllers.map((c) => c.text).where((t) => t.isNotEmpty).toList();
    if (formulas.isEmpty) {
      setState(() {
        output = _buildErrorDisplay(
            [], 'Please enter at least one chemical formula');
      });
      return;
    }
    setState(() {
      isLoading = true;
      output = _buildLoadingDisplay(formulas);
    });
    try {
      final ReactionResult result;
      if (_mode == ReactionMode.organic) {
        result = await PythonBackend.predictOrganicReaction(formulas);
      } else {
        result = await PythonBackend.predictInorganicReaction(formulas);
      }
      if (_storage.workspacePath != null) {
        await _storage.saveReaction({
          'input_formulas': formulas,
          'equation': result.equation,
          'reactants': result.reactants
              .map((c) => {'name': c.name, 'formula': c.formula})
              .toList(),
          'products': result.products
              .map((c) => {'name': c.name, 'formula': c.formula})
              .toList(),
          'image_base64': result.imageBase64,
          'timestamp': DateTime.now().toIso8601String(),
          'mode': _mode.name,
        });
      }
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
  Future<void> _selectWorkspace() async {
    final selected = await _storage.selectWorkspace();
    if (selected && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Workspace selected')));
    }
  }
  Future<void> _openChemFile() async {
    final data = await _storage.openChemFile();
    if (data != null && mounted) _loadReactionFromData(data);
  }
  Future<void> _createChemFile() async {
    if (_storage.workspacePath == null) {
      _showWorkspaceRequiredDialog();
      return;
    }
    final controller = TextEditingController();
    final fileName = await showDialog<String>(
      context: context,
      builder: (context) => _styledDialog(
        title: 'Create New .chem File',
        content: _styledTextField(controller, 'e.g., my_reaction',
            helper: '.chem extension will be added'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Create')),
        ],
      ),
    );
    if (fileName == null || fileName.trim().isEmpty) return;
    final name = fileName.trim().endsWith('.chem')
        ? fileName.trim()
        : '${fileName.trim()}.chem';
    final filePath = _joinPath(_storage.workspacePath!, name);
    final file = File(filePath);
    if (await file.exists()) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('File $name already exists')));
      }
      return;
    }
    await file.writeAsString(jsonEncode({
      'input_formulas': [],
      'equation': '',
      'reactants': [],
      'products': [],
      'image_base64': null,
      'timestamp': DateTime.now().toIso8601String(),
    }));
    await _storage.loadReaction(filePath);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Created $name')));
    }
  }
  Future<void> _createFolder() async {
    if (_storage.workspacePath == null) {
      _showWorkspaceRequiredDialog();
      return;
    }
    final controller = TextEditingController();
    final folderName = await showDialog<String>(
      context: context,
      builder: (context) => _styledDialog(
        title: 'Create New Folder',
        content: _styledTextField(controller, 'Folder name'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Create')),
        ],
      ),
    );
    if (folderName == null || folderName.trim().isEmpty) return;
    final folderPath = _joinPath(_storage.workspacePath!, folderName.trim());
    final dir = Directory(folderPath);
    if (await dir.exists()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Folder $folderName already exists')));
      }
      return;
    }
    await dir.create();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Created folder $folderName')));
    }
  }
  void _showWorkspaceRequiredDialog() {
    showDialog(
      context: context,
      builder: (context) => _styledDialog(
        title: 'Workspace Required',
        content: const Text(
            'Please select a workspace first using File > Open Folder.',
            style: TextStyle(fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK')),
        ],
      ),
    );
  }
  Future<void> _showHistoryDialog() async {
    final recentList = await _storage.getRecentReactionsInfo();
    if (recentList.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('No recent reactions')));
      }
      return;
    }
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surfaceColor,
        title: Text('Recent Reactions',
            style: TextStyle(color: _primaryTextColor)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: recentList.length,
            itemBuilder: (context, index) {
              final item = recentList[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.amber[700],
                  child: Text('${index + 1}',
                      style: const TextStyle(color: Colors.white)),
                ),
                title: Text(item['equation'],
                    style: TextStyle(color: _primaryTextColor, fontSize: 13)),
                subtitle: Text(
                  'Reactants: ${(item['inputFormulas'] as List).join(' + ')}',
                  style: TextStyle(color: _secondaryTextColor, fontSize: 12),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final fullData = await _storage.loadReaction(item['path']);
                  if (fullData != null && mounted) {
                    _loadReactionFromData(fullData);
                  }
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }
  void _loadReactionFromData(Map<String, dynamic> data) {
    for (var c in controllers) { c.dispose(); }
    for (var f in focusNodes) { f.dispose(); }
    controllers.clear();
    focusNodes.clear();
    final inputFormulas = data['input_formulas'] as List?;
    if (inputFormulas != null) {
      for (var formula in inputFormulas) {
        final controller = TextEditingController(text: formula);
        final focusNode = FocusNode();
        controllers.add(controller);
        focusNodes.add(focusNode);
      }
    }
    if (controllers.isEmpty) {
      _addController();
      _addController();
    }
    final reactants = (data['reactants'] as List)
        .map((r) => ChemicalInfo(
              name: r['name'],
              formula: r['formula'],
              iupacName: '',
              synonyms: [],
              molecularWeight: '',
              canonicalSMILES: '',
              isomericSMILES: '',
            ))
        .toList();
    final products = (data['products'] as List)
        .map((p) => ChemicalInfo(
              name: p['name'],
              formula: p['formula'],
              iupacName: '',
              synonyms: [],
              molecularWeight: '',
              canonicalSMILES: '',
              isomericSMILES: '',
            ))
        .toList();
    setState(() {
      lastReaction = ReactionResult(
        reactants: reactants,
        products: products,
        equation: data['equation'] ?? '',
        imageBase64: data['image_base64'],
      );
      output = _buildChemistryDisplay(lastReaction!);
    });
  }
  bool get _isDark => themeNotifier.isDark;
  Color get _scaffoldBg =>
      _isDark ? const Color(0xFF111114) : const Color(0xFFF0F2F8);
  Color get _panelBg =>
      _isDark ? const Color(0xFF1C1C22) : const Color(0xFFFFFFFF);
  Color get _appBarBg =>
      _isDark ? const Color(0xFF0D0D10) : const Color(0xFFE8EAF2);
  Color get _primaryTextColor => _isDark ? Colors.white : const Color(0xFF1A1A2E);
  Color get _secondaryTextColor =>
      _isDark ? Colors.grey.shade400 : Colors.grey.shade600;
  Color get _surfaceColor =>
      _isDark ? const Color(0xFF1C1C22) : const Color(0xFFFFFFFF);
  Color get _inputFillColor =>
      _isDark ? const Color(0xFF2A2A32) : const Color(0xFFF5F5FF);
  Color get _borderColor =>
      _isDark ? const Color(0xFF2E2E40) : const Color(0xFFCFD3F0);
  Color get _accentBlue =>
      _isDark ? const Color(0xFF4FC3F7) : const Color(0xFF1565C0);
  Color get _accentGreen =>
      _isDark ? const Color(0xFF00E5A0) : const Color(0xFF00796B);
  Widget _styledDialog(
      {required String title,
      required Widget content,
      required List<Widget> actions}) {
    return AlertDialog(
      backgroundColor: _surfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(title,
          style:
              TextStyle(color: _primaryTextColor, fontWeight: FontWeight.bold)),
      content: content,
      actions: actions,
    );
  }
  Widget _styledTextField(TextEditingController ctrl, String hint,
      {String? helper}) {
    return TextField(
      controller: ctrl,
      style: TextStyle(color: _primaryTextColor, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        helperText: helper,
        hintStyle: TextStyle(color: _secondaryTextColor),
        helperStyle: TextStyle(color: _secondaryTextColor, fontSize: 11),
        enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: _borderColor),
            borderRadius: BorderRadius.circular(8)),
        focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: _accentBlue, width: 2),
            borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
  Widget _buildLoadingDisplay(List<String> formulas) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FadeTransition(
            opacity: _pulseAnimation,
            child: Text(
              _mode == ReactionMode.organic ? 'Organic' : 'Inorganic',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: _mode == ReactionMode.organic ? _accentGreen : _accentBlue,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 200,
            child: LinearProgressIndicator(
              color: _mode == ReactionMode.organic ? _accentGreen : _accentBlue,
              backgroundColor: _borderColor,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Analyzing: ${formulas.join(' + ')}',
            style: TextStyle(color: _primaryTextColor, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            _mode == ReactionMode.organic
                ? 'Running organic prediction via Flask...'
                : 'Running inorganic algorithm...',
            style: TextStyle(color: _secondaryTextColor, fontSize: 13),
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
          Align(
            alignment: Alignment.centerRight,
            child: _modeBadge(_mode),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < result.reactants.length; i++) ...[
            _buildChemicalCard(
                title: 'Reactant ${i + 1}', chemical: result.reactants[i]),
            if (i < result.reactants.length - 1) const SizedBox(height: 16),
          ],
          if (result.reactants.isNotEmpty) const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: _panelBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: _mode == ReactionMode.organic
                      ? _accentGreen
                      : _accentBlue,
                  width: 2),
              boxShadow: [
                BoxShadow(
                  color: (_mode == ReactionMode.organic
                          ? _accentGreen
                          : _accentBlue)
                      .withValues(alpha: 0.15),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Text(
                result.equation,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _primaryTextColor,
                  letterSpacing: 1.0,
                  fontFamily: 'Times New Roman',
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          if (result.imageBase64 != null && result.imageBase64!.isNotEmpty)
            _buildReactionImage(result.imageBase64!),
          const SizedBox(height: 24),
          for (int i = 0; i < result.products.length; i++) ...[
            _buildChemicalCard(
                title: 'Product ${i + 1}', chemical: result.products[i]),
            if (i < result.products.length - 1) const SizedBox(height: 16),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _panelBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _borderColor),
            ),
            child: Text(
              '${result.reactants.length} reactant(s) → ${result.products.length} product(s)  •  mode: ${_mode.name}',
              style: TextStyle(color: _secondaryTextColor, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildReactionImage(String imageBase64) {
    try {
      final imageBytes = base64Decode(imageBase64);
      return Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(top: 16),
        decoration: BoxDecoration(
          color: _panelBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _accentGreen.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reaction Visualization',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _accentGreen)),
            const SizedBox(height: 12),
            Center(
                child:
                    Image.memory(imageBytes, fit: BoxFit.contain, height: 280)),
          ],
        ),
      );
    } catch (_) {
      return const SizedBox();
    }
  }
  Widget _buildChemicalCard(
      {required String title, required ChemicalInfo chemical}) {
    final accent = _mode == ReactionMode.organic ? _accentGreen : _accentBlue;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _panelBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(title,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: accent,
                        letterSpacing: 1.4)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPropertyRow('Name:', chemical.name),
                    _buildPropertyRow('Formula:', chemical.formula),
                    _buildPropertyRow('IUPAC name:', chemical.iupacName),
                    _buildPropertyRow(
                        'Synonyms:',
                        chemical.synonyms.isNotEmpty
                            ? chemical.synonyms
                                .map((s) => "'$s'")
                                .join(', ')
                            : 'None available'),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPropertyRow('Molecular wt.:', chemical.molecularWeight),
                    _buildPropertyRow(
                        'Canonical SMILES:', chemical.canonicalSMILES),
                    _buildPropertyRow(
                        'Isomeric SMILES:', chemical.isomericSMILES),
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
            child: Text(label,
                style: TextStyle(
                    color: _secondaryTextColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    color: _primaryTextColor,
                    fontSize: 13,
                    fontFamily: 'RobotoMono')),
          ),
        ],
      ),
    );
  }
  Widget _buildErrorDisplay(List<String> formulas, String error) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.shade900.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.red.shade700, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Error Processing Reaction',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade300)),
          const SizedBox(height: 12),
          if (formulas.isNotEmpty)
            Text('Input: ${formulas.join(' + ')}',
                style: TextStyle(color: _primaryTextColor, fontSize: 13)),
          const SizedBox(height: 8),
          Text(error,
              style: TextStyle(color: Colors.red.shade300, fontSize: 13)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: react,
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade800,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8))),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
  Widget _modeBadge(ReactionMode mode) {
    final isOrganic = mode == ReactionMode.organic;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: (isOrganic ? _accentGreen : _accentBlue).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isOrganic ? _accentGreen : _accentBlue,
            width: 1),
      ),
      child: Text(
        isOrganic ? 'Organic' : 'Inorganic',
        style: TextStyle(
          color: isOrganic ? _accentGreen : _accentBlue,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _scaffoldBg,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Row(
          children: [
            _buildLeftPanel(),
            _buildRightPanel(),
          ],
        ),
      ),
    );
  }
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _appBarBg,
      toolbarHeight: 48,
      elevation: 0,
      title: Row(
        children: [
          Text(
            'Alchemist',
            style: TextStyle(
              color: _primaryTextColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(width: 24),
          _divider(),
          const SizedBox(width: 24),
          _menuButton('File', [
          _menuItem('Open File', () => _openChemFile()),
            _menuItem('Open Folder', () => _selectWorkspace()),
            _menuItem('Create File', () => _createChemFile()),
            _menuItem('Create Folder', () => _createFolder()),
          ]),
          const SizedBox(width: 4),
          _appBarTextButton('History', _showHistoryDialog),
          const SizedBox(width: 4),
          _appBarTextButton('Periodic Table', () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PeriodicTablePage(
                  onElementSelected: (symbol) {
                    final idx = currentFocusedIndex != -1 &&
                            currentFocusedIndex < controllers.length
                        ? currentFocusedIndex
                        : controllers.length - 1;
                    if (idx >= 0) {
                      controllers[idx].text = symbol;
                      focusNodes[idx].requestFocus();
                    }
                  },
                ),
              ),
            );
          }),
          const Spacer(),
          _themeToggleButton(),
        ],
      ),
    );
  }
  Widget _divider() {
    return Container(
        width: 1, height: 20, color: _borderColor.withValues(alpha: 0.6));
  }
  Widget _appBarTextButton(String label, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: _primaryTextColor,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      child: Text(label, style: TextStyle(color: _primaryTextColor, fontSize: 13)),
    );
  }
  PopupMenuItem<VoidCallback> _menuItem(String label, VoidCallback action) {
    return PopupMenuItem<VoidCallback>(
      value: action,
      child: Text(label, style: TextStyle(color: _primaryTextColor, fontSize: 13)),
    );
  }
  Widget _menuButton(String label, List<PopupMenuItem<VoidCallback>> items) {
    return PopupMenuButton<VoidCallback>(
      onSelected: (fn) => fn(),
      offset: const Offset(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      color: _surfaceColor,
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(color: _primaryTextColor, fontSize: 13)),
            const SizedBox(width: 4),
            Text('▾',
                style: TextStyle(color: _secondaryTextColor, fontSize: 13)),
          ],
        ),
      ),
      itemBuilder: (_) => items,
    );
  }
  Widget _themeToggleButton() {
    return GestureDetector(
      onTap: () => themeNotifier.toggle(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: 68,
        height: 32,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: _isDark ? const Color(0xFF2A2A40) : const Color(0xFFDDE3FF),
          border: Border.all(
              color: _isDark ? const Color(0xFF4FC3F7) : const Color(0xFF1565C0),
              width: 1.5),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 7,
              child: Text('🌙',
                  style: TextStyle(
                      fontSize: 12,
                      color: _isDark ? const Color(0xFF4FC3F7) : Colors.grey.shade400)),
            ),
            Positioned(
              right: 7,
              child: Text('☀️',
                  style: TextStyle(
                      fontSize: 12,
                      color: _isDark ? Colors.grey.shade600 : const Color(0xFF1565C0))),
            ),
            AnimatedAlign(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment:
                  _isDark ? Alignment.centerLeft : Alignment.centerRight,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isDark
                      ? const Color(0xFF4FC3F7)
                      : const Color(0xFF1565C0),
                  boxShadow: [
                    BoxShadow(
                      color: (_isDark
                              ? const Color(0xFF4FC3F7)
                              : const Color(0xFF1565C0))
                          .withValues(alpha: 0.4),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildLeftPanel() {
    return Container(
      width: 280,
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _panelBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _isDark ? 0.3 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Chemical Input',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: _primaryTextColor,
                  letterSpacing: 0.5)),
          const SizedBox(height: 16),
          _buildModeSelector(),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: controllers.length,
              itemBuilder: (context, index) => _buildInputBox(index),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: addTextBox,
              style: OutlinedButton.styleFrom(
                foregroundColor: _accentBlue,
                side: BorderSide(color: _accentBlue.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: const Text('Add Reactant', style: TextStyle(fontSize: 13)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : react,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _mode == ReactionMode.organic
                      ? _accentGreen
                      : _accentBlue,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      (_mode == ReactionMode.organic ? _accentGreen : _accentBlue)
                          .withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  elevation: 4,
                  shadowColor: (_mode == ReactionMode.organic
                          ? _accentGreen
                          : _accentBlue)
                      .withValues(alpha: 0.5),
                ),
                icon: isLoading
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const SizedBox.shrink(),
                label: Text(isLoading ? 'Processing...' : 'React',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildModeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: _isDark ? const Color(0xFF111114) : const Color(0xFFF0F2F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: [
          _modeTab(
            label: 'Organic',
            mode: ReactionMode.organic,
            accentColor: _accentGreen,
          ),
          _modeTab(
            label: 'Inorganic',
            mode: ReactionMode.inorganic,
            accentColor: _accentBlue,
          ),
        ],
      ),
    );
  }
  Widget _modeTab({
    required String label,
    required ReactionMode mode,
    required Color accentColor,
  }) {
    final selected = _mode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _mode = mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? accentColor.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            border: selected
                ? Border.all(color: accentColor, width: 1.5)
                : Border.all(color: Colors.transparent),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: selected ? accentColor : _secondaryTextColor,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildRightPanel() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(top: 10, right: 10, bottom: 10),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _scaffoldBg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: output,
      ),
    );
  }
  Widget _buildInputBox(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (_mode == ReactionMode.organic ? _accentGreen : _accentBlue)
                  .withValues(alpha: 0.15),
            ),
            child: Text('${index + 1}',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _mode == ReactionMode.organic
                        ? _accentGreen
                        : _accentBlue)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controllers[index],
              focusNode: focusNodes[index],
              enabled: !isLoading,
              style: TextStyle(
                  color: _primaryTextColor,
                  fontSize: 13,
                  fontFamily: 'RobotoMono'),
              decoration: InputDecoration(
                hintText: 'Formula...',
                hintStyle:
                    TextStyle(color: _secondaryTextColor, fontSize: 13),
                filled: true,
                fillColor: _inputFillColor,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(9),
                    borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: BorderSide(
                      color: _mode == ReactionMode.organic
                          ? _accentGreen
                          : _accentBlue,
                      width: 1.8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ),
          if (controllers.length > 2) ...[
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => deleteTextBox(index),
              child: Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.shade900.withValues(alpha: 0.2),
                ),
                child: Text('✕',
                    style: TextStyle(fontSize: 11, color: Colors.red.shade400)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}