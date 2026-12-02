import 'package:equatable/equatable.dart';

class DataUpdateOptionEntity extends Equatable {
  final String value;
  final String label;

  const DataUpdateOptionEntity({required this.value, required this.label});

  static const List<DataUpdateOptionEntity> defaultGenderOptions = [
    DataUpdateOptionEntity(value: 'm', label: 'Laki-laki'),
    DataUpdateOptionEntity(value: 'f', label: 'Perempuan'),
  ];

  static const List<DataUpdateOptionEntity> defaultReligionOptions = [
    DataUpdateOptionEntity(value: 'islam', label: 'Islam'),
    DataUpdateOptionEntity(value: 'kristen', label: 'Kristen'),
    DataUpdateOptionEntity(value: 'katolik', label: 'Katolik'),
    DataUpdateOptionEntity(value: 'hindu', label: 'Hindu'),
    DataUpdateOptionEntity(value: 'buddha', label: 'Buddha'),
    DataUpdateOptionEntity(value: 'konghucu', label: 'Konghucu'),
    DataUpdateOptionEntity(value: 'lainnya', label: 'Lainnya'),
  ];

  static const List<String> defaultPositionOptions = [
    'SATLINMAS',
    'SATGASLINMAS',
    'PEJABAT',
    'AKTIVIS',
    'SIMPATISAN',
  ];

  @override
  List<Object?> get props => [value, label];
}
