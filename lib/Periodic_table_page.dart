import 'package:flutter/material.dart';

class PeriodicTablePage extends StatelessWidget {
  final Function(String) onElementSelected;

  const PeriodicTablePage({Key? key, required this.onElementSelected})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<List<String?>> periodicTable = [
      [
        'H',
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        'He',
      ],
      [
        'Li',
        'Be',
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        'B',
        'C',
        'N',
        'O',
        'F',
        'Ne',
      ],
      [
        'Na',
        'Mg',
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        'Al',
        'Si',
        'P',
        'S',
        'Cl',
        'Ar',
      ],
      [
        'K',
        'Ca',
        'Sc',
        'Ti',
        'V',
        'Cr',
        'Mn',
        'Fe',
        'Co',
        'Ni',
        'Cu',
        'Zn',
        'Ga',
        'Ge',
        'As',
        'Se',
        'Br',
        'Kr',
      ],
      [
        'Rb',
        'Sr',
        'Y',
        'Zr',
        'Nb',
        'Mo',
        'Tc',
        'Ru',
        'Rh',
        'Pd',
        'Ag',
        'Cd',
        'In',
        'Sn',
        'Sb',
        'Te',
        'I',
        'Xe',
      ],
      [
        'Cs',
        'Ba',
        '*',
        'Hf',
        'Ta',
        'W',
        'Re',
        'Os',
        'Ir',
        'Pt',
        'Au',
        'Hg',
        'Tl',
        'Pb',
        'Bi',
        'Po',
        'At',
        'Rn',
      ],
      [
        'Fr',
        'Ra',
        '**',
        'Rf',
        'Db',
        'Sg',
        'Bh',
        'Hs',
        'Mt',
        'Ds',
        'Rg',
        'Cn',
        'Nh',
        'Fl',
        'Mc',
        'Lv',
        'Ts',
        'Og',
      ],
      [
        null,
        null,
        'La',
        'Ce',
        'Pr',
        'Nd',
        'Pm',
        'Sm',
        'Eu',
        'Gd',
        'Tb',
        'Dy',
        'Ho',
        'Er',
        'Tm',
        'Yb',
        'Lu',
        null,
      ],
      [
        null,
        null,
        'Ac',
        'Th',
        'Pa',
        'U',
        'Np',
        'Pu',
        'Am',
        'Cm',
        'Bk',
        'Cf',
        'Es',
        'Fm',
        'Md',
        'No',
        'Lr',
        null,
      ],
    ];

    final alkaliMetals = {'Li', 'Na', 'K', 'Rb', 'Cs', 'Fr'};
    final alkalineEarthMetals = {'Be', 'Mg', 'Ca', 'Sr', 'Ba', 'Ra'};
    final transitionMetals = {
      'Sc',
      'Ti',
      'V',
      'Cr',
      'Mn',
      'Fe',
      'Co',
      'Ni',
      'Cu',
      'Zn',
      'Y',
      'Zr',
      'Nb',
      'Mo',
      'Tc',
      'Ru',
      'Rh',
      'Pd',
      'Ag',
      'Cd',
      'Hf',
      'Ta',
      'W',
      'Re',
      'Os',
      'Ir',
      'Pt',
      'Au',
      'Hg',
      'Rf',
      'Db',
      'Sg',
      'Bh',
      'Hs',
      'Mt',
      'Ds',
      'Rg',
      'Cn',
    };
    final metalloids = {'B', 'Si', 'Ge', 'As', 'Sb', 'Te'};
    final nonMetals = {'H', 'C', 'N', 'O', 'P', 'S', 'Se'};
    final halogens = {'F', 'Cl', 'Br', 'I', 'At', 'Ts'};
    final nobleGases = {'He', 'Ne', 'Ar', 'Kr', 'Xe', 'Rn', 'Og'};
    final lanthanides = {
      '*',
      'La',
      'Ce',
      'Pr',
      'Nd',
      'Pm',
      'Sm',
      'Eu',
      'Gd',
      'Tb',
      'Dy',
      'Ho',
      'Er',
      'Tm',
      'Yb',
      'Lu',
    };
    final actinides = {
      '**',
      'Ac',
      'Th',
      'Pa',
      'U',
      'Np',
      'Pu',
      'Am',
      'Cm',
      'Bk',
      'Cf',
      'Es',
      'Fm',
      'Md',
      'No',
      'Lr',
    };

    Color getColor(String symbol) {
      if (alkaliMetals.contains(symbol)) return Colors.redAccent.shade100;
      if (alkalineEarthMetals.contains(symbol))
        return Colors.orangeAccent.shade100;
      if (transitionMetals.contains(symbol)) return Colors.blueAccent.shade100;
      if (metalloids.contains(symbol)) return Colors.tealAccent.shade100;
      if (nonMetals.contains(symbol)) return Colors.greenAccent.shade100;
      if (halogens.contains(symbol)) return Colors.pinkAccent.shade100;
      if (nobleGases.contains(symbol)) return Colors.purpleAccent.shade100;
      if (lanthanides.contains(symbol)) return Colors.yellowAccent.shade100;
      if (actinides.contains(symbol)) return Colors.brown.shade200;
      return Colors.grey.shade300;
    }

    final groupColors = [
      {'name': 'Alkali Metals', 'color': Colors.redAccent.shade100},
      {'name': 'Alkaline Earth Metals', 'color': Colors.orangeAccent.shade100},
      {'name': 'Transition Metals', 'color': Colors.blueAccent.shade100},
      {'name': 'Metalloids', 'color': Colors.tealAccent.shade100},
      {'name': 'Non-Metals', 'color': Colors.greenAccent.shade100},
      {'name': 'Halogens', 'color': Colors.pinkAccent.shade100},
      {'name': 'Noble Gases', 'color': Colors.purpleAccent.shade100},
      {'name': 'Lanthanides', 'color': Colors.yellowAccent.shade100},
      {'name': 'Actinides', 'color': Colors.brown.shade200},
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text('Periodic Table')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Table(
                  defaultColumnWidth: FixedColumnWidth(70),
                  border: TableBorder.all(color: Colors.transparent),
                  children: periodicTable.map((row) {
                    return TableRow(
                      children: List.generate(row.length, (index) {
                        final symbol = row[index];
                        if (symbol == null) {
                          return SizedBox(width: 70, height: 70);
                        } else {
                          return Container(
                            margin: EdgeInsets.all(2),
                            width: 70,
                            height: 70,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: getColor(symbol),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                onElementSelected(symbol);
                                Navigator.pop(context);
                              },
                              child: Text(
                                symbol,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        }
                      }),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          Container(
            height: 60,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.grey.shade200,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: groupColors.map((group) {
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 6),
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
                      SizedBox(width: 4),
                      Text(
                        group['name'] as String,
                        style: TextStyle(fontSize: 12),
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
