part of 'app_localizations.dart';

// Organ system names shared by every screening view.

const Map<String, String> organsId = {
  'organ.cardiovascular': 'Kardiovaskular',
  'organ.respiratory': 'Pernapasan',
  'organ.metabolic': 'Metabolisme',
  'organ.neurological': 'Neurologis',
  'organ.digestive': 'Pencernaan',
  'organ.musculoskeletal': 'Muskuloskeletal',
  'organ.renal': 'Ginjal',
  'organ.endocrine': 'Endokrin',
  'organ.hematologic': 'Hematologi',
  'organ.immune': 'Imun',
  'organ.mental_health': 'Kesehatan mental',
  'organ.skin': 'Kulit',
};

const Map<String, String> organsEn = {
  'organ.cardiovascular': 'Cardiovascular',
  'organ.respiratory': 'Respiratory',
  'organ.metabolic': 'Metabolic',
  'organ.neurological': 'Neurological',
  'organ.digestive': 'Digestive',
  'organ.musculoskeletal': 'Musculoskeletal',
  'organ.renal': 'Renal',
  'organ.endocrine': 'Endocrine',
  'organ.hematologic': 'Hematologic',
  'organ.immune': 'Immune',
  'organ.mental_health': 'Mental health',
  'organ.skin': 'Skin',
};

extension OrganText on AppLocalizations {
  String organLabel(String id) => _text('organ.$id', organsId, organsEn);
}
