part of 'create_complaint_bloc.dart';

abstract class CreateComplaintEvent extends Equatable {
  const CreateComplaintEvent();

  @override
  List<Object?> get props => [];
}

class SubmitComplaintEvent extends CreateComplaintEvent {
  final String title;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final List<File> attachments;
  final String? category;
  final int? categoryId;
  final bool isInsidentil;

  const SubmitComplaintEvent({
    required this.title,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.attachments,
    this.category,
    this.categoryId,
    this.isInsidentil = false,
  });

  @override
  List<Object?> get props => [
    title,
    description,
    address,
    latitude,
    longitude,
    attachments,
    category,
    categoryId,
    isInsidentil,
  ];
}

class UpdateComplaintEvent extends CreateComplaintEvent {
  final String id;
  final String title;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final List<File> attachments;
  final String? category;
  final int? categoryId;
  final bool isInsidentil;

  const UpdateComplaintEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.attachments = const [],
    this.category,
    this.categoryId,
    this.isInsidentil = false,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    address,
    latitude,
    longitude,
    attachments,
    category,
    categoryId,
    isInsidentil,
  ];
}
