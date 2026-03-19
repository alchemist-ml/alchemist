import 'package:flutter/material.dart';

class PeriodicTablePage extends StatefulWidget {
  final Function(String) onElementSelected;

  const PeriodicTablePage({Key? key, required this.onElementSelected})
      : super(key: key);

  @override
  State<PeriodicTablePage> createState() => _PeriodicTablePageState();
}

class _PeriodicTablePageState extends State<PeriodicTablePage>
    with TickerProviderStateMixin {
  bool _showLanthanides = false;
  bool _showActinides = false;
  String? _hovered;
  late AnimationController _lanthController;
  late AnimationController _actController;
  late Animation<double> _lanthAnim;
  late Animation<double> _actAnim;

  // cell size — slightly smaller than 75 but bigger than the scaled versions
  static const double _cs = 76.0;
  static const double _margin = 2.0;

  static const Map<String, Map<String, dynamic>> _elementData = {
    'H':  {'n': 1,   'name': 'Hydrogen'},
    'He': {'n': 2,   'name': 'Helium'},
    'Li': {'n': 3,   'name': 'Lithium'},
    'Be': {'n': 4,   'name': 'Beryllium'},
    'B':  {'n': 5,   'name': 'Boron'},
    'C':  {'n': 6,   'name': 'Carbon'},
    'N':  {'n': 7,   'name': 'Nitrogen'},
    'O':  {'n': 8,   'name': 'Oxygen'},
    'F':  {'n': 9,   'name': 'Fluorine'},
    'Ne': {'n': 10,  'name': 'Neon'},
    'Na': {'n': 11,  'name': 'Sodium'},
    'Mg': {'n': 12,  'name': 'Magnesium'},
    'Al': {'n': 13,  'name': 'Aluminum'},
    'Si': {'n': 14,  'name': 'Silicon'},
    'P':  {'n': 15,  'name': 'Phosphorus'},
    'S':  {'n': 16,  'name': 'Sulfur'},
    'Cl': {'n': 17,  'name': 'Chlorine'},
    'Ar': {'n': 18,  'name': 'Argon'},
    'K':  {'n': 19,  'name': 'Potassium'},
    'Ca': {'n': 20,  'name': 'Calcium'},
    'Sc': {'n': 21,  'name': 'Scandium'},
    'Ti': {'n': 22,  'name': 'Titanium'},
    'V':  {'n': 23,  'name': 'Vanadium'},
    'Cr': {'n': 24,  'name': 'Chromium'},
    'Mn': {'n': 25,  'name': 'Manganese'},
    'Fe': {'n': 26,  'name': 'Iron'},
    'Co': {'n': 27,  'name': 'Cobalt'},
    'Ni': {'n': 28,  'name': 'Nickel'},
    'Cu': {'n': 29,  'name': 'Copper'},
    'Zn': {'n': 30,  'name': 'Zinc'},
    'Ga': {'n': 31,  'name': 'Gallium'},
    'Ge': {'n': 32,  'name': 'Germanium'},
    'As': {'n': 33,  'name': 'Arsenic'},
    'Se': {'n': 34,  'name': 'Selenium'},
    'Br': {'n': 35,  'name': 'Bromine'},
    'Kr': {'n': 36,  'name': 'Krypton'},
    'Rb': {'n': 37,  'name': 'Rubidium'},
    'Sr': {'n': 38,  'name': 'Strontium'},
    'Y':  {'n': 39,  'name': 'Yttrium'},
    'Zr': {'n': 40,  'name': 'Zirconium'},
    'Nb': {'n': 41,  'name': 'Niobium'},
    'Mo': {'n': 42,  'name': 'Molybdenum'},
    'Tc': {'n': 43,  'name': 'Technetium'},
    'Ru': {'n': 44,  'name': 'Ruthenium'},
    'Rh': {'n': 45,  'name': 'Rhodium'},
    'Pd': {'n': 46,  'name': 'Palladium'},
    'Ag': {'n': 47,  'name': 'Silver'},
    'Cd': {'n': 48,  'name': 'Cadmium'},
    'In': {'n': 49,  'name': 'Indium'},
    'Sn': {'n': 50,  'name': 'Tin'},
    'Sb': {'n': 51,  'name': 'Antimony'},
    'Te': {'n': 52,  'name': 'Tellurium'},
    'I':  {'n': 53,  'name': 'Iodine'},
    'Xe': {'n': 54,  'name': 'Xenon'},
    'Cs': {'n': 55,  'name': 'Cesium'},
    'Ba': {'n': 56,  'name': 'Barium'},
    'La': {'n': 57,  'name': 'Lanthanum'},
    'Ce': {'n': 58,  'name': 'Cerium'},
    'Pr': {'n': 59,  'name': 'Praseodymium'},
    'Nd': {'n': 60,  'name': 'Neodymium'},
    'Pm': {'n': 61,  'name': 'Promethium'},
    'Sm': {'n': 62,  'name': 'Samarium'},
    'Eu': {'n': 63,  'name': 'Europium'},
    'Gd': {'n': 64,  'name': 'Gadolinium'},
    'Tb': {'n': 65,  'name': 'Terbium'},
    'Dy': {'n': 66,  'name': 'Dysprosium'},
    'Ho': {'n': 67,  'name': 'Holmium'},
    'Er': {'n': 68,  'name': 'Erbium'},
    'Tm': {'n': 69,  'name': 'Thulium'},
    'Yb': {'n': 70,  'name': 'Ytterbium'},
    'Lu': {'n': 71,  'name': 'Lutetium'},
    'Hf': {'n': 72,  'name': 'Hafnium'},
    'Ta': {'n': 73,  'name': 'Tantalum'},
    'W':  {'n': 74,  'name': 'Tungsten'},
    'Re': {'n': 75,  'name': 'Rhenium'},
    'Os': {'n': 76,  'name': 'Osmium'},
    'Ir': {'n': 77,  'name': 'Iridium'},
    'Pt': {'n': 78,  'name': 'Platinum'},
    'Au': {'n': 79,  'name': 'Gold'},
    'Hg': {'n': 80,  'name': 'Mercury'},
    'Tl': {'n': 81,  'name': 'Thallium'},
    'Pb': {'n': 82,  'name': 'Lead'},
    'Bi': {'n': 83,  'name': 'Bismuth'},
    'Po': {'n': 84,  'name': 'Polonium'},
    'At': {'n': 85,  'name': 'Astatine'},
    'Rn': {'n': 86,  'name': 'Radon'},
    'Fr': {'n': 87,  'name': 'Francium'},
    'Ra': {'n': 88,  'name': 'Radium'},
    'Ac': {'n': 89,  'name': 'Actinium'},
    'Th': {'n': 90,  'name': 'Thorium'},
    'Pa': {'n': 91,  'name': 'Protactinium'},
    'U':  {'n': 92,  'name': 'Uranium'},
    'Np': {'n': 93,  'name': 'Neptunium'},
    'Pu': {'n': 94,  'name': 'Plutonium'},
    'Am': {'n': 95,  'name': 'Americium'},
    'Cm': {'n': 96,  'name': 'Curium'},
    'Bk': {'n': 97,  'name': 'Berkelium'},
    'Cf': {'n': 98,  'name': 'Californium'},
    'Es': {'n': 99,  'name': 'Einsteinium'},
    'Fm': {'n': 100, 'name': 'Fermium'},
    'Md': {'n': 101, 'name': 'Mendelevium'},
    'No': {'n': 102, 'name': 'Nobelium'},
    'Lr': {'n': 103, 'name': 'Lawrencium'},
    'Rf': {'n': 104, 'name': 'Rutherfordium'},
    'Db': {'n': 105, 'name': 'Dubnium'},
    'Sg': {'n': 106, 'name': 'Seaborgium'},
    'Bh': {'n': 107, 'name': 'Bohrium'},
    'Hs': {'n': 108, 'name': 'Hassium'},
    'Mt': {'n': 109, 'name': 'Meitnerium'},
    'Ds': {'n': 110, 'name': 'Darmstadtium'},
    'Rg': {'n': 111, 'name': 'Roentgenium'},
    'Cn': {'n': 112, 'name': 'Copernicium'},
    'Nh': {'n': 113, 'name': 'Nihonium'},
    'Fl': {'n': 114, 'name': 'Flerovium'},
    'Mc': {'n': 115, 'name': 'Moscovium'},
    'Lv': {'n': 116, 'name': 'Livermorium'},
    'Ts': {'n': 117, 'name': 'Tennessine'},
    'Og': {'n': 118, 'name': 'Oganesson'},
  };

  @override
  void initState() {
    super.initState();
    _lanthController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _actController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _lanthAnim =
        CurvedAnimation(parent: _lanthController, curve: Curves.easeInOut);
    _actAnim =
        CurvedAnimation(parent: _actController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _lanthController.dispose();
    _actController.dispose();
    super.dispose();
  }

  void _toggleLanthanides() {
    setState(() => _showLanthanides = !_showLanthanides);
    _showLanthanides ? _lanthController.forward() : _lanthController.reverse();
  }

  void _toggleActinides() {
    setState(() => _showActinides = !_showActinides);
    _showActinides ? _actController.forward() : _actController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final List<List<String?>> periodicTable = [
      ['H',  null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,'He'],
      ['Li','Be', null,null,null,null,null,null,null,null,null,null,'B', 'C', 'N', 'O', 'F','Ne'],
      ['Na','Mg', null,null,null,null,null,null,null,null,null,null,'Al','Si','P', 'S','Cl','Ar'],
      ['K', 'Ca','Sc','Ti','V','Cr','Mn','Fe','Co','Ni','Cu','Zn','Ga','Ge','As','Se','Br','Kr'],
      ['Rb','Sr', 'Y','Zr','Nb','Mo','Tc','Ru','Rh','Pd','Ag','Cd','In','Sn','Sb','Te','I', 'Xe'],
      ['Cs','Ba','Ln','Hf','Ta','W', 'Re','Os','Ir','Pt','Au','Hg','Tl','Pb','Bi','Po','At','Rn'],
      ['Fr','Ra','An','Rf','Db','Sg','Bh','Hs','Mt','Ds','Rg','Cn','Nh','Fl','Mc','Lv','Ts','Og'],
    ];

    final List<String> lanthanideRow = [
      'La','Ce','Pr','Nd','Pm','Sm','Eu','Gd','Tb','Dy','Ho','Er','Tm','Yb','Lu',
    ];
    final List<String> actinideRow = [
      'Ac','Th','Pa','U','Np','Pu','Am','Cm','Bk','Cf','Es','Fm','Md','No','Lr',
    ];

    final alkaliMetals        = {'Li','Na','K','Rb','Cs','Fr'};
    final alkalineEarthMetals = {'Be','Mg','Ca','Sr','Ba','Ra'};
    final transitionMetals    = {
      'Sc','Ti','V','Cr','Mn','Fe','Co','Ni','Cu','Zn',
      'Y','Zr','Nb','Mo','Tc','Ru','Rh','Pd','Ag','Cd',
      'Hf','Ta','W','Re','Os','Ir','Pt','Au','Hg',
      'Rf','Db','Sg','Bh','Hs','Mt','Ds','Rg','Cn',
    };
    final metalloids  = {'B','Si','Ge','As','Sb','Te'};
    final nonMetals   = {'H','C','N','O','P','S','Se'};
    final halogens    = {'F','Cl','Br','I','At','Ts'};
    final nobleGases  = {'He','Ne','Ar','Kr','Xe','Rn','Og'};
    final lanthanides = {'La','Ce','Pr','Nd','Pm','Sm','Eu','Gd','Tb','Dy','Ho','Er','Tm','Yb','Lu'};
    final actinides   = {'Ac','Th','Pa','U','Np','Pu','Am','Cm','Bk','Cf','Es','Fm','Md','No','Lr'};

    Color getColor(String symbol) {
      if (alkaliMetals.contains(symbol))        return const Color(0xFFE8776A);
      if (alkalineEarthMetals.contains(symbol)) return const Color(0xFFE5AA5A);
      if (transitionMetals.contains(symbol))    return const Color(0xFF6699D4);
      if (metalloids.contains(symbol))          return const Color(0xFF4DBEAA);
      if (nonMetals.contains(symbol))           return const Color(0xFF6DC87A);
      if (halogens.contains(symbol))            return const Color(0xFFD97FB0);
      if (nobleGases.contains(symbol))          return const Color(0xFF9B7FD4);
      if (lanthanides.contains(symbol))         return const Color(0xFFD4C44A);
      if (actinides.contains(symbol))           return const Color(0xFFBE9060);
      return const Color(0xFFAAAAAA);
    }

    final groupColors = [
      {'name': 'Alkali Metals',         'color': const Color(0xFFE8776A)},
      {'name': 'Alkaline Earth Metals', 'color': const Color(0xFFE5AA5A)},
      {'name': 'Transition Metals',     'color': const Color(0xFF6699D4)},
      {'name': 'Metalloids',            'color': const Color(0xFF4DBEAA)},
      {'name': 'Non-Metals',            'color': const Color(0xFF6DC87A)},
      {'name': 'Halogens',              'color': const Color(0xFFD97FB0)},
      {'name': 'Noble Gases',           'color': const Color(0xFF9B7FD4)},
      {'name': 'Lanthanides',           'color': const Color(0xFFD4C44A)},
      {'name': 'Actinides',             'color': const Color(0xFFBE9060)},
    ];

    Widget buildElement(String symbol) {
      final color     = getColor(symbol);
      final isHovered = _hovered == symbol;
      final info      = _elementData[symbol];
      final number    = info?['n']?.toString() ?? '';
      final name      = (info?['name'] as String?) ?? '';
      // truncate long names so they never overflow
      final shortName = name.length > 9 ? '${name.substring(0, 8)}.' : name;

      return MouseRegion(
        onEnter: (_) => setState(() => _hovered = symbol),
        onExit:  (_) => setState(() => _hovered = null),
        child: GestureDetector(
          onTap: () {
            widget.onElementSelected(symbol);
            Navigator.pop(context);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            margin: const EdgeInsets.all(_margin),
            width:  _cs,
            height: _cs,
            decoration: BoxDecoration(
              color: isHovered ? color.withOpacity(0.95) : color.withOpacity(0.82),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: isHovered ? color : color.withOpacity(0.35),
                width: isHovered ? 1.5 : 1.0,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // atomic number
                  Text(
                    number,
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.black87,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // symbol
                  Text(
                    symbol,
                    style: const TextStyle(
                      fontSize: 19,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // name
                  Text(
                    shortName,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: Colors.black,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget buildToggle({
      required String label,
      required bool isOpen,
      required VoidCallback onTap,
      required Color color,
    }) {
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            margin: const EdgeInsets.all(_margin),
            width:  _cs,
            height: _cs,
            decoration: BoxDecoration(
              color: color.withOpacity(isOpen ? 0.95 : 0.82),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: color, width: 1.2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  isOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  color: Colors.black87,
                  size: 16,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 8.5,
                    color: Colors.black87,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    letterSpacing: -0.3,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                  softWrap: false,
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget buildFRow(List<String> elements, Animation<double> anim) {
      // indent = 2 cols × (cell + 2×margin) = 2 × (76 + 4) = 160
      const double indent = (_cs + _margin * 2) * 2;
      return SizeTransition(
        sizeFactor: anim,
        axisAlignment: -1,
        child: FadeTransition(
          opacity: anim,
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: indent),
                ...elements.map((s) => buildElement(s)),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1C1E),
        elevation: 0,
        title: const Text(
          'Periodic Table',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, letterSpacing: 0.5),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Table(
                      // column width = cell + 2×margin
                      defaultColumnWidth: const FixedColumnWidth(_cs + _margin * 2),
                      border: TableBorder.all(color: Colors.transparent),
                      children: periodicTable.map((row) {
                        return TableRow(
                          children: List.generate(row.length, (index) {
                            final symbol = row[index];
                            if (symbol == null) {
                              return SizedBox(width: _cs, height: _cs + _margin * 2);
                            }
                            if (symbol == 'Ln') {
                              return buildToggle(
                                label: 'Lanthanides',
                                isOpen: _showLanthanides,
                                onTap: _toggleLanthanides,
                                color: const Color(0xFFD4C44A),
                              );
                            }
                            if (symbol == 'An') {
                              return buildToggle(
                                label: 'Actinides',
                                isOpen: _showActinides,
                                onTap: _toggleActinides,
                                color: const Color(0xFFBE9060),
                              );
                            }
                            return buildElement(symbol);
                          }),
                        );
                      }).toList(),
                    ),
                    buildFRow(lanthanideRow, _lanthAnim),
                    buildFRow(actinideRow,   _actAnim),
                  ],
                ),
              ),
            ),
          ),
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: const Color(0xFF1A1C1E),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: groupColors.map((group) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: group['color'] as Color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        group['name'] as String,
                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}