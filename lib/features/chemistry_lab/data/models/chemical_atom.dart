import 'package:flutter/material.dart';

/// Model representing a chemical element/atom
/// Each atom has unique properties for visual representation
class ChemicalAtom {
  final String symbol; // Chemical symbol (H, O, C, etc.)
  final String name; // Full name (Hydrogen, Oxygen, etc.)
  final Color color; // Visual color for UI representation
  final int atomicNumber; // Atomic number for scientific accuracy

  const ChemicalAtom({
    required this.symbol,
    required this.name,
    required this.color,
    required this.atomicNumber,
  });

  // Predefined periodic table elements with color coding
  // Color scheme designed for dark theme aesthetics
  static const List<ChemicalAtom> availableAtoms = [
    // Non-metals (Blues and Reds)
    ChemicalAtom(
      symbol: 'H',
      name: 'Hydrogen',
      color: Color(0xFF64B5F6),
      atomicNumber: 1,
    ),
    ChemicalAtom(
      symbol: 'He',
      name: 'Helium',
      color: Color(0xFFB39DDB),
      atomicNumber: 2,
    ),
    ChemicalAtom(
      symbol: 'Li',
      name: 'Lithium',
      color: Color(0xFFFFA726),
      atomicNumber: 3,
    ),
    ChemicalAtom(
      symbol: 'Be',
      name: 'Beryllium',
      color: Color(0xFF81C784),
      atomicNumber: 4,
    ),
    ChemicalAtom(
      symbol: 'B',
      name: 'Boron',
      color: Color(0xFFAB47BC),
      atomicNumber: 5,
    ),
    ChemicalAtom(
      symbol: 'C',
      name: 'Carbon',
      color: Color(0xFF424242),
      atomicNumber: 6,
    ),
    ChemicalAtom(
      symbol: 'N',
      name: 'Nitrogen',
      color: Color(0xFF2196F3),
      atomicNumber: 7,
    ),
    ChemicalAtom(
      symbol: 'O',
      name: 'Oxygen',
      color: Color(0xFFF44336),
      atomicNumber: 8,
    ),
    ChemicalAtom(
      symbol: 'F',
      name: 'Fluorine',
      color: Color(0xFF66BB6A),
      atomicNumber: 9,
    ),
    ChemicalAtom(
      symbol: 'Ne',
      name: 'Neon',
      color: Color(0xFFE91E63),
      atomicNumber: 10,
    ),
    ChemicalAtom(
      symbol: 'Na',
      name: 'Sodium',
      color: Color(0xFFFFC107),
      atomicNumber: 11,
    ),
    ChemicalAtom(
      symbol: 'Mg',
      name: 'Magnesium',
      color: Color(0xFF66BB6A),
      atomicNumber: 12,
    ),
    ChemicalAtom(
      symbol: 'Al',
      name: 'Aluminum',
      color: Color(0xFF9E9E9E),
      atomicNumber: 13,
    ),
    ChemicalAtom(
      symbol: 'Si',
      name: 'Silicon',
      color: Color(0xFF7E57C2),
      atomicNumber: 14,
    ),
    ChemicalAtom(
      symbol: 'P',
      name: 'Phosphorus',
      color: Color(0xFFFF9800),
      atomicNumber: 15,
    ),
    ChemicalAtom(
      symbol: 'S',
      name: 'Sulfur',
      color: Color(0xFFFFEB3B),
      atomicNumber: 16,
    ),
    ChemicalAtom(
      symbol: 'Cl',
      name: 'Chlorine',
      color: Color(0xFF4CAF50),
      atomicNumber: 17,
    ),
    ChemicalAtom(
      symbol: 'Ar',
      name: 'Argon',
      color: Color(0xFF03A9F4),
      atomicNumber: 18,
    ),
    ChemicalAtom(
      symbol: 'K',
      name: 'Potassium',
      color: Color(0xFFFF6F00),
      atomicNumber: 19,
    ),
    ChemicalAtom(
      symbol: 'Ca',
      name: 'Calcium',
      color: Color(0xFF4CAF50),
      atomicNumber: 20,
    ),
    ChemicalAtom(
      symbol: 'Fe',
      name: 'Iron',
      color: Color(0xFFFF9800),
      atomicNumber: 26,
    ),
    ChemicalAtom(
      symbol: 'Cu',
      name: 'Copper',
      color: Color(0xFFD84315),
      atomicNumber: 29,
    ),
    ChemicalAtom(
      symbol: 'Ag',
      name: 'Silver',
      color: Color(0xFFCFD8DC),
      atomicNumber: 47,
    ),
    ChemicalAtom(
      symbol: 'Au',
      name: 'Gold',
      color: Color(0xFFFFD700),
      atomicNumber: 79,
    ),
    ChemicalAtom(
      symbol: 'Hg',
      name: 'Mercury',
      color: Color(0xFFB0BEC5),
      atomicNumber: 80,
    ),
    ChemicalAtom(
      symbol: 'Pb',
      name: 'Lead',
      color: Color(0xFF616161),
      atomicNumber: 82,
    ),

    // Base Molecules (Atomic number 0 as placeholder)
    ChemicalAtom(
      symbol: 'O2',
      name: 'Oxygen Gas',
      color: Color(0xFFEF5350),
      atomicNumber: 0,
    ),
    ChemicalAtom(
      symbol: 'CO2',
      name: 'Carbon Dioxide',
      color: Color(0xFF78909C),
      atomicNumber: 0,
    ),
    ChemicalAtom(
      symbol: 'H2O',
      name: 'Water',
      color: Color(0xFF4FC3F7),
      atomicNumber: 0,
    ),
    ChemicalAtom(
      symbol: 'CH4',
      name: 'Methane',
      color: Color(0xFF8D6E63),
      atomicNumber: 0,
    ),
  ];

  @override
  String toString() => symbol;
}
