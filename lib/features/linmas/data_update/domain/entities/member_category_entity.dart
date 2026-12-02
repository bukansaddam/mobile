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
      id: 'linmas_reguler',
      code: 'linmas_reguler',
      name: 'Anggota Linmas',
      description:
          'Anggota aktif satuan perlindungan masyarakat tingkat desa/kelurahan.',
    ),
    MemberCategoryEntity(
      id: 'danru',
      code: 'danru',
      name: 'Komandan Regu (Danru)',
      description: 'Koordinator regu pengamanan dan kegiatan lapangan.',
    ),
    MemberCategoryEntity(
      id: 'danton',
      code: 'danton',
      name: 'Komandan Peleton (Danton)',
      description: 'Pimpinan peleton pada unit operasional desa/kelurahan.',
    ),
    MemberCategoryEntity(
      id: 'koordinator',
      code: 'koordinator',
      name: 'Pengurus / Koordinator',
      description: 'Pengurus administrasi atau koordinator posko Linmas.',
    ),
  ];

  @override
  List<Object?> get props => [id, code, name, description];
}
