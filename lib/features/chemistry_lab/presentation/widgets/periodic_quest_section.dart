import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/models/chemical_atom.dart';
import '../../data/models/molecule.dart';
import '../../data/datasource/chemistry_brain_service.dart';
import '../../data/datasource/pubchem_service.dart';

/// Interactive Chemistry Lab Section
/// Gamified molecule discovery system with PubChem API integration
///
/// Features:
/// - 30+ element atom inventory
/// - Dynamic formula generation
/// - Real-time PubChem molecule search
/// - Animated discovery effects
/// - Molecule collection system
class PeriodicQuestSection extends StatefulWidget {
  const PeriodicQuestSection({super.key});

  @override
  State<PeriodicQuestSection> createState() => _PeriodicQuestSectionState();
}

class _PeriodicQuestSectionState extends State<PeriodicQuestSection>
    with SingleTickerProviderStateMixin {
  // === STATE VARIABLES ===

  /// Selected atoms for molecule synthesis
  /// Example: ['H', 'H', 'O'] will become H2O
  final List<String> _selectedAtoms = [];

  /// Currently discovered molecule (null if none)
  Molecule? _discoveredMolecule;

  /// Loading state during API call
  bool _isSynthesizing = false;

  /// Error message if synthesis fails
  String? _errorMessage;

  /// AI Brain service instance
  final ChemistryBrainService _chemistryBrain = ChemistryBrainService();

  /// PubChem service instance for fast visuals
  final PubChemService _pubChem = PubChemService();

  /// Animation controller for discovery effects
  late AnimationController _discoveryAnimController;

  @override
  void initState() {
    super.initState();
    // Initialize discovery animation controller
    _discoveryAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void dispose() {
    _discoveryAnimController.dispose();
    super.dispose();
  }

  // === FORMULA GENERATION LOGIC ===

  /// Generate chemical formula from selected atoms
  String _generateFormula() {
    if (_selectedAtoms.isEmpty) return '';

    final Map<String, int> atomCounts = {};
    for (var atom in _selectedAtoms) {
      atomCounts[atom] = (atomCounts[atom] ?? 0) + 1;
    }

    final sortedAtoms = atomCounts.keys.toList()
      ..sort((a, b) {
        if (a == 'C') return -1;
        if (b == 'C') return 1;
        if (a == 'H') return -1;
        if (b == 'H') return 1;
        return a.compareTo(b);
      });

    final StringBuffer formula = StringBuffer();
    for (var atom in sortedAtoms) {
      formula.write(atom);
      final count = atomCounts[atom]!;
      if (count > 1) {
        formula.write(count);
      }
    }

    return formula.toString();
  }

  // === SYNTHESIS LOGIC ===

  /// Synthesize molecule from selected atoms using AI Brain
  Future<void> _synthesizeMolecule() async {
    if (_selectedAtoms.isEmpty) {
      setState(() {
        _errorMessage = 'Pilih minimal satu atom, Alrzkyy!';
      });
      return;
    }

    setState(() {
      _isSynthesizing = true;
      _errorMessage = null;
      _discoveredMolecule = null;
    });

    try {
      print(
        '[ChemLab] Synthesizing with AI Brain: ${_selectedAtoms.join(' + ')}',
      );
      final result = await _chemistryBrain.synthesize(_selectedAtoms);

      if (result['isStable'] == true) {
        // Success! Play discovery animation
        _discoveryAnimController.forward(from: 0);

        final formula = result['formula']?.toString() ?? 'Unknown';
        // Sanitize formula for PubChem (Unicode subscripts -> normal digits)
        final sanitizedFormula = formula
            .replaceAll('₀', '0')
            .replaceAll('₁', '1')
            .replaceAll('₂', '2')
            .replaceAll('₃', '3')
            .replaceAll('₄', '4')
            .replaceAll('₅', '5')
            .replaceAll('₆', '6')
            .replaceAll('₇', '7')
            .replaceAll('₈', '8')
            .replaceAll('₉', '9');

        // Map generated images for common formulas
        String? localImagePath;
        final f = sanitizedFormula.toUpperCase();
        if (f == 'NACL')
          localImagePath =
              'C:/Users/Alrzk/.gemini/antigravity/brain/62a3685d-262b-428a-bd77-c89917c963a9/salt_crystals_macro_1770116528745.png';
        if (f == 'H2O')
          localImagePath =
              'C:/Users/Alrzk/.gemini/antigravity/brain/62a3685d-262b-428a-bd77-c89917c963a9/water_beaker_macro_1770116545195.png';
        if (f == 'CH4')
          localImagePath =
              'C:/Users/Alrzk/.gemini/antigravity/brain/62a3685d-262b-428a-bd77-c89917c963a9/methane_molecule_visual_1770116560970.png';
        if (f == 'CO2')
          localImagePath =
              'C:/Users/Alrzk/.gemini/antigravity/brain/62a3685d-262b-428a-bd77-c89917c963a9/carbon_dioxide_dry_ice_1770116576836.png';
        if (f == 'AU')
          localImagePath =
              'C:/Users/Alrzk/.gemini/antigravity/brain/62a3685d-262b-428a-bd77-c89917c963a9/gold_nugget_macro_1770116593012.png';

        // Try to fetch fast visual from PubChem in parallel if it's a known formula
        String? pubChemImageUrl;
        try {
          final molecule = await _pubChem.searchByFormula(sanitizedFormula);
          pubChemImageUrl = molecule.imageUrl;
        } catch (e) {
          print('[ChemLab] PubChem fast-visual fallback failed: $e');
        }

        setState(() {
          _discoveredMolecule = Molecule(
            name: result['name'] ?? 'Unknown Substance',
            formula: formula,
            imageUrl: localImagePath ?? pubChemImageUrl,
            iupacName: result['explanation'],
            visualInstruction: result['visual_instruction'],
            molecularWeight: 0,
          );
          _isSynthesizing = false;
        });
      } else {
        setState(() {
          _errorMessage =
              result['rejection_reason'] ??
              '⚠️ Kombinasi ini tidak menghasilkan reaksi kimia yang stabil.';
          _isSynthesizing = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Terjadi anomali pada sensor lab: $e";
        _isSynthesizing = false;
      });
    }
  }

  /// Clear all selected atoms and reset state
  void _clearLab() {
    setState(() {
      _selectedAtoms.clear();
      _discoveredMolecule = null;
      _errorMessage = null;
    });
  }

  /// Add atom to selection
  void _selectAtom(ChemicalAtom atom) {
    setState(() {
      _selectedAtoms.add(atom.symbol);
      _errorMessage = null; // Clear any previous errors
    });
  }

  /// Remove last selected atom
  void _removeLastAtom() {
    if (_selectedAtoms.isNotEmpty) {
      setState(() {
        _selectedAtoms.removeLast();
      });
    }
  }

  // === UI BUILD METHODS ===

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // Dark lab background with subtle gradient
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A1A2E), // Deep blue-black
            Color(0xFF16213E), // Slightly lighter blue
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.cyanAccent.withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.cyanAccent.withValues(alpha: 0.1),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === HEADER ===
            _buildHeader(),
            const SizedBox(height: 20),

            // === ATOM INVENTORY ===
            _buildAtomInventory(),
            const SizedBox(height: 24),

            // === CRAFTING BEAKER ===
            _buildCraftingBeaker(),
            const SizedBox(height: 20),

            // === SYNTHESIZE BUTTON ===
            _buildSynthesizeButton(),
            const SizedBox(height: 20),

            // === ERROR MESSAGE ===
            if (_errorMessage != null) _buildErrorMessage(),

            // === MOLECULE RESULT ===
            if (_discoveredMolecule != null) _buildMoleculeResult(),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
  }

  /// Build section header with lab icon and title
  Widget _buildHeader() {
    return Row(
      children: [
        // Lab flask icon with glow effect
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF00D9FF), Color(0xFF00FFC6)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00D9FF).withValues(alpha: 0.5),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(
            Icons.science_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(width: 16),

        // Title and subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chemistry Lab',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Rakit molekul, temukan senyawa!',
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.white60),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build horizontal scrollable atom inventory
  Widget _buildAtomInventory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Atom Inventory',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.cyanAccent,
          ),
        ),
        const SizedBox(height: 12),

        // Horizontal scrollable list of atoms
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: ChemicalAtom.availableAtoms.length,
            itemBuilder: (context, index) {
              final atom = ChemicalAtom.availableAtoms[index];
              return _buildAtomCard(atom);
            },
          ),
        ),
      ],
    );
  }

  /// Build individual atom card with tap animation
  Widget _buildAtomCard(ChemicalAtom atom) {
    return GestureDetector(
          onTap: () => _selectAtom(atom),
          child: Container(
            width: 70,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: atom.color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: atom.color.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Atomic symbol (large)
                Text(
                  atom.symbol,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: atom.color,
                  ),
                ),
                // Atomic number (small)
                Text(
                  '${atom.atomicNumber}',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
        )
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .shimmer(duration: 2000.ms, color: atom.color.withValues(alpha: 0.3));
  }

  /// Build crafting beaker (drop zone for selected atoms)
  Widget _buildCraftingBeaker() {
    final formula = _generateFormula();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          // Header with formula and clear button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Beaker',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
              if (_selectedAtoms.isNotEmpty)
                IconButton(
                  onPressed: _clearLab,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  tooltip: 'Clear Lab',
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Display selected atoms or empty state
          _selectedAtoms.isEmpty
              ? _buildEmptyBeaker()
              : _buildFilledBeaker(formula),
        ],
      ),
    );
  }

  /// Empty beaker placeholder
  Widget _buildEmptyBeaker() {
    return Container(
      height: 100,
      alignment: Alignment.center,
      child:
          Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.science_outlined,
                    size: 40,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pilih atom untuk memulai',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white38,
                    ),
                  ),
                ],
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .fade(duration: 1.seconds, begin: 0.5, end: 1.0),
    );
  }

  /// Filled beaker with selected atoms and formula
  Widget _buildFilledBeaker(String formula) {
    if (_isSynthesizing) {
      return Container(
        height: 120,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                color: Colors.cyanAccent,
                strokeWidth: 3,
              ),
            ).animate(onPlay: (c) => c.repeat()).rotate(duration: 2.seconds),
            const SizedBox(height: 12),
            Text(
              'Reaksi Sedang Berlangsung...',
              style: GoogleFonts.poppins(
                color: Colors.cyanAccent,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Display formula
        Text(
              formula,
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.cyanAccent,
              ),
            )
            .animate(onPlay: (controller) => controller.repeat())
            .shimmer(
              duration: 1500.ms,
              color: Colors.white.withValues(alpha: 0.3),
            ),

        const SizedBox(height: 12),

        // Display selected atoms as chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _selectedAtoms.map((symbol) {
            final atom = ChemicalAtom.availableAtoms.firstWhere(
              (a) => a.symbol == symbol,
            );
            return Chip(
              label: Text(
                symbol,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: atom.color.withValues(alpha: 0.3),
              side: BorderSide(color: atom.color),
            );
          }).toList(),
        ),

        const SizedBox(height: 8),

        // Undo button
        TextButton.icon(
          onPressed: _removeLastAtom,
          icon: const Icon(Icons.undo, size: 16),
          label: Text('Undo', style: GoogleFonts.poppins(fontSize: 12)),
          style: TextButton.styleFrom(foregroundColor: Colors.white54),
        ),
      ],
    );
  }

  /// Build synthesize button with loading state
  Widget _buildSynthesizeButton() {
    return SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isSynthesizing || _selectedAtoms.isEmpty
                ? null
                : _synthesizeMolecule,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00D9FF),
              disabledBackgroundColor: Colors.grey.shade800,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: _isSynthesizing ? 0 : 8,
              shadowColor: const Color(0xFF00D9FF).withValues(alpha: 0.5),
            ),
            child: _isSynthesizing
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Synthesizing...',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.auto_fix_high, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        'SYNTHESIZE!',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        )
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .shimmer(duration: 2000.ms, color: Colors.white.withValues(alpha: 0.2));
  }

  /// Build error message display
  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.amber.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(color: Colors.amber.withValues(alpha: 0.1), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: Colors.amber,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage!,
              style: GoogleFonts.poppins(
                color: Colors.amber.shade200,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ).animate().shake(duration: 400.ms).fadeIn();
  }

  /// Build molecule result card with discovery animation
  Widget _buildMoleculeResult() {
    final molecule = _discoveredMolecule!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00D9FF), Color(0xFF00FFC6)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00D9FF).withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Discovery header
          Row(
            children: [
              const Icon(
                Icons.celebration,
                color: Color(0xFF1A1A2E), // Dark color for contrast
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                'Discovery!',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A2E), // Dark color for contrast
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Molecule name and formula
          Text(
            molecule.name,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1A1A2E), // Dark color for contrast
            ),
          ),
          Text(
            molecule.formula,
            style: GoogleFonts.poppins(
              fontSize: 18,
              color: const Color(0xFF1A1A2E).withValues(alpha: 0.7),
            ),
          ),

          const SizedBox(height: 16),

          // Molecule image (Local File or Network)
          if (molecule.imageUrl != null)
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(
                    0xFF1A1A2E,
                  ), // Dark background matching the lab
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.cyanAccent.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: molecule.imageUrl!.startsWith('C:')
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(molecule.imageUrl!),
                          height: 150,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.broken_image, size: 150),
                        ),
                      )
                    : ColorFiltered(
                        colorFilter: const ColorFilter.matrix([
                          -1, 0, 0, 0, 255, // Red inversion
                          0, -1, 0, 0, 255, // Green inversion
                          0, 0, -1, 0, 255, // Blue inversion
                          0, 0, 0, 1, 0, // Alpha unchanged
                        ]),
                        child: CachedNetworkImage(
                          imageUrl: molecule.imageUrl!,
                          height: 150,
                          placeholder: (context, url) => const SizedBox(
                            height: 150,
                            child: Center(child: CircularProgressIndicator()),
                          ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.broken_image, size: 150),
                        ),
                      ),
              ),
            ),

          if (molecule.imageUrl == null)
            Center(
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.science, color: Colors.white24, size: 40),
                    const SizedBox(height: 8),
                    Text(
                      'Visualisasi sedang diproses...',
                      style: GoogleFonts.poppins(
                        color: Colors.white24,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Additional info
          if (molecule.molecularWeight != null)
            _buildInfoRow(
              'Molecular Weight',
              '${molecule.molecularWeight!.toStringAsFixed(2)} g/mol',
            ),

          if (molecule.iupacName != null)
            _buildInfoRow('IUPAC Name', molecule.iupacName!),

          const SizedBox(height: 16),

          // Save to collection button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                // TODO: Implement save to Supabase
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Molekul disimpan ke koleksi!',
                      style: GoogleFonts.poppins(),
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              icon: const Icon(Icons.bookmark_add),
              label: Text(
                'Simpan ke Koleksi',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF00D9FF),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().slideY(begin: 0.3, end: 0, duration: 500.ms).fadeIn();
  }

  /// Build info row for molecule details
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.bold, // Bold for better readability
              color: const Color(0xFF1A1A2E), // Dark color for contrast
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(
                  0xFF1A1A2E,
                ).withValues(alpha: 0.8), // Dark color for contrast
              ),
            ),
          ),
        ],
      ),
    );
  }
}
