/// Model representing a discovered chemical molecule
/// Contains data from PubChem API and local metadata
class Molecule {
  final String formula; // Chemical formula (H2O, CH4, etc.)
  final String name; // Common name (Water, Methane, etc.)
  final String? iupacName; // IUPAC systematic name
  final double? molecularWeight; // Molecular weight in g/mol
  final int? pubchemCID; // PubChem Compound ID
  final String? imageUrl; // URL to 2D structure image
  final String? visualInstruction; // Prompt for image generation
  final DateTime? discoveredAt; // When user discovered this molecule

  const Molecule({
    required this.formula,
    required this.name,
    this.iupacName,
    this.molecularWeight,
    this.pubchemCID,
    this.imageUrl,
    this.visualInstruction,
    this.discoveredAt,
  });

  /// Create Molecule from PubChem API JSON response
  /// Handles multiple compound results by taking the first one
  factory Molecule.fromPubChemJson(Map<String, dynamic> json, String formula) {
    try {
      // PubChem returns array of compounds under 'PC_Compounds'
      final compounds = json['PC_Compounds'] as List?;

      if (compounds == null || compounds.isEmpty) {
        throw Exception('No compounds found for formula: $formula');
      }

      // Take first compound (most common/relevant)
      final compound = compounds[0] as Map<String, dynamic>;

      // Extract CID (Compound ID)
      final cid = compound['id']?['id']?['cid'] as int?;

      // Extract properties from props array
      final props = compound['props'] as List? ?? [];

      String? moleculeName;
      String? iupacName;
      double? molWeight;

      // Parse properties array for relevant data
      for (var prop in props) {
        final urn = prop['urn'] as Map<String, dynamic>?;
        final label = urn?['label'] as String?;

        if (label == 'IUPAC Name') {
          final value = prop['value'] as Map<String, dynamic>?;
          iupacName = value?['sval'] as String?;
        } else if (label == 'Molecular Weight') {
          final value = prop['value'] as Map<String, dynamic>?;
          final weightStr = value?['sval'] as String?;
          molWeight = weightStr != null ? double.tryParse(weightStr) : null;
        }
      }

      // Use IUPAC name as common name if available, otherwise use formula
      moleculeName = iupacName ?? formula;

      return Molecule(
        formula: formula,
        name: moleculeName,
        iupacName: iupacName,
        molecularWeight: molWeight,
        pubchemCID: cid,
        imageUrl: cid != null
            ? 'https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/cid/$cid/PNG'
            : null,
        discoveredAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to parse PubChem data: $e');
    }
  }

  /// Convert to JSON for Supabase storage
  Map<String, dynamic> toJson() => {
    'formula': formula,
    'name': name,
    'iupac_name': iupacName,
    'molecular_weight': molecularWeight,
    'pubchem_cid': pubchemCID,
    'image_url': imageUrl,
    'visual_instruction': visualInstruction,
    'discovered_at': discoveredAt?.toIso8601String(),
  };

  /// Create from Supabase JSON
  factory Molecule.fromJson(Map<String, dynamic> json) => Molecule(
    formula: json['formula'] as String,
    name: json['name'] as String,
    iupacName: json['iupac_name'] as String?,
    molecularWeight: json['molecular_weight'] as double?,
    pubchemCID: json['pubchem_cid'] as int?,
    imageUrl: json['image_url'] as String?,
    visualInstruction: json['visual_instruction'] as String?,
    discoveredAt: json['discovered_at'] != null
        ? DateTime.parse(json['discovered_at'] as String)
        : null,
  );
}
