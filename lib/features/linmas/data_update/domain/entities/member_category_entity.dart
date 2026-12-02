import 'package:equatable/equatable.dart';

class MemberCategoryEntity extends Equatable {
  final String id;
  final String code;
  final String name;
  final String? description;

  const MemberCategoryEntity({
    required this.id,
    this.code = '',
    required this.name,
    this.description,
  });

  static const List<MemberCategoryEntity> fallbackDefaults = [
    MemberCategoryEntity(
      id: 'satlinmas',
      code: 'SATLINMAS',
      name: 'SATLINMAS',
      description:
          'Anggota Satuan Perlindungan Masyarakat (Satlinmas) tingkat desa/kelurahan.',
    ),
    MemberCategoryEntity(
      id: 'satgaslinmas',
      code: 'SATGASLINMAS',
      name: 'SATGASLINMAS',
      description:
          'Anggota Satuan Tugas Perlindungan Masyarakat (Satgaslinmas).',
    ),
    MemberCategoryEntity(
      id: 'pejabat',
      code: 'PEJABAT',
      name: 'PEJABAT',
      description: 'Pejabat atau aparatur pemerintah terkait pembinaan Linmas.',
    ),
    MemberCategoryEntity(
      id: 'aktivis',
      code: 'AKTIVIS',
      name: 'AKTIVIS',
      description: 'Aktivis atau penggerak kegiatan perlindungan masyarakat.',
    ),
    MemberCategoryEntity(
      id: 'simpatisan',
      code: 'SIMPATISAN',
      name: 'SIMPATISAN',
      description: 'Simpatisan atau relawan pendukung kegiatan Aslinmas.',
    ),
  ];

  @override
  List<Object?> get props => [id, code, name, description];
}
