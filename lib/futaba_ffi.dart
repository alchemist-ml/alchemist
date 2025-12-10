import 'dart:io';
import 'package:dartpy/dartpy.dart';

class Chem {
  static bool _initialized = false;
  static late DartPyModule organic;
  
  static void init() {
    if (_initialized) return;
    pyStart();

    try {
      organic = pyImport('futaba/organic_rxn.py');
    } on DartPyException catch (e) {
      print(e);
      pyCleanup();
      exit(1);
    }

    _initialized = true; 
  }

  static String compoundData(String compound, String queryType) {
    init();
    return organic.getFunction('compound_data')([compound, queryType]).toString();
  }

  static String forwardRxn(List<String> reactant, List<String> reagent) {
    init();
    final func = organic.getFunction('fwd');
    return func([reactant, reagent]).toString();
  }

  static String retroSynthesis(List<String> product) {
    init();
    return organic.getFunction('retro')(product).toString();
  }

  static void visualize(String reactant, String reagent, String product) {
    init();
    organic.getFunction('visualization')([reactant, reagent, product]);
  }

  static void close() {
    if (_initialized) {
      _initialized = false;
      pyCleanup();
    }
  }
}